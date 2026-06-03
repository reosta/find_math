import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/services/account_service.dart';

const _kTutorialDoneKey = 'interactive_tutorial_done_v1';
const _kCloudField = 'tutorialDone';

/// Interactive tutorial (TutorialScreen) tamamlandı mı?
/// **Tek seferlik** — bir kez gösterilir, sonra tekrar gösterilmez.
/// Splash → username submit → tutorialDone=false ise /tutorial'a yönlendirir.
///
/// **Cross-device sync**: `markDone` cloud'a da yazar (`/users/{uid}.tutorialDone`)
/// → başka cihaza geçince restore'da geri çekilir, kullanıcı tutorial'ı
/// tekrar görmez. Restore akışı için `setSilent` lokal-only yazım.
class TutorialDoneNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kTutorialDoneKey) ?? false;
  }

  Future<void> markDone() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kTutorialDoneKey, true);
    // Cloud sync — fire-and-forget. UID yoksa AccountService sessiz no-op.
    // ignore: discarded_futures
    ref.read(accountServiceProvider).setProfileFlag(_kCloudField, true);
  }

  /// Cloud restore'da kullanılır — lokali yaz, cloud'a re-write yapma.
  Future<void> setSilent(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kTutorialDoneKey, value);
  }
}

final tutorialDoneProvider =
    NotifierProvider<TutorialDoneNotifier, bool>(TutorialDoneNotifier.new);
