import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kHighScoreClassicKey = 'high_score_classic';
const _kBestStreakKey = 'best_streak_v1';

/// Klasik mod en yüksek skor. Persistent (shared_preferences).
class HighScoreNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getInt(_kHighScoreClassicKey) ?? 0;
  }

  /// Yeni skor mevcut en yüksekten büyükse kaydet ve dön true.
  Future<bool> recordIfBest(int score) async {
    if (score <= state) return false;
    state = score;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kHighScoreClassicKey, score);
    return true;
  }

  Future<void> reset() async {
    state = 0;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kHighScoreClassicKey, 0);
  }
}

final highScoreProvider =
    NotifierProvider<HighScoreNotifier, int>(HighScoreNotifier.new);

/// Lifetime en yüksek streak. Cloud sync retry'da bestStreak=0 ile cloud'u
/// ezmemek için lokalde persist edilir. Game over'da kaydedilir.
class BestStreakNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getInt(_kBestStreakKey) ?? 0;
  }

  Future<bool> recordIfBest(int streak) async {
    if (streak <= state) return false;
    state = streak;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kBestStreakKey, streak);
    return true;
  }
}

final bestStreakProvider =
    NotifierProvider<BestStreakNotifier, int>(BestStreakNotifier.new);
