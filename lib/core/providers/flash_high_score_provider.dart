import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kFlashHighScoreKey = 'flash_high_score_v1';

/// Flash Aritmetik mod'unun en yüksek skoru. Classic 24-game ile **ayrı**
/// — iki mod farklı becerileri test ediyor, ortak skor yanıltıcı olur.
/// Lokal persistent + cloud sync (`/scores/{uid}.bestFlashScore`).
class FlashHighScoreNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getInt(_kFlashHighScoreKey) ?? 0;
  }

  /// Yeni skor mevcut en yüksekten büyükse kaydet (lokal + cloud).
  /// true = güncellendi.
  Future<bool> recordIfBest(int score) async {
    if (score <= state) return false;
    state = score;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kFlashHighScoreKey, score);
    // Cloud sync — fire-and-forget, auth + username yoksa no-op.
    // ignore: discarded_futures
    ref.read(scoreSyncControllerProvider).recordFlashIfPossible(score: score);
    return true;
  }

  /// Sessiz set — cloud restore'da kullanılır (cloud'dan gelen değeri
  /// lokale yazar, cloud'a yeniden yazmaz).
  Future<void> setSilent(int score) async {
    state = score;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kFlashHighScoreKey, score);
  }
}

final flashHighScoreProvider =
    NotifierProvider<FlashHighScoreNotifier, int>(FlashHighScoreNotifier.new);
