import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/services/account_service.dart';

const _kTutorialShownKey = 'tutorial_shown_v1';
const _kCloudField = 'gameTutorialShown';

/// Game ekranı tutorial popup'ı bir kez gösterilsin diye flag. Persistent +
/// cross-device sync: `/users/{uid}.gameTutorialShown` üzerinden cihazlar
/// arası yansır — yeni cihaza link olunca popup tekrar gösterilmez.
class TutorialShownNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kTutorialShownKey) ?? false;
  }

  Future<void> markShown() async {
    if (state) return;
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kTutorialShownKey, true);
    // ignore: discarded_futures
    ref.read(accountServiceProvider).setProfileFlag(_kCloudField, true);
  }

  /// Cloud restore'da kullanılır — lokali yaz, cloud'a re-write yapma.
  Future<void> setSilent(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kTutorialShownKey, value);
  }

  Future<void> reset() async {
    state = false;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kTutorialShownKey, false);
  }
}

final tutorialShownProvider =
    NotifierProvider<TutorialShownNotifier, bool>(TutorialShownNotifier.new);
