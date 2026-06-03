import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hangi leaderboard listesi gösteriliyor: classic 24-game ya da Flash mode.
/// Persistent değil — settings'i tutar gibi davranmıyor, kullanıcı sekme
/// seçimi her oturumda sıfırlanır (classic default). Flash unlock olmadıysa
/// UI tab seçiciyi gizler veya disable eder.
enum LeaderboardMode { classic, flash }

class LeaderboardModeNotifier extends Notifier<LeaderboardMode> {
  @override
  LeaderboardMode build() => LeaderboardMode.classic;

  void set(LeaderboardMode mode) => state = mode;
}

final leaderboardModeProvider =
    NotifierProvider<LeaderboardModeNotifier, LeaderboardMode>(
        LeaderboardModeNotifier.new);
