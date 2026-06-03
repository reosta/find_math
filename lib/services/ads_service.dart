import 'dart:async';
import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob test ID'leri. Production'a geçişte burası değişir (veya remote
/// config'ten gelir). Reklam türleri:
/// - Interstitial: game over → menüye geçişte ara sıra
/// - Rewarded: ekstra skip / ücretsiz hint
/// - App Open: background → foreground geçişinde
class AdUnitIds {
  // ─── Test app IDs (AndroidManifest.xml ve Info.plist'e eklenir) ───
  // Android: ca-app-pub-3940256099942544~3347511713
  // iOS:     ca-app-pub-3940256099942544~1458002511

  static String get interstitial =>
      Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712'
          : 'ca-app-pub-3940256099942544/4411468910';

  static String get rewarded =>
      Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/5224354917'
          : 'ca-app-pub-3940256099942544/1712485313';

  static String get appOpen =>
      Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/9257395921'
          : 'ca-app-pub-3940256099942544/5575463023';
}

/// Reklam orkestratörü.
/// - Pre-load mantığı (kullanıcıyı bekletmeyiz)
/// - Frequency caps (kullanıcı sıkılmasın)
/// - Premium kontrolü dış katmanda yapılır (`isPremium` true ise hiç çağrılmaz)
class AdsService {
  // Loaded ad cache
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  AppOpenAd? _appOpen;

  // Loading flags (concurrent load'a izin yok)
  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;
  bool _loadingAppOpen = false;

  // Frequency control
  DateTime? _lastInterstitialAt;
  static const _minInterstitialGapSec = 90;

  /// 0–1 olasılıkla göstermek için sayaç. Her game over'da artar; mod 3'te 0
  /// olunca interstitial gösterilir (~her 3. oyunda 1 kez).
  int _gameOverCount = 0;
  static const _interstitialEveryNGames = 3;

  Future<void> init() async {
    await MobileAds.instance.initialize();
    // Pre-load all
    loadInterstitial();
    loadRewarded();
    loadAppOpen();
  }

  // ─── Interstitial ───────────────────────────────────

  void loadInterstitial() {
    if (_loadingInterstitial || _interstitial != null) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdUnitIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _loadingInterstitial = false;
        },
        onAdFailedToLoad: (_) {
          _interstitial = null;
          _loadingInterstitial = false;
        },
      ),
    );
  }

  /// Interstitial'i göster — frequency cap ve premium kontrolü dışarıda.
  /// Returns true if shown.
  Future<bool> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null) {
      loadInterstitial(); // bir sonrakine hazırla
      return false;
    }
    // Frequency cap: minimum 90s arası
    final now = DateTime.now();
    if (_lastInterstitialAt != null) {
      final gap = now.difference(_lastInterstitialAt!).inSeconds;
      if (gap < _minInterstitialGapSec) return false;
    }
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitial = null;
        loadInterstitial();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _interstitial = null;
        loadInterstitial();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    _lastInterstitialAt = now;
    await ad.show();
    return completer.future;
  }

  /// Game over sırasında çağrılır. Her N'inci oyunda interstitial dener
  /// (frequency cap'le birlikte).
  Future<bool> maybeShowInterstitialOnGameOver() async {
    _gameOverCount++;
    if (_gameOverCount % _interstitialEveryNGames != 0) return false;
    return showInterstitial();
  }

  // ─── Rewarded ───────────────────────────────────────

  void loadRewarded() {
    if (_loadingRewarded || _rewarded != null) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdUnitIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _loadingRewarded = false;
        },
        onAdFailedToLoad: (_) {
          _rewarded = null;
          _loadingRewarded = false;
        },
      ),
    );
  }

  bool get isRewardedReady => _rewarded != null;

  /// Rewarded ad göster. Tamamlanırsa (kullanıcı reklamı izleyene kadar)
  /// `onReward` çağrılır. Returns: gösterildi mi.
  Future<bool> showRewarded({required VoidCallback onReward}) async {
    final ad = _rewarded;
    if (ad == null) {
      loadRewarded();
      return false;
    }
    var rewardEarned = false;
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewarded = null;
        loadRewarded();
        if (rewardEarned) onReward();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _rewarded = null;
        loadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, __) {
      rewardEarned = true;
    });
    return completer.future;
  }

  // ─── App Open ───────────────────────────────────────

  void loadAppOpen() {
    if (_loadingAppOpen || _appOpen != null) return;
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: AdUnitIds.appOpen,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          _loadingAppOpen = false;
        },
        onAdFailedToLoad: (_) {
          _appOpen = null;
          _loadingAppOpen = false;
        },
      ),
    );
  }

  bool _appOpenShowing = false;

  Future<bool> showAppOpenIfReady() async {
    final ad = _appOpen;
    if (ad == null || _appOpenShowing) {
      loadAppOpen();
      return false;
    }
    _appOpenShowing = true;
    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _appOpen = null;
        _appOpenShowing = false;
        loadAppOpen();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _appOpen = null;
        _appOpenShowing = false;
        loadAppOpen();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show();
    return completer.future;
  }

  void dispose() {
    _interstitial?.dispose();
    _rewarded?.dispose();
    _appOpen?.dispose();
  }
}

/// Plain callback type alias.
typedef VoidCallback = void Function();
