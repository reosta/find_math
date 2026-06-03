import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/game/model/puzzle.dart';

/// Kaybedilen game'in son aktif puzzle'ı + zorluğu. ResultScreen'deki
/// "bu soruyu çöz" butonu, GameMode.review ile yeni game başlattığında
/// bu provider'dan okunur.
///
/// **In-memory only** — uygulama yeniden başlatıldığında temizlenir;
/// kullanıcı sadece "az önce kaybettiğim soru" için review modu açabilir.
class LastFailedPuzzleNotifier extends Notifier<LastFailedPuzzle?> {
  @override
  LastFailedPuzzle? build() => null;

  void set(Puzzle puzzle, Difficulty difficulty) {
    state = LastFailedPuzzle(puzzle: puzzle, difficulty: difficulty);
  }

  void clear() => state = null;
}

class LastFailedPuzzle {
  final Puzzle puzzle;
  final Difficulty difficulty;
  const LastFailedPuzzle({required this.puzzle, required this.difficulty});
}

final lastFailedPuzzleProvider =
    NotifierProvider<LastFailedPuzzleNotifier, LastFailedPuzzle?>(
        LastFailedPuzzleNotifier.new);
