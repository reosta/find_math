import 'dart:math';

import 'package:find_math/features/game/domain/puzzle_solver.dart';
import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/game/model/puzzle.dart';

/// Çözülebilir Puzzle üretir. Strateji:
/// 1) Zorluğa göre 4 farklı sayı seç (küçük + opsiyonel büyük).
/// 2) Bu 4 sayıdan +,−,×,÷ ve parantezlerle ulaşılabilen tüm tam sayı
///    sonuçlarını solver'la enumerate et.
/// 3) Hedef aralığında olanlar arasından rastgele bir hedef seç.
/// 4) O hedef için tüm çözümleri bul (hint + nadirlik metadata için).
///
/// Bu yaklaşım çözümsüz puzzle üretmeyi imkânsız kılar.
class PuzzleGenerator {
  static final _defaultRng = Random();

  /// Trainer mode için sayı havuzu — kolay'ın 1-10'undan daha dar.
  static const _trainerNumberPool = <int>[1, 2, 3, 4, 5, 6, 7];
  /// Trainer mode için target aralığı — kolay'ın 10-50'sinden daha küçük.
  static const _trainerTargetMin = 5;
  static const _trainerTargetMax = 25;

  /// `rng` verilirse deterministik (daily challenge için seed'lenmiş Random).
  /// Verilmezse global random.
  ///
  /// `trainer: true` (Practice modu) → settings'teki zorluktan bağımsız,
  /// kolay'dan da daha kolay sabit profil: 1-7 sayı havuzu, target 5-25,
  /// büyük sayı yok. Stresziz antrenman için.
  static Puzzle generate(
    Difficulty difficulty, {
    Random? rng,
    bool trainer = false,
  }) {
    final r = rng ?? _defaultRng;
    final targetMin = trainer ? _trainerTargetMin : difficulty.targetMin;
    final targetMax = trainer ? _trainerTargetMax : difficulty.targetMax;

    for (var attempt = 0; attempt < 50; attempt++) {
      final numbers = trainer
          ? _pickTrainerNumbers(r)
          : _pickNumbers(difficulty, r);
      final reachable = PuzzleSolver.reachableIntTargets(numbers);
      final inRange = reachable
          .where((t) => t >= targetMin && t <= targetMax)
          .toList()
        ..sort();
      if (inRange.isEmpty) continue;

      final target = inRange[r.nextInt(inRange.length)];
      final solutions = PuzzleSolver.findSolutions(numbers, target);

      return Puzzle(
        numbers: numbers,
        target: target,
        solutionCount: solutions.length,
        exampleSolution: solutions.isNotEmpty ? solutions.first : '',
      );
    }
    return const Puzzle(
      numbers: [2, 3, 5, 7],
      target: 17,
      solutionCount: 1,
      exampleSolution: '2 × 5 + 7',
    );
  }

  /// Trainer numbers — küçük ve büyük sayı yok, 4 farklı küçük sayı.
  static List<int> _pickTrainerNumbers(Random r) {
    final pool = [..._trainerNumberPool]..shuffle(r);
    return pool.take(4).toList()..shuffle(r);
  }

  static List<int> _pickNumbers(Difficulty d, Random r) {
    final result = <int>{};
    final largePool = [...d.largeNumberPool];
    final desiredLarge = d.maxLargeNumbers > 0 ? r.nextInt(d.maxLargeNumbers + 1) : 0;
    for (var i = 0; i < desiredLarge && largePool.isNotEmpty; i++) {
      final picked = largePool.removeAt(r.nextInt(largePool.length));
      result.add(picked);
    }
    final smallShuffled = [...DifficultyConfig.smallNumberPool]..shuffle(r);
    for (final n in smallShuffled) {
      if (result.length >= 4) break;
      result.add(n);
    }
    return result.toList()..shuffle(r);
  }
}
