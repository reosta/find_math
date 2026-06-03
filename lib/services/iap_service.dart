import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// IAP error kategorisi — UI lokalize mesaj seçer.
///
/// Apple `SKError` ve Google `BillingResponseCode` farklı kodlar dönüyor;
/// burada **kullanıcı semantic'i** ile gruplanıyor. Her enum bir ARB key'ine
/// karşılık geliyor (`premiumErr*`).
enum IapErrorKind {
  /// Ağ yok / store'a ulaşılamıyor (timeout, connection refused).
  network,
  /// Ödeme yöntemi reddedildi (kart, limit, banka iptal vs.).
  payment,
  /// Product mağazada bulunamadı (config eksikliği — geliştirici hatası).
  productNotFound,
  /// Store kullanıcının country'sinde IAP'yi desteklemiyor / disable.
  notAllowed,
  /// Bilinmeyen — fallback. Ham mesaj UI'a iletilir.
  unknown,
}

/// IAP servisi callback'lerinin nereye gittiğini netleştiren marker — kod
/// okuyana hangi event hangi flow'u tetikliyor görünür.
typedef IapPurchasedCallback = void Function();
typedef IapErrorCallback = void Function(IapErrorKind kind, String rawMessage);
typedef IapCanceledCallback = void Function();
typedef IapPendingCallback = void Function();
typedef IapRestoreFinishedCallback = void Function();

/// Native In-App Purchase entegrasyonu — **lifetime "remove ads"**.
/// Tek non-consumable product. Receipt verification client-side; tek IAP için
/// risk düşük (en kötü kötü-niyetli kullanıcı reklam görmez).
///
/// **Event flow**:
/// 1. `init()` — store availability + purchase stream listener
/// 2. `queryProduct()` — store'dan fiyat bilgisi (UI için)
/// 3. `purchase()` — satın alım dialog'u açar
/// 4. `restore()` — geçmiş satın alımları geri getir
///
/// **Callback'ler**:
/// - `onPurchased` — başarılı purchase veya restore (`_IapBridge` premium set'e)
/// - `onError(kind, raw)` — hata, kategori + ham mesaj (UI lokalize seçer)
/// - `onCanceled` — kullanıcı store dialog'unu kapattı (UI busy=false yap)
/// - `onPending` — Apple "Ask to Buy" gibi onay bekleyen ödeme
/// - `onRestoreFinished` — restore çağrısı tamamlandı (UI busy=false yap)
///
/// **Pending event buffer** (race condition fix): App start'ta listener
/// bağlandığı an OS pending purchase event'lerini emit eder. Bridge widget'ı
/// (`_IapBridge`) sonradan callback set ediyor. Aradaki gap'te gelen
/// event'ler kaybedilmesin diye internal buffer tutulur; `_bridgeAttached`
/// true olduğunda replay edilir.
class IapService {
  /// Store'larda oluşturulan product ID. iOS + Android aynı.
  /// Bundle ID değişirse buradan da güncelle.
  static const productId = 'com.findmath.findmath.removeads';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool _available = false;
  bool get isAvailable => _available;

  ProductDetails? _cachedProduct;
  ProductDetails? get product => _cachedProduct;

  // ─── Callback registry ────────────────────────────────
  IapPurchasedCallback? onPurchased;
  IapErrorCallback? onError;
  IapCanceledCallback? onCanceled;
  IapPendingCallback? onPending;
  IapRestoreFinishedCallback? onRestoreFinished;

  // ─── Event buffer (race condition fix) ────────────────
  /// Bridge attach olana kadar gelen event'leri tut; attach sonrası replay.
  bool _bridgeAttached = false;
  final List<List<PurchaseDetails>> _pendingBatches = [];

  /// `_IapBridge.initState` çağırır. Buffer'daki event'leri sırayla replay
  /// eder; sonraki event'ler doğrudan handle'a düşer.
  void attachBridge() {
    if (_bridgeAttached) return;
    _bridgeAttached = true;
    final batches = List.of(_pendingBatches);
    _pendingBatches.clear();
    for (final batch in batches) {
      _handlePurchases(batch);
    }
  }

  Future<void> init() async {
    try {
      _available = await _iap.isAvailable();
      if (!_available) return;
      _sub = _iap.purchaseStream.listen(
        _onPurchaseStreamUpdate,
        onError: (Object e) {
          if (_bridgeAttached) {
            onError?.call(IapErrorKind.unknown, e.toString());
          }
        },
      );
      await _refreshProduct();
    } catch (_) {
      _available = false;
    }
  }

  Future<void> _refreshProduct() async {
    try {
      final response = await _iap.queryProductDetails({productId});
      if (response.productDetails.isNotEmpty) {
        _cachedProduct = response.productDetails.first;
      }
    } catch (_) {}
  }

  Future<ProductDetails?> queryProduct() async {
    if (!_available) return null;
    await _refreshProduct();
    return _cachedProduct;
  }

  /// Satın alım dialog'u aç. true → dialog açıldı (sonuç stream'e düşer);
  /// false → store mevcut değil veya product bulunamadı.
  Future<bool> purchase() async {
    if (!_available) return false;
    final product = _cachedProduct ?? await queryProduct();
    if (product == null) {
      onError?.call(IapErrorKind.productNotFound, 'product_not_found');
      return false;
    }
    try {
      final param = PurchaseParam(productDetails: product);
      return _iap.buyNonConsumable(purchaseParam: param);
    } catch (e) {
      onError?.call(_classifyError(e.toString()), e.toString());
      return false;
    }
  }

  /// Geçmiş satın alımları geri yükle. Stream'e `restored` durumunda push olur.
  Future<void> restore() async {
    if (!_available) {
      onRestoreFinished?.call();
      return;
    }
    try {
      await _iap.restorePurchases();
    } catch (e) {
      onError?.call(_classifyError(e.toString()), e.toString());
    } finally {
      onRestoreFinished?.call();
    }
  }

  /// Stream listener entry point — buffer'a yönlendirir veya direkt handle.
  void _onPurchaseStreamUpdate(List<PurchaseDetails> purchases) {
    if (!_bridgeAttached) {
      _pendingBatches.add(purchases);
      return;
    }
    _handlePurchases(purchases);
  }

  void _handlePurchases(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (purchase.productID == productId) {
            onPurchased?.call();
          }
          break;
        case PurchaseStatus.error:
          final rawMessage = purchase.error?.message ?? 'unknown_error';
          final code = purchase.error?.code ?? '';
          onError?.call(_classifyError('$code $rawMessage'), rawMessage);
          break;
        case PurchaseStatus.canceled:
          // Kullanıcı store dialog'unu kapattı — UI busy=false yapsın.
          onCanceled?.call();
          break;
        case PurchaseStatus.pending:
          // iOS Ask to Buy / parental approval, Google "processing" benzeri.
          // UI snackbar gösterip _busy'yi false yapabilir.
          onPending?.call();
          break;
      }
      // Tamamlanmış purchase'lar complete edilmeli (iOS receipt finalize,
      // Android consume veya acknowledge). canceled/pending hâlâ pendingComplete
      // olabilir — paket içinden gelen değere güvenelim.
      if (purchase.pendingCompletePurchase) {
        // ignore: discarded_futures
        _iap.completePurchase(purchase);
      }
    }
  }

  /// Ham hata string'ini [IapErrorKind] kategorisine eşle.
  /// Heuristik — Apple/Google'ın net error code constant'ları yok, mesaj
  /// içeriğine bakıyoruz. Bilinmeyen → `unknown`.
  IapErrorKind _classifyError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('network') ||
        lower.contains('timeout') ||
        lower.contains('connection') ||
        lower.contains('unreachable') ||
        lower.contains('cannot connect')) {
      return IapErrorKind.network;
    }
    if (lower.contains('payment') ||
        lower.contains('card') ||
        lower.contains('declined') ||
        lower.contains('billing_unavailable') ||
        lower.contains('itemunavailable')) {
      return IapErrorKind.payment;
    }
    if (lower.contains('product') &&
        (lower.contains('not_found') ||
         lower.contains('not found') ||
         lower.contains('invalid'))) {
      return IapErrorKind.productNotFound;
    }
    if (lower.contains('not_allowed') ||
        lower.contains('not allowed') ||
        lower.contains('disabled') ||
        lower.contains('forbidden')) {
      return IapErrorKind.notAllowed;
    }
    return IapErrorKind.unknown;
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
    onPurchased = null;
    onError = null;
    onCanceled = null;
    onPending = null;
    onRestoreFinished = null;
    _pendingBatches.clear();
  }
}

/// IapService instance — main.dart'ta override edilir.
final iapServiceProvider = Provider<IapService>((ref) {
  throw UnimplementedError('iapServiceProvider must be overridden in main.dart');
});
