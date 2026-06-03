/// Sıralama tablosundaki oyuncu kaydı.
class Player {
  final int rank;
  final String name;
  final int score;
  final bool isYou;

  const Player({
    required this.rank,
    required this.name,
    required this.score,
    this.isYou = false,
  });
}
