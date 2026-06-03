import 'difficulty.dart';
import 'expression_token.dart';
import 'puzzle.dart';

/// Bir oyun oturumunun anlık durumu (immutable).
/// İşin mantığı `GameViewModel`'da; bu sınıf sadece veri taşır.
///
/// Oyun kuralları (classic):
/// - 4 sayı verilir, hepsi farklı; kullanıcı +,−,×,÷ ve parantezlerle hedefe.
/// - **Per-puzzle timer**: her puzzle, zorluğa göre kendi süresiyle başlar.
///   Doğru → yeni puzzle taze süre. Skip → yeni puzzle %75 süre.
/// - Yanlış cevap = -1 can + zorluk bazlı süre cezası.
/// - Süre 0 → drain modu: her 5 saniyede 1 can düşer (canlar bitince game over).
/// - Hint = -50 puan + canlı sonuç bonusu (kullanıcının ifadesi anlık değerlenir).
class GameStateModel {
  final Difficulty difficulty;
  final Puzzle current;

  // Kullanıcı ifadesi
  final List<ExpressionToken> tokens;

  // İlerleme
  final int score;
  final int streak;
  final int bestStreak;
  final int lives;
  final int correctCount;
  final int wrongCount;
  final int hintsUsed;
  final int skipsUsed;

  /// Hint açılmışsa kaç token gösterildi (örn. ilk operatör → 1, sonraki → 3).
  final int hintRevealLength;

  /// Bu oturumda ulaşılmış en son streak milestone'ı (3, 5, 10, 15, 20).
  /// Yeni doğru cevapta bu eşiklerden birine ulaşılırsa UI tırnak gösterir.
  /// Yanlış cevap → 0'a sıfırlanır (streak sıfırlandığı için).
  final int lastStreakMilestone;

  /// Mevcut puzzle başladığından itibaren geçen saniye. Yeni puzzle / skip
  /// gelince 0'a sıfırlanır. Hint chip ekranda görünmek için bu değerin
  /// belirli bir eşiği geçmesini bekler ([GameViewModel.hintRevealAfterSeconds]).
  final int puzzleElapsedSeconds;

  /// Hint açıldığı anda etkinleşir; kullanıcının kurduğu ifadenin anlık
  /// sonucunu ekranda gösterir. Yeni puzzle gelince false'a sıfırlanır.
  final bool liveResultEnabled;

  // Süre (puzzle bazlı)
  final int timeRemaining;

  /// Mod-bazlı "kazandı" override'ı. Daily challenge'da tek puzzle çözüldüğünde
  /// true'ya çekilir — klasik mod skor-eşik mantığı daily'de geçerli olmadığı
  /// için (daily tek puzzle = ~150 puan, zor winThreshold = 2000). null ise
  /// `won` getter klasik mantıkla (score >= winThreshold) hesaplar.
  final bool? wonOverride;

  const GameStateModel({
    required this.difficulty,
    required this.current,
    required this.tokens,
    required this.score,
    required this.streak,
    required this.bestStreak,
    required this.lives,
    required this.correctCount,
    required this.wrongCount,
    required this.hintsUsed,
    required this.skipsUsed,
    required this.hintRevealLength,
    required this.timeRemaining,
    this.liveResultEnabled = false,
    this.lastStreakMilestone = 0,
    this.puzzleElapsedSeconds = 0,
    this.wonOverride,
  });

  /// Oyun bitti mi? (sadece can; süre 0 olduğunda drain devreye girer)
  bool get isOver => lives <= 0;

  /// "Won" sayılır mı? wonOverride set edilmişse (daily çözüldü gibi) onu
  /// kullanır; aksi halde klasik mantık: score >= winThreshold.
  bool get won => wonOverride ?? (score >= difficulty.winThreshold);

  /// Kullanıcının ifadesinde kullanılmış sayı kaynak indeksleri (0..3).
  Set<int> get usedNumberIndices {
    final s = <int>{};
    for (final t in tokens) {
      if (t is NumberToken) s.add(t.sourceIndex);
    }
    return s;
  }

  GameStateModel copyWith({
    Difficulty? difficulty,
    Puzzle? current,
    List<ExpressionToken>? tokens,
    int? score,
    int? streak,
    int? bestStreak,
    int? lives,
    int? correctCount,
    int? wrongCount,
    int? hintsUsed,
    int? skipsUsed,
    int? hintRevealLength,
    int? timeRemaining,
    bool? liveResultEnabled,
    int? lastStreakMilestone,
    int? puzzleElapsedSeconds,
    bool? wonOverride,
  }) =>
      GameStateModel(
        difficulty: difficulty ?? this.difficulty,
        current: current ?? this.current,
        tokens: tokens ?? this.tokens,
        score: score ?? this.score,
        streak: streak ?? this.streak,
        bestStreak: bestStreak ?? this.bestStreak,
        lives: lives ?? this.lives,
        correctCount: correctCount ?? this.correctCount,
        wrongCount: wrongCount ?? this.wrongCount,
        hintsUsed: hintsUsed ?? this.hintsUsed,
        skipsUsed: skipsUsed ?? this.skipsUsed,
        hintRevealLength: hintRevealLength ?? this.hintRevealLength,
        timeRemaining: timeRemaining ?? this.timeRemaining,
        liveResultEnabled: liveResultEnabled ?? this.liveResultEnabled,
        lastStreakMilestone: lastStreakMilestone ?? this.lastStreakMilestone,
        puzzleElapsedSeconds:
            puzzleElapsedSeconds ?? this.puzzleElapsedSeconds,
        wonOverride: wonOverride ?? this.wonOverride,
      );
}
