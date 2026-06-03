enum Difficulty { kolay, orta, zor, usta }

extension DifficultyLabel on Difficulty {
  String get label => switch (this) {
        Difficulty.kolay => 'kolay',
        Difficulty.orta => 'orta',
        Difficulty.zor => 'zor',
        Difficulty.usta => 'usta',
      };
}

/// Zorluk seviyesi konfigürasyonu — sayı havuzu, hedef aralığı, maks büyük sayı.
extension DifficultyConfig on Difficulty {
  /// Hedef sayı minimum.
  int get targetMin => switch (this) {
        Difficulty.kolay => 10,
        Difficulty.orta => 50,
        Difficulty.zor => 100,
        Difficulty.usta => 100,
      };

  /// Hedef sayı maksimum.
  int get targetMax => switch (this) {
        Difficulty.kolay => 50,
        Difficulty.orta => 200,
        Difficulty.zor => 500,
        Difficulty.usta => 999,
      };

  /// 4 sayıdan kaç tanesi büyük (Countdown stili) olabilir.
  int get maxLargeNumbers => switch (this) {
        Difficulty.kolay => 0,
        Difficulty.orta => 1,
        Difficulty.zor => 2,
        Difficulty.usta => 2,
      };

  /// Büyük sayı havuzu.
  List<int> get largeNumberPool => switch (this) {
        Difficulty.kolay => const [],
        Difficulty.orta => const [25],
        Difficulty.zor => const [25, 50],
        Difficulty.usta => const [25, 50, 75, 100],
      };

  /// Küçük sayı havuzu (her zorluk için aynı).
  static const smallNumberPool = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  /// "Won" sayılma eşiği. ResultScreen başlığı bu eşiğe göre seçilir.
  int get winThreshold => switch (this) {
        Difficulty.kolay => 500,
        Difficulty.orta => 1000,
        Difficulty.zor => 2000,
        Difficulty.usta => 3000,
      };
}

/// Süre konfigürasyonu (per-puzzle timer mantığı).
/// Her puzzle başında [puzzleTimeSeconds] kadar süre verilir; doğru cevap →
/// yeni puzzle taze süre, skip → yeni puzzle süresinin %[skipTimePercent]'i,
/// yanlış cevap → süre [wrongPenaltySeconds] kadar düşer + 1 can.
extension DifficultyTime on Difficulty {
  /// Puzzle başına verilen süre (saniye). Kullanıcı testlerinde 75/95/115/135
  /// stres yarattı; %30-35 cömertlik ile yenilendi. Wrong penalty aynı kaldı
  /// (3/6/12/18) — yanlış cevap yine ders verici, sadece sıfırdan başlama
  /// hissi yok.
  int get puzzleTimeSeconds => switch (this) {
        Difficulty.kolay => 100,
        Difficulty.orta => 125,
        Difficulty.zor => 155,
        Difficulty.usta => 185,
      };

  /// Yanlış cevap süre cezası (saniye).
  int get wrongPenaltySeconds => switch (this) {
        Difficulty.kolay => 3,
        Difficulty.orta => 6,
        Difficulty.zor => 12,
        Difficulty.usta => 18,
      };

  /// Skip sonrası yeni puzzle süresi: [puzzleTimeSeconds] × skipTimePercent.
  /// %75 — skip 3 hakla sınırlı zaten, "ücretsiz kaçış" değil ama taze.
  double get skipTimePercent => 0.75;
}
