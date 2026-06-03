/// Tek bir puzzle: 4 farklı sayı + hedef + çözüm metadata'sı.
class Puzzle {
  final List<int> numbers; // her zaman 4 farklı sayı
  final int target;
  final int solutionCount; // kaç farklı çözüm yolu var
  final String exampleSolution; // ipucu/çözüm gösterimi için bir örnek

  const Puzzle({
    required this.numbers,
    required this.target,
    required this.solutionCount,
    required this.exampleSolution,
  });

  /// Bir Puzzle, çözüm yolu sayısına göre kaba zorluk: az çözüm → daha zor.
  PuzzleRarity get rarity {
    if (solutionCount == 1) return PuzzleRarity.epic;
    if (solutionCount <= 3) return PuzzleRarity.rare;
    if (solutionCount <= 8) return PuzzleRarity.uncommon;
    return PuzzleRarity.common;
  }
}

/// Çözüm yolu sayısına göre nadirlik. Koleksiyon ekranında renk/etiket için.
enum PuzzleRarity { common, uncommon, rare, epic }
