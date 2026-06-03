import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/features/leaderboard/model/player.dart';

/// Sıralama state'i. Firestore'dan canlı stream alır. Dummy fallback YOK —
/// gerçek state (loading / error / empty / hasData) yansır ki sorunlar
/// görünür olsun.
class LeaderboardState {
  final List<Player> players;
  final bool isLoading;
  final bool hasError;

  const LeaderboardState({
    this.players = const [],
    this.isLoading = false,
    this.hasError = false,
  });

  bool get isEmpty => !isLoading && players.isEmpty;

  /// Top 3 podyum oyuncusu (rank'a göre).
  List<Player> get podium =>
      players.where((p) => p.rank <= 3).toList()
        ..sort((a, b) => a.rank.compareTo(b.rank));

  /// 4 ve sonrası, liste için.
  List<Player> get rest => players.where((p) => p.rank >= 4).toList();
}

final leaderboardViewModelProvider = Provider<LeaderboardState>((ref) {
  final async = ref.watch(topScoresStreamProvider);
  return async.when(
    data: (entries) {
      final players = <Player>[];
      for (var i = 0; i < entries.length; i++) {
        final e = entries[i];
        players.add(Player(
          rank: i + 1,
          name: e.username,
          score: e.bestScore,
        ));
      }
      return LeaderboardState(players: players);
    },
    loading: () => const LeaderboardState(isLoading: true),
    error: (_, __) => const LeaderboardState(hasError: true),
  );
});
