import 'flash_step.dart';

/// UI'nın hangi fazda olduğunu söyler.
///   - `stageBanner`: yeni stage'e geçildi — "Aşama N — yeni zorluk!" celebration
///                    (~2.2 sn), sonra intro
///   - `intro`: "hazır ol" geri sayım (~2.4 sn)
///   - `flashing`: adımlar **tek tek** sırayla flash'lanıyor — biri görünür,
///                 sonra kaybolur, sonraki gelir (kullanıcı refleksle takip)
///   - `recap`: **tüm sequence bir kerede** ekranda (~1.5 sn) — kullanıcı son
///              kez tümünü görür, akılda tutmak için ek hatırlatma
///   - `answering`: "= ?" + 4 şık, kullanıcı seçer
///   - `feedback`: doğru/yanlış kısa animasyon (sonra `nextRound` veya
///                 `gameOver`)
///   - `gameOver`: can bitti, result ekranına dönüş
enum FlashPhase {
  stageBanner,
  intro,
  flashing,
  recap,
  answering,
  feedback,
  gameOver,
}

/// Flash Aritmetik state. ViewModel `FlashViewModel` (`Notifier<FlashState>`)
/// üzerinden güncellenir. Persistent değil — her game fresh.
class FlashState {
  /// Aktif tur (1-based). Tur ilerledikçe zorluk auto-escalate.
  final int round;
  /// Toplam skor.
  final int score;
  /// Kalan can — 0 olunca `gameOver`.
  final int lives;
  /// Bu turda gösterilen adım dizisi (sayılar + operatörler). Bir
  /// `_evaluator` ile beklenen sonuç hesaplanır.
  final List<FlashStep> sequence;
  /// `sequence` içinde şu an gösterilen index. `flashing` fazında artar;
  /// `answering`'e geçerken `sequence.length`'e eşitlenir.
  final int currentStepIndex;
  /// Bu turun doğru cevabı (sequence değerlendirilmiş).
  final int correctAnswer;
  /// 4 cevap şıkkı — biri doğru, üçü distractor (yakın yanlış).
  /// Sıralı 2x2 grid'de gösterilir.
  final List<int> choices;
  /// Doğru bilen turları üst üste say — score multiplier için. Yanlış
  /// olunca 0'a düşer.
  final int streak;
  final int bestStreak;
  /// Toplam doğru/yanlış sayımı (sonuç ekranı için).
  final int correctCount;
  final int wrongCount;
  /// Kalan ipucu hakkı — `useHint()` çağrısıyla azalır. Bittiğinde reklam
  /// ile bir tane daha kazanılabilir (`useHintAfterAd`).
  final int hintsRemaining;
  /// Toplam kullanılan ipucu (replay sayısı dahil reklamla gelen ipuçları).
  final int hintsUsed;
  /// Bu turun cevap süresi (ms) — stage'e göre değişir (6-12sn).
  /// View countdown bar hesaplamak için kullanır.
  final int answerTimeMs;
  /// `answering` fazına geçildiği an (epoch ms). `null` = answering değil.
  /// View countdown bar'da kalan süreyi hesaplar:
  /// `remaining = answerTimeMs - (now - answerStartedAt)`.
  final int? answerStartedAtMs;
  /// Son doğru cevapta kazanılan hız bonusu (0 = yok, 50 = hızlı).
  /// View `ref.listen` ile değişimi yakalar, "+50 hızlı!" floating text
  /// gösterir. Her yeni tur'da 0'a sıfırlanır.
  final int lastSpeedBonus;
  /// Faz; UI hangi widget'ı göstereceğini buna göre seçer.
  final FlashPhase phase;
  /// `feedback` fazında: son cevap doğru muydu? UI yeşil/kırmızı pulse
  /// göstermek için kullanır.
  final bool? lastAnswerCorrect;
  /// Game over olduğunda "kazandı mı" — Flash'ta her zaman skor tabanlı,
  /// belirli bir win threshold yok; result ekranı bunu kullanmıyor. Tutarlılık
  /// için durdu (Classic state shape'ine yakın).
  bool get isOver => phase == FlashPhase.gameOver;

  const FlashState({
    required this.round,
    required this.score,
    required this.lives,
    required this.sequence,
    required this.currentStepIndex,
    required this.correctAnswer,
    required this.choices,
    required this.streak,
    required this.bestStreak,
    required this.correctCount,
    required this.wrongCount,
    required this.hintsRemaining,
    required this.hintsUsed,
    required this.answerTimeMs,
    required this.phase,
    this.answerStartedAtMs,
    this.lastSpeedBonus = 0,
    this.lastAnswerCorrect,
  });

  FlashState copyWith({
    int? round,
    int? score,
    int? lives,
    List<FlashStep>? sequence,
    int? currentStepIndex,
    int? correctAnswer,
    List<int>? choices,
    int? streak,
    int? bestStreak,
    int? correctCount,
    int? wrongCount,
    int? hintsRemaining,
    int? hintsUsed,
    int? answerTimeMs,
    int? answerStartedAtMs,
    int? lastSpeedBonus,
    FlashPhase? phase,
    bool? lastAnswerCorrect,
  }) =>
      FlashState(
        round: round ?? this.round,
        score: score ?? this.score,
        lives: lives ?? this.lives,
        sequence: sequence ?? this.sequence,
        currentStepIndex: currentStepIndex ?? this.currentStepIndex,
        correctAnswer: correctAnswer ?? this.correctAnswer,
        choices: choices ?? this.choices,
        streak: streak ?? this.streak,
        bestStreak: bestStreak ?? this.bestStreak,
        correctCount: correctCount ?? this.correctCount,
        wrongCount: wrongCount ?? this.wrongCount,
        hintsRemaining: hintsRemaining ?? this.hintsRemaining,
        hintsUsed: hintsUsed ?? this.hintsUsed,
        answerTimeMs: answerTimeMs ?? this.answerTimeMs,
        answerStartedAtMs: answerStartedAtMs ?? this.answerStartedAtMs,
        lastSpeedBonus: lastSpeedBonus ?? this.lastSpeedBonus,
        phase: phase ?? this.phase,
        lastAnswerCorrect: lastAnswerCorrect,
      );
}
