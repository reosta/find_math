import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/active_game_mode_provider.dart';
import 'package:find_math/core/providers/daily_challenge_provider.dart';
import 'package:find_math/core/providers/last_failed_puzzle_provider.dart';
import 'package:find_math/features/collection/model/collection_entry.dart';
import 'package:find_math/features/collection/viewmodel/collection_view_model.dart';
import 'package:find_math/features/game/domain/expression_evaluator.dart';
import 'package:find_math/features/game/domain/puzzle_generator.dart';
import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/game/model/expression_token.dart';
import 'package:find_math/features/game/model/game_mode.dart';
import 'package:find_math/features/game/model/game_state_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/services/analytics_service.dart';
import 'package:find_math/services/haptic_service.dart';

/// Oyun mantığı (per-puzzle timer + auto-submit).
///
/// **Per-puzzle timer** (classic):
/// - Her puzzle, zorluğa göre kendi süresiyle başlar (kolay 75s, orta 120s,
///   zor 160s, usta 220s).
/// - Doğru cevap → yeni puzzle, taze (full) süre.
/// - Skip → yeni puzzle, %75 süre.
/// - Yanlış cevap → -1 can + zorluk bazlı süre cezası (3/6/12/18s).
/// - Süre 0 → **drain modu**: her [_drainTickSeconds]=5 saniyede 1 can düşer
///   (canlar bitince game over). UI bunu kalp atışı animasyonuyla gösterir.
///
/// **Auto-submit**: 4 sayı kullanıldı + ifade syntax-valid → otomatik değerlendir.
/// Submit butonu yok.
///
/// **Modlar**:
/// - `classic`: yukarıdaki tüm akış.
/// - `daily`: tek deterministik puzzle, timer yok, 3 can.
/// - `review`: son kaybedilen puzzle, timer yok, can düşmez. Doğru → bitir.
class GameViewModel extends Notifier<GameStateModel> {
  Timer? _timer;
  late GameMode _mode;
  late Difficulty _baseDifficulty;
  /// Drain modunda kaç saniye sayıldı; her [_drainTickSeconds]'da bir can.
  int _drainElapsed = 0;

  // Analytics — per-puzzle counters (game_ended ile özet için ayrı tutulur)
  int _puzzleAttempts = 0;
  bool _puzzleHintUsed = false;

  /// Streak escalation: her [_streakPerLevel] doğru cevap = +1 zorluk seviyesi
  /// (cap [Difficulty.usta]). Yanlış olunca streak sıfır → bir sonraki puzzle
  /// base'a döner.
  static const int _streakPerLevel = 3;

  /// `base` + streak bonusu = efektif zorluk.
  static Difficulty effectiveDifficulty(Difficulty base, int streak) {
    final bonus = streak ~/ _streakPerLevel;
    final values = Difficulty.values;
    final idx =
        (values.indexOf(base) + bonus).clamp(0, values.length - 1);
    return values[idx];
  }

  static const _initialLives = 3;
  static const _dailyTimeSeconds = 999999; // daily/review'de timer yok
  static const _hintRevealStep = 3;
  static const _basePoints = 100;
  static const _streakBonusPerStep = 10;
  static const _allFourBonus = 50;
  /// İpucu kullanmak için minimum skor gereksinimi (= ipucu cezası).
  /// Public — UI butonu disable kontrolü için okur.
  static const hintScorePenalty = 50;
  /// Klasik modda oyun başına maksimum skip hakkı.
  static const maxSkips = 3;
  /// Süre 0'ken her bu kadar saniyede 1 can düşer.
  static const _drainTickSeconds = 5;
  /// Hint chip yeni puzzle başladıktan kaç saniye sonra ekrana girer.
  /// Bu süre dolmadan kullanıcı kendi başına çözmeye odaklanır.
  static const hintRevealAfterSeconds = 10;

  /// Streak milestone eşikleri — bu sayılara ulaşıldığında UI özel kutlama
  /// tırnağı gösterir + multiplier devreye girer. Sıralı tutulmalı.
  static const streakMilestones = <int>[3, 5, 10, 15, 20];

  /// Streak'e göre skor çarpanı:
  ///  - 0-4: 1.0x
  ///  - 5-9: 1.5x
  ///  - 10+: 2.0x
  static double scoreMultiplierFor(int streak) {
    if (streak >= 10) return 2.0;
    if (streak >= 5) return 1.5;
    return 1.0;
  }

  /// `streak` değerinin geçtiği en büyük milestone (yoksa 0).
  static int milestoneFor(int streak) {
    int reached = 0;
    for (final m in streakMilestones) {
      if (streak >= m) reached = m;
    }
    return reached;
  }

  bool get isDaily => _mode == GameMode.daily;
  bool get isReview => _mode == GameMode.review;
  bool get isComboRun => _mode == GameMode.comboRun;
  bool get isPractice => _mode == GameMode.practice;
  /// Süre/can mekaniğinin işlediği mod: classic + comboRun.
  /// (Daily/review/practice için timer çalışmaz.)
  bool get _hasTimer => _mode == GameMode.classic || _mode == GameMode.comboRun;
  /// Skip kullanılabilir mi? Sadece classic ve practice (practice'te sınırsız).
  bool get _canSkip => _mode == GameMode.classic || _mode == GameMode.practice;

  @override
  GameStateModel build() {
    ref.onDispose(() => _timer?.cancel());
    _mode = ref.read(activeGameModeProvider);

    // Review modu: son kaybedilen puzzle ile başla. Yoksa fallback classic.
    if (isReview) {
      final failed = ref.read(lastFailedPuzzleProvider);
      if (failed != null) {
        return GameStateModel(
          difficulty: failed.difficulty,
          current: failed.puzzle,
          tokens: const [],
          score: 0,
          streak: 0,
          bestStreak: 0,
          lives: _initialLives, // önemli değil, can düşmez
          correctCount: 0,
          wrongCount: 0,
          hintsUsed: 0,
          skipsUsed: 0,
          hintRevealLength: 0,
          timeRemaining: _dailyTimeSeconds, // timer yok
          liveResultEnabled: true, // review'da live result hep açık
        );
      }
      // Fallback: kayıtlı puzzle yoksa classic gibi davran
      _mode = GameMode.classic;
    }

    // Daily fixed at zor; practice fixed at kolay (UI badge için, ama puzzle
    // generator trainer profili kullanır — settings'tekinden bağımsız);
    // diğer modlar settings'ten okur.
    _baseDifficulty = isDaily
        ? Difficulty.zor
        : isPractice
            ? Difficulty.kolay
            : ref.read(settingsViewModelProvider).baseDifficulty;

    // Daily mode için seed'li deterministik puzzle
    Random? rng;
    if (_mode == GameMode.daily) {
      final seed = ref.read(dailyChallengeProvider).seed;
      rng = Random(seed);
      Future.microtask(() =>
          ref.read(dailyChallengeProvider.notifier).markAttempted());
    }
    final puzzle =
        PuzzleGenerator.generate(_baseDifficulty, rng: rng, trainer: isPractice);

    // Mod-bazlı başlangıç:
    //   - comboRun: 1 can (1 yanlış = oyun biter)
    //   - practice: efektif sınırsız can (game over olmasın)
    //   - diğer:   3 can
    final modeLives = isComboRun
        ? 1
        : isPractice
            ? 999999
            : _initialLives;
    final modeTime = !_hasTimer
        ? _dailyTimeSeconds // daily/practice: timer yok
        : _baseDifficulty.puzzleTimeSeconds;

    final initial = GameStateModel(
      difficulty: _baseDifficulty,
      current: puzzle,
      tokens: const [],
      score: 0,
      streak: 0,
      bestStreak: 0,
      lives: modeLives,
      correctCount: 0,
      wrongCount: 0,
      hintsUsed: 0,
      skipsUsed: 0,
      hintRevealLength: 0,
      timeRemaining: modeTime,
      // Practice'te canlı sonuç hep açık (stressiz)
      liveResultEnabled: isPractice,
    );

    // Analytics: oyun başladı + user properties
    Analytics.syncUserProps(ref);
    Analytics.gameStarted(
      ref,
      mode: _mode.name,
      baseDifficulty: _baseDifficulty.name,
    );
    if (_mode == GameMode.daily) {
      Analytics.dailyChallenge(ref, action: 'started');
    }

    if (_hasTimer) _startTimer();
    return initial;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer _) {
    if (state.isOver) {
      _timer?.cancel();
      return;
    }
    if (state.timeRemaining > 0) {
      state = state.copyWith(
        timeRemaining: state.timeRemaining - 1,
        puzzleElapsedSeconds: state.puzzleElapsedSeconds + 1,
      );
      return;
    }
    // Süre 0 — hint elapsed yine de artmaya devam etsin (hint chip görünmüş kalsın)
    state = state.copyWith(
      puzzleElapsedSeconds: state.puzzleElapsedSeconds + 1,
    );
    // Drain modu: süre 0, her _drainTickSeconds'da 1 can.
    // Not: drain "yanlış cevap" değil, zaman cezası — wrongCount'a dokunma.
    _drainElapsed++;
    if (_drainElapsed >= _drainTickSeconds) {
      _drainElapsed = 0;
      ref.read(settingsViewModelProvider).heavy();
      state = state.copyWith(lives: state.lives - 1);
      if (state.isOver) _timer?.cancel();
    }
  }

  /// Pause kaynaklarını sayan counter — `pauseTimer` her çağrıda artar,
  /// `resumeTimer` her çağrıda azalır. Sıfıra inmeden timer yeniden
  /// başlatılmaz. Çoklu kaynak (tutorial popup + lifecycle pause + reklam)
  /// aynı anda aktif olabilir; biri resume yapınca diğerleri hâlâ pause
  /// istiyorsa timer bekler.
  ///
  /// Çağrı simetrisi şart: her `pauseTimer()` için bir `resumeTimer()`.
  int _pauseCount = 0;

  /// Timer'ı geçici durdur. Birden fazla kaynak çağırabilir (tutorial popup,
  /// reklam show, app background) — counter ile yönetilir.
  void pauseTimer() {
    _pauseCount++;
    _timer?.cancel();
  }

  /// Timer'ı yeniden başlat. Sadece timer'lı modlarda (classic + comboRun).
  /// Counter sıfıra inmeden gerçek başlatma yapılmaz.
  void resumeTimer() {
    if (_pauseCount > 0) _pauseCount--;
    if (!_hasTimer) return;
    if (state.isOver) return;
    if (_pauseCount > 0) return; // Hâlâ başka kaynak pause istiyor
    _startTimer();
  }

  // ─── Token mutasyonları ─────────────────────────────

  void appendNumber(int sourceIndex) {
    if (state.isOver) return;
    if (state.usedNumberIndices.contains(sourceIndex)) return;
    if (sourceIndex < 0 || sourceIndex >= state.current.numbers.length) return;
    final value = state.current.numbers[sourceIndex];
    _setTokens([...state.tokens, NumberToken(value, sourceIndex)]);
  }

  void appendOperator(String op) {
    if (state.isOver) return;
    _setTokens([...state.tokens, OperatorToken(op)]);
  }

  void appendLeftParen() {
    if (state.isOver) return;
    _setTokens([...state.tokens, const LeftParenToken()]);
  }

  void appendRightParen() {
    if (state.isOver) return;
    _setTokens([...state.tokens, const RightParenToken()]);
  }

  void backspace() {
    if (state.isOver) return;
    if (state.tokens.isEmpty) return;
    _setTokens(state.tokens.sublist(0, state.tokens.length - 1));
  }

  void clearExpression() {
    if (state.isOver) return;
    _setTokens(const []);
  }

  /// Token listesini günceller ve auto-submit kontrolünü tetikler.
  void _setTokens(List<ExpressionToken> newTokens) {
    state = state.copyWith(tokens: newTokens);
    _evaluateAfterChange();
  }

  /// Anlık ifade sonucu (live result için). null = ifade boş ya da geçersiz
  /// ya da tüm sayılar henüz kullanılmadı.
  double? get currentExpressionValue {
    if (state.tokens.isEmpty) return null;
    return ExpressionEvaluator.evaluate(state.tokens);
  }

  /// Auto-submit: tüm 4 sayı kullanıldı + ifade syntax-valid ise değerlendir.
  void _evaluateAfterChange() {
    if (state.isOver) return;
    final tokens = state.tokens;
    final puzzle = state.current;
    if (!ExpressionEvaluator.allNumbersUsed(tokens, puzzle.numbers.length)) return;
    final result = ExpressionEvaluator.evaluate(tokens);
    if (result == null) return; // syntax invalid (e.g., trailing operator)

    if (ExpressionEvaluator.equalsTarget(result, puzzle.target)) {
      _onCorrect();
    } else {
      _onWrong();
    }
  }

  // ─── Sonuç callbacks ────────────────────────────────

  void _onCorrect() {
    ref.read(settingsViewModelProvider).medium();

    // Çözülen puzzle'ı koleksiyona ekle (key bazında dedup).
    final solved = state.current;
    final entry = CollectionEntry(
      numbers: solved.numbers,
      target: solved.target,
      exampleSolution: solved.exampleSolution,
      solutionCount: solved.solutionCount,
      solvedAt: DateTime.now(),
    );
    ref.read(collectionViewModelProvider.notifier).add(entry);

    // Review: tek puzzle, doğru → bitir (timeRemaining=0 trick yerine
    // timer yok, view layer correctCount delta ile başarı popup gösterir).
    if (isReview) {
      state = state.copyWith(
        correctCount: state.correctCount + 1,
        // Review tamamlandı; UI yönlendirsin
      );
      // Review tamamlanınca artık aynı soru tekrar açılmasın
      ref.read(lastFailedPuzzleProvider.notifier).clear();
      return;
    }

    // Analytics: puzzle çözüldü
    Analytics.puzzleSolved(
      ref,
      difficulty: state.difficulty.name,
      solutionCount: solved.solutionCount,
      hintUsed: _puzzleHintUsed,
      attemptCount: _puzzleAttempts,
      elapsedSec: state.puzzleElapsedSeconds,
    );
    // Per-puzzle counter'ları sıfırla
    _puzzleAttempts = 0;
    _puzzleHintUsed = false;

    // Practice: skor/streak takibi yok — sadece yeni trainer puzzle gelir.
    // Koleksiyona zaten yukarıda eklendi (motivasyon).
    if (isPractice) {
      state = state.copyWith(
        correctCount: state.correctCount + 1,
        current: PuzzleGenerator.generate(_baseDifficulty, trainer: true),
        tokens: const [],
        hintRevealLength: 0,
        liveResultEnabled: true, // practice'te hep açık
      );
      return;
    }

    final newStreak = state.streak + 1;
    // Skor multiplier: streak ≥5 → 1.5x, ≥10 → 2x
    final multiplier = scoreMultiplierFor(newStreak);
    final scoreDelta =
        ((_basePoints + state.streak * _streakBonusPerStep + _allFourBonus) *
                multiplier)
            .round();
    // Yeni milestone'a ulaşıldı mı (tırnak için)
    final newMilestone = milestoneFor(newStreak);

    if (isDaily) {
      // Daily: çözüldü, mark + bitir.
      ref.read(dailyChallengeProvider.notifier).markSolved();
      Analytics.dailyChallenge(ref, action: 'solved');
      state = state.copyWith(
        score: state.score + scoreDelta,
        streak: newStreak,
        bestStreak: newStreak > state.bestStreak ? newStreak : state.bestStreak,
        correctCount: state.correctCount + 1,
        lastStreakMilestone: newMilestone,
        // Daily'de oyun bitsin: lives=0 trick (tek puzzle).
        lives: 0,
        // Daily çözüldü = kazandı; klasik mod skor-eşik mantığı (winThreshold)
        // tek puzzle daily için anlamsız (~150 puan vs. 2000 eşik). Override
        // ile ResultScreen + analytics + lastFailedPuzzle doğru davranır.
        wonOverride: true,
      );
      return;
    }

    // Classic: yeni puzzle gelir; zorluk streak'e göre yükselebilir.
    final newDifficulty = effectiveDifficulty(_baseDifficulty, newStreak);
    _drainElapsed = 0;
    state = state.copyWith(
      score: state.score + scoreDelta,
      streak: newStreak,
      bestStreak: newStreak > state.bestStreak ? newStreak : state.bestStreak,
      correctCount: state.correctCount + 1,
      lastStreakMilestone: newMilestone,
      // Yeni puzzle = taze (full) süre
      timeRemaining: newDifficulty.puzzleTimeSeconds,
      puzzleElapsedSeconds: 0,
      current: PuzzleGenerator.generate(newDifficulty),
      difficulty: newDifficulty,
      tokens: const [],
      hintRevealLength: 0,
      liveResultEnabled: false,
    );
  }

  void _onWrong() {
    // Yanlış cevap: ekran shake animasyonu kaldırıldı (görsel zayıftı).
    // Yerine `heavy` (impact) + `vibrate` (fiziksel cihaz titreşimi) bir
    // arada — kullanıcı yanlış cevabı fiziksel olarak hisseder.
    final settings = ref.read(settingsViewModelProvider);
    settings.heavy();
    settings.vibrate();
    _puzzleAttempts++;

    // Review/Practice: yanlış cevap can düşürmez, sadece ifade temizlenir.
    if (isReview || isPractice) {
      state = state.copyWith(
        wrongCount: state.wrongCount + 1,
        tokens: const [],
      );
      return;
    }

    // Classic + comboRun + daily: -1 can. Timer'lı modlarda süre cezası da var.
    final timePenalty = _hasTimer ? state.difficulty.wrongPenaltySeconds : 0;
    state = state.copyWith(
      lives: state.lives - 1,
      streak: 0,
      wrongCount: state.wrongCount + 1,
      timeRemaining: (state.timeRemaining - timePenalty).clamp(0, 999999),
      tokens: const [],
      // Streak sıfırlandı → milestone da sıfırlansın
      lastStreakMilestone: 0,
    );
  }

  // ─── Aksiyonlar ────────────────────────────────────

  void skip() {
    if (state.isOver) return;
    if (!_canSkip) return; // daily/review/comboRun'da skip yok
    // Practice: sınırsız skip — maxSkips kontrolü atlansın
    if (!isPractice && state.skipsUsed >= maxSkips) return;

    // Analytics: puzzle atlandı (failed) + skip used
    Analytics.puzzleFailed(
      ref,
      difficulty: state.difficulty.name,
      solutionCount: state.current.solutionCount,
      attemptCount: _puzzleAttempts,
      elapsedSec: state.puzzleElapsedSeconds,
      reason: 'skip',
    );
    Analytics.skipUsed(
      ref,
      source: 'normal',
      skipsRemaining: maxSkips - state.skipsUsed - 1,
      difficulty: state.difficulty.name,
    );
    _puzzleAttempts = 0;
    _puzzleHintUsed = false;

    // Skip → streak sıfır → base zorluğa geri dön. Yeni puzzle %75 süre.
    final newTime =
        (_baseDifficulty.puzzleTimeSeconds * _baseDifficulty.skipTimePercent)
            .round();
    _drainElapsed = 0;
    state = state.copyWith(
      timeRemaining: newTime,
      puzzleElapsedSeconds: 0,
      streak: 0,
      // Practice'te sınırsız skip → skipsUsed artmaz (UI '(3)' kalır)
      skipsUsed: isPractice ? state.skipsUsed : state.skipsUsed + 1,
      current: PuzzleGenerator.generate(_baseDifficulty, trainer: isPractice),
      difficulty: _baseDifficulty,
      tokens: const [],
      hintRevealLength: 0,
      // Practice'te canlı sonuç hep açık kalsın
      liveResultEnabled: isPractice,
      lastStreakMilestone: 0,
    );
  }

  /// Rewarded ad sonrası ekstra skip hakkı: maxSkips sınırını ihlal etmeden
  /// skip et. View bu metodu yalnızca reklam tamamlandıktan sonra çağırır.
  void extraSkipAfterAd() {
    if (state.isOver) return;
    // Reklamdan ekstra skip sadece klasik modda anlamlı
    if (_mode != GameMode.classic) return;

    // Analytics
    Analytics.puzzleFailed(
      ref,
      difficulty: state.difficulty.name,
      solutionCount: state.current.solutionCount,
      attemptCount: _puzzleAttempts,
      elapsedSec: state.puzzleElapsedSeconds,
      reason: 'skip',
    );
    Analytics.skipUsed(
      ref,
      source: 'ad',
      skipsRemaining: maxSkips - state.skipsUsed,
      difficulty: state.difficulty.name,
    );
    _puzzleAttempts = 0;
    _puzzleHintUsed = false;

    final newTime =
        (_baseDifficulty.puzzleTimeSeconds * _baseDifficulty.skipTimePercent)
            .round();
    _drainElapsed = 0;
    state = state.copyWith(
      timeRemaining: newTime,
      puzzleElapsedSeconds: 0,
      streak: 0,
      // skipsUsed artmaz — bu reklam karşılığı bonus
      current: PuzzleGenerator.generate(_baseDifficulty),
      difficulty: _baseDifficulty,
      tokens: const [],
      hintRevealLength: 0,
      liveResultEnabled: false,
      lastStreakMilestone: 0,
    );
  }

  /// Rewarded ad sonrası ücretsiz hint: puan kaybı yok, exampleSolution'ın
  /// bir kısmı açılır + canlı sonuç açılır.
  void useHintAfterAd() {
    if (state.isOver) return;
    if (state.current.exampleSolution.isEmpty) return;
    Analytics.hintUsed(
      ref,
      source: 'ad',
      scoreAtUse: state.score,
      difficulty: state.difficulty.name,
    );
    _puzzleHintUsed = true;
    final newReveal = (state.hintRevealLength + _hintRevealStep)
        .clamp(0, state.current.exampleSolution.length);
    state = state.copyWith(
      hintsUsed: state.hintsUsed + 1,
      hintRevealLength: newReveal,
      liveResultEnabled: true,
    );
  }

  void useHint() {
    if (state.isOver) return;
    if (state.current.exampleSolution.isEmpty) return;
    if (isReview || isPractice) {
      // Review/Practice modda puan kaybı yok, hint ücretsiz
      final newReveal = (state.hintRevealLength + _hintRevealStep)
          .clamp(0, state.current.exampleSolution.length);
      state = state.copyWith(
        hintsUsed: state.hintsUsed + 1,
        hintRevealLength: newReveal,
        liveResultEnabled: true,
      );
      return;
    }
    if (state.score < hintScorePenalty) return; // Yetersiz skor → hint yok.
    Analytics.hintUsed(
      ref,
      source: 'points',
      scoreAtUse: state.score,
      difficulty: state.difficulty.name,
    );
    _puzzleHintUsed = true;
    final newReveal = (state.hintRevealLength + _hintRevealStep)
        .clamp(0, state.current.exampleSolution.length);
    state = state.copyWith(
      score: (state.score - hintScorePenalty).clamp(0, 999999),
      hintsUsed: state.hintsUsed + 1,
      hintRevealLength: newReveal,
      liveResultEnabled: true,
    );
  }

  void reset() {
    _timer?.cancel();
    _drainElapsed = 0;
    final puzzle =
        PuzzleGenerator.generate(_baseDifficulty, trainer: isPractice);
    state = GameStateModel(
      difficulty: _baseDifficulty,
      current: puzzle,
      tokens: const [],
      score: 0,
      streak: 0,
      bestStreak: 0,
      lives: _initialLives,
      correctCount: 0,
      wrongCount: 0,
      hintsUsed: 0,
      skipsUsed: 0,
      hintRevealLength: 0,
      timeRemaining: isDaily
          ? _dailyTimeSeconds
          : _baseDifficulty.puzzleTimeSeconds,
    );
    if (_hasTimer) _startTimer();
  }
}

final gameViewModelProvider =
    NotifierProvider.autoDispose<GameViewModel, GameStateModel>(GameViewModel.new);
