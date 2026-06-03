import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

/// Anonim user için hesap bağlama nudge'ları — iki ayrı persistent flag:
///   1) `linkBannerDismissed` (leaderboard sekmesi üstündeki banner)
///   2) `linkHighScorePromptShown` (yeni rekor + leaderboard threshold popup)
///
/// İki flag de **bir kez true** olduktan sonra tekrar gösterilmez. Settings'te
/// "hesabımı bağla" zaten her zaman görünür (linked değilse), nudge'lar
/// tekrarlı olunca sıkıcı oluyor.
const _kLinkBannerDismissedKey = 'link_banner_dismissed_v1';
const _kLinkHighScorePromptShownKey = 'link_highscore_prompt_shown_v1';

class LinkBannerDismissedNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kLinkBannerDismissedKey) ?? false;
  }

  Future<void> markDismissed() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kLinkBannerDismissedKey, true);
  }
}

final linkBannerDismissedProvider =
    NotifierProvider<LinkBannerDismissedNotifier, bool>(
        LinkBannerDismissedNotifier.new);

class LinkHighScorePromptShownNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kLinkHighScorePromptShownKey) ?? false;
  }

  Future<void> markShown() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kLinkHighScorePromptShownKey, true);
  }
}

final linkHighScorePromptShownProvider =
    NotifierProvider<LinkHighScorePromptShownNotifier, bool>(
        LinkHighScorePromptShownNotifier.new);
