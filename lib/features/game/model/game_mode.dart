/// Oyun modu. Her birinin kendi süre/can/puzzle akışı var:
/// - `classic`:  per-puzzle timer (zorluk bazlı), 3 can, sürekli yeni puzzle.
///               Süre 0 → her 5sn'de 1 can drain. Yanlış → -süre + can.
/// - `daily`:    gün başına 1 deterministik puzzle, 3 can, süre yok.
/// - `review`:   son kaybedilen puzzle'ı tek başına çözmek için. Süre yok,
///               can düşmez, doğru cevap → menüye dön. Skor takibi yok.
/// - `comboRun`: hardcore — classic akışı + 1 can + skip yok. 1 yanlış =
///               oyun biter. En uzun zincir hedefi.
/// - `practice`: stressiz antrenman — süre yok, can sonsuz, skip/hint
///               ücretsiz. Skor persist olmaz; sadece koleksiyona puzzle ekler.
///
/// Not: Flash Aritmetik modu bu enum'a dahil DEĞİL — kendi `/flash` ekranı,
/// kendi state machine'i (`FlashViewModel`) ve `flashHighScoreProvider`'ı var.
/// 24-game mekaniğinden tamamen bağımsız olduğundan `GameMode`'a girmesi
/// yapay olurdu (`GameViewModel` Flash mantığını bilmiyor).
enum GameMode { classic, daily, review, comboRun, practice }
