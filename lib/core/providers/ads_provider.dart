import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/premium_provider.dart';
import 'package:find_math/services/ads_service.dart';

/// Singleton AdsService. App start'ta init edilir.
final adsServiceProvider = Provider<AdsService>((ref) => AdsService());

/// Reklam tetikleme yardımcısı — premium kontrolü burada yapılır.
/// Bu provider'ı kullanırsan reklam premium kullanıcılara gösterilmez.
class AdsController {
  final Ref ref;
  AdsController(this.ref);

  bool get _isPremium => ref.read(premiumProvider);
  AdsService get _service => ref.read(adsServiceProvider);

  Future<bool> maybeShowGameOverInterstitial() async {
    if (_isPremium) return false;
    return _service.maybeShowInterstitialOnGameOver();
  }

  Future<bool> showInterstitial() async {
    if (_isPremium) return false;
    return _service.showInterstitial();
  }

  bool get isRewardedReady => !_isPremium && _service.isRewardedReady;

  Future<bool> showRewarded({required void Function() onReward}) async {
    if (_isPremium) {
      onReward();
      return true;
    }
    return _service.showRewarded(onReward: onReward);
  }

  Future<bool> showAppOpen() async {
    if (_isPremium) return false;
    return _service.showAppOpenIfReady();
  }
}

final adsControllerProvider =
    Provider<AdsController>((ref) => AdsController(ref));
