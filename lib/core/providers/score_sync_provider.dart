import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/leaderboard_mode_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/services/score_service.dart';

final scoreServiceProvider = Provider<ScoreService>((ref) => ScoreService());

/// Game over'da çağrılan helper. Auth + username varsa cloud'a yazar;
/// yoksa sessizce no-op (lokal hâlâ çalışır).
class ScoreSyncController {
  final Ref ref;
  ScoreSyncController(this.ref);

  Future<void> recordIfPossible({
    required int score,
    required int bestStreak,
    required int correctCount,
    required int wrongCount,
  }) async {
    final uid = ref.read(uidProvider);
    final username = ref.read(usernameProvider);
    if (uid == null || username == null || username.isEmpty) return;
    try {
      await ref.read(scoreServiceProvider).recordScore(
            uid: uid,
            username: username,
            score: score,
            bestStreak: bestStreak,
            correctCount: correctCount,
            wrongCount: wrongCount,
          );
    } catch (_) {
      // Network/permission hatası — lokal hâlâ doğru, sessiz devam.
    }
  }

  /// Sadece "en yüksek skor" senkronu — totalGames/Correct/Wrong'a dokunmaz.
  /// Offline → online geçişinde retry için: lokalde biriken highScore'u
  /// cloud'a yansıt, ama gerçek bir oyun oynanmadığı için totals şişirme.
  /// `bestStreak` null verilirse cloud'daki mevcut bestStreak korunur.
  Future<void> syncBestOnly({
    required int score,
    int? bestStreak,
  }) async {
    final uid = ref.read(uidProvider);
    final username = ref.read(usernameProvider);
    if (uid == null || username == null || username.isEmpty) return;
    try {
      await ref.read(scoreServiceProvider).recordBestScoreOnly(
            uid: uid,
            username: username,
            score: score,
            bestStreak: bestStreak,
          );
    } catch (_) {
      // Sessiz fail — bir sonraki online geçişte yine denenir.
    }
  }

  /// Flash Aritmetik skoru cloud'a yaz. Game over'da çağrılır. Auth + username
  /// yoksa no-op. Classic'ten ayrı bir field (bestFlashScore) güncellenir.
  Future<void> recordFlashIfPossible({required int score}) async {
    final uid = ref.read(uidProvider);
    final username = ref.read(usernameProvider);
    if (uid == null || username == null || username.isEmpty) return;
    try {
      await ref.read(scoreServiceProvider).recordFlashScore(
            uid: uid,
            username: username,
            score: score,
          );
    } catch (_) {
      // Network/permission hatası — sessiz devam.
    }
  }
}

final scoreSyncControllerProvider =
    Provider<ScoreSyncController>((ref) => ScoreSyncController(ref));

/// Top N leaderboard entries (Firestore stream) — aktif moda göre değişir.
/// `leaderboardModeProvider` ile classic/flash arasında geçiş yapılır.
final topScoresStreamProvider = StreamProvider<List<LeaderEntry>>((ref) {
  final mode = ref.watch(leaderboardModeProvider);
  final service = ref.read(scoreServiceProvider);
  switch (mode) {
    case LeaderboardMode.classic:
      return service.topScoresStream(limit: 50);
    case LeaderboardMode.flash:
      return service.topFlashScoresStream(limit: 50);
  }
});
