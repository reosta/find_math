import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kHasPlayedKey = 'has_played';

/// Kullanıcı en az bir oyun tamamladı mı? Koleksiyon ve sıralama sekmeleri
/// ilk oyun bitene kadar kilitlidir. Persistent (shared_preferences).
class HasPlayedNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kHasPlayedKey) ?? false;
  }

  Future<void> markPlayed() async {
    if (state) return;
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kHasPlayedKey, true);
  }

  Future<void> reset() async {
    state = false;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kHasPlayedKey, false);
  }
}

final hasPlayedProvider =
    NotifierProvider<HasPlayedNotifier, bool>(HasPlayedNotifier.new);
