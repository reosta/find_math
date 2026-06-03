import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kPremiumKey = 'premium_no_ads_v1';

/// Reklamsız premium durumu. IAP entegrasyonu geldiğinde bu provider satın
/// alma durumuna göre güncellenecek; şu an manuel toggle (debug) + persistent.
///
/// **Tüm reklam tetikleyicileri** bu state'i kontrol eder; `true` ise reklam
/// gösterilmez.
class PremiumNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kPremiumKey) ?? false;
  }

  Future<void> setPremium(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kPremiumKey, value);
  }

  /// Debug/test için. IAP geldiğinde bunun yerine purchase callback kullanılır.
  Future<void> grantPremium() => setPremium(true);
  Future<void> revokePremium() => setPremium(false);
}

final premiumProvider =
    NotifierProvider<PremiumNotifier, bool>(PremiumNotifier.new);
