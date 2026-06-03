import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kNotifPromptShownKey = 'notification_prompt_shown_v1';

/// Bildirim soft-prompt gösterildi mi? Tutorial'ın sonunda **bir kez**
/// "bildirimleri açalım mı?" dialog'u açılır. Kullanıcı evet/hayır cevap verse
/// de bir daha sorulmaz; ileride settings'ten manuel açabilir.
class NotificationPromptShownNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kNotifPromptShownKey) ?? false;
  }

  Future<void> markShown() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kNotifPromptShownKey, true);
  }
}

final notificationPromptShownProvider =
    NotifierProvider<NotificationPromptShownNotifier, bool>(
        NotificationPromptShownNotifier.new);
