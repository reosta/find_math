import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:find_math/app.dart';
import 'package:find_math/core/providers/ads_provider.dart';
import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/game_active_provider.dart';
import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/firebase_options.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/premium_provider.dart';
import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/services/ads_service.dart';
import 'package:find_math/services/analytics_service.dart';
import 'package:find_math/services/audio_service.dart';
import 'package:find_math/services/auth_service.dart';
import 'package:find_math/services/connectivity_service.dart';
import 'package:find_math/services/iap_service.dart';
import 'package:find_math/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Firebase init — network yoksa app yine açılsın diye try/catch.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Firestore offline persistence — mobile'da default ON ama SDK
    // sürümleri arası garanti için explicit. Cache büyüklüğü unlimited:
    // leaderboard + score yazımları offline'da queue'da bekler, online'a
    // dönünce flush olur. Initialize'dan sonra Firestore'a ilk erişimden
    // ÖNCE çağrılmalı.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    await AuthService().ensureSignedIn();
  } catch (_) {}

  // Ads init — singleton, hata olursa sessiz devam.
  final adsService = AdsService();
  try {
    await adsService.init();
  } catch (_) {}

  // Audio init — menü müziği + SFX. Hata olursa ses çalmaz, app açılır.
  final audioService = AudioService();
  try {
    await audioService.init();
  } catch (_) {}

  // IAP init — store availability + purchase stream listener.
  // Hata olursa "remove ads" butonu disabled görünür, app açılır.
  final iapService = IapService();
  try {
    await iapService.init();
  } catch (_) {}

  // Notifications init — timezone + plugin setup. Permission yok henüz,
  // kullanıcı settings'ten toggle açtığında istenir.
  final notificationService = NotificationService();
  try {
    await notificationService.init();
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        adsServiceProvider.overrideWithValue(adsService),
        audioServiceProvider.overrideWithValue(audioService),
        iapServiceProvider.overrideWithValue(iapService),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: _IapBridge(
        iap: iapService,
        child: const _OnlineSyncListener(
          child: _AppOpenLifecycle(child: FindMathApp()),
        ),
      ),
    ),
  );
}

/// IAP purchase callback'lerini Riverpod state'ine bağlar:
/// - Başarılı satın alım/restore → premiumProvider.markPremium + analytics event
/// - Hata → snackbar (UI seviyesinde, settings ekranı dinler)
///
/// Bu bridge widget tree'nin en üstünde durur, ProviderScope altında.
class _IapBridge extends ConsumerStatefulWidget {
  final IapService iap;
  final Widget child;
  const _IapBridge({required this.iap, required this.child});

  @override
  ConsumerState<_IapBridge> createState() => _IapBridgeState();
}

class _IapBridgeState extends ConsumerState<_IapBridge> {
  @override
  void initState() {
    super.initState();
    widget.iap.onPurchased = () {
      // ignore: discarded_futures
      ref.read(premiumProvider.notifier).setPremium(true);
      // Analytics: satın alım event'i (Firebase Analytics dashboard'da görünür)
      final price = widget.iap.product?.price ?? '';
      final currency = widget.iap.product?.currencyCode ?? '';
      _logPurchase(price: price, currency: currency);
    };
    // Callback set edildi → buffer'daki event'leri replay et. Cold start'ta
    // OS pending purchase queue'sundaki event'ler IapService.init sırasında
    // emit edilmiş ama callback henüz set değildi; şimdi onları yakalıyoruz.
    // Bu fix olmadan: pending kart işlemi olan kullanıcı uygulamayı açıyor,
    // listener bağlanır bağlanmaz event geçiyor ama premium aktif olmuyor →
    // kullanıcı parasını kaybediyor.
    widget.iap.attachBridge();
  }

  @override
  void dispose() {
    // Best practice — uygulama kapanırken stream subscription cancel.
    // Pratikte OS proc'u temizliyor, ama leak-free olmak iyi.
    // ignore: discarded_futures
    widget.iap.dispose();
    super.dispose();
  }

  void _logPurchase({required String price, required String currency}) {
    // Firebase Analytics native 'purchase' event şeması
    // ignore: discarded_futures
    ref.read(analyticsProvider).logEvent(
      name: 'purchase',
      parameters: {
        'item_id': IapService.productId,
        'item_name': 'remove_ads',
        'currency': currency,
        // value parametresi numerik bekler; price string formatı
        // ("$2.99", "₺79,99" gibi) içerebilir, sayısal kısmı ayıklayalım
        'value': _parsePrice(price),
      },
    );
  }

  double _parsePrice(String raw) {
    // İlk numerik bloğu bul (basit regex)
    final m = RegExp(r'[\d.,]+').firstMatch(raw);
    if (m == null) return 0;
    final cleaned = m.group(0)!.replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// App background → foreground geçişinde App Open ad göster.
/// İlk cold-start'ta gösterMEZ (ilk launch zaten splash'ı görüyor).
class _AppOpenLifecycle extends ConsumerStatefulWidget {
  final Widget child;
  const _AppOpenLifecycle({required this.child});

  @override
  ConsumerState<_AppOpenLifecycle> createState() => _AppOpenLifecycleState();
}

class _AppOpenLifecycleState extends ConsumerState<_AppOpenLifecycle>
    with WidgetsBindingObserver {
  bool _appWasInBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _appWasInBackground = true;
    } else if (state == AppLifecycleState.resumed && _appWasInBackground) {
      _appWasInBackground = false;
      // /game rotasındaysak GameScreen kendi `didChangeAppLifecycleState`'i
      // üzerinden AppOpenAd'i + timer pause/resume orkestrasyonunu yapar.
      // Buradan çağrı yaparsak iki yerden showAppOpen tetiklenir → race +
      // timer adaletsizliği. Yalnız game aktif değilken (menü, settings,
      // result vb.) buradan göster.
      if (ref.read(gameActiveProvider)) return;
      // ignore: discarded_futures
      ref.read(adsControllerProvider).showAppOpen();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Connectivity stream listener — offline → online geçişinde lokal high score'u
/// cloud'a yansıtır. Kullanıcı offline'da rekorunu kırdıysa, online'a dönünce
/// otomatik leaderboard'a gider (bir sonraki game over'ı beklemeden).
///
/// `scoreSyncControllerProvider.recordIfPossible` zaten auth + username
/// kontrolü yapar; ikisinden biri yoksa silentten no-op.
class _OnlineSyncListener extends ConsumerStatefulWidget {
  final Widget child;
  const _OnlineSyncListener({required this.child});

  @override
  ConsumerState<_OnlineSyncListener> createState() =>
      _OnlineSyncListenerState();
}

class _OnlineSyncListenerState extends ConsumerState<_OnlineSyncListener> {
  bool? _wasOnline;

  /// Offline → online geçişinde 3 adım sıralı çalışır:
  /// 1) Auth retry — anonymous sign-in (cold start'ta network yoksa fail
  ///    olduysa, şimdi başarılı olur, uid alınır).
  /// 2) Username cloud sync — lokal username varsa Firestore /users/{uid}'e
  ///    yaz (kullanıcı offline'da onboarding yaptıysa cloud'da yoktu).
  /// 3) Best score sync — lokal high score'u cloud /scores/{uid}'e best-only
  ///    modda yaz (totals'a dokunma; gerçek bir oyun oynanmadı, sadece retry).
  /// Her adım kendi try/catch'i var, biri fail olsa bile diğerleri devam eder.
  Future<void> _onBackOnline() async {
    // 1) Auth retry — provider üzerinden (yeni instance açma, FirebaseAuth
    //    singleton ama tutarlılık için aynı service'i kullan).
    await ref.read(authServiceProvider).ensureSignedIn();
    // 2) Username cloud sync (idempotent)
    await ref.read(usernameProvider.notifier).syncToCloudIfNeeded();
    // 3) Best-only sync — totals şişirilmesin; bestStreak persistent değerden
    //    okunur (bilinmiyorsa cloud'daki korunur).
    final highScore = ref.read(highScoreProvider);
    if (highScore > 0) {
      final localBestStreak = ref.read(bestStreakProvider);
      await ref.read(scoreSyncControllerProvider).syncBestOnly(
            score: highScore,
            bestStreak: localBestStreak > 0 ? localBestStreak : null,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<bool>>(connectivityStreamProvider, (prev, next) {
      next.whenData((isOnline) {
        // İlk değerde sadece flag set et (geçiş değil)
        if (_wasOnline == null) {
          _wasOnline = isOnline;
          return;
        }
        // Offline → online geçişi yakalandı
        if (_wasOnline == false && isOnline == true) {
          _wasOnline = true;
          // ignore: discarded_futures
          _onBackOnline();
        } else {
          _wasOnline = isOnline;
        }
      });
    });
    return widget.child;
  }
}
