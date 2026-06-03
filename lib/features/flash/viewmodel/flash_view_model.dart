import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/features/flash/domain/flash_generator.dart';
import 'package:find_math/features/flash/model/flash_state.dart';
import 'package:find_math/features/flash/model/flash_step.dart';

/// Flash Aritmetik akış yöneticisi. State machine: intro → flashing →
/// answering → feedback → (nextRound veya gameOver).
class FlashViewModel extends Notifier<FlashState> {
  Timer? _stepTimer;
  Timer? _introTimer;
  /// "= ?" görüntülendikten sonra cevap için sayaç. Süre 0 → otomatik
  /// yanlış cevap (lives -1). Hız oyununda adalet için: kullanıcı
  /// sonsuza kadar düşünememeli, ama zor stage'lerde daha çok süre verilir.
  Timer? _answerTimer;
  /// Pause durumu — lifecycle ile birlikte. Multiple kaynak için counter.
  int _pauseCount = 0;
  /// Pause anında answer timer'da ne kadar kalmıştı (resume için). Null =
  /// pause sırasında answer timer aktif değildi.
  int? _answerRemainingMsWhenPaused;

  /// İlk tur — `intro` fazıyla başla.
  static const _initialLives = 3;
  /// Başlangıç ipucu hakkı. Bittiğinde reklam ile bir tane daha.
  /// Public — UI'da chip sayısını göstermek için okur.
  static const initialHints = 3;
  static const _basePoints = 100;
  static const _streakBonusPerStep = 15;
  static const _introCountdownMs = 800;

  @override
  FlashState build() {
    ref.onDispose(() {
      _stepTimer?.cancel();
      _introTimer?.cancel();
      _answerTimer?.cancel();
    });
    final round = FlashGenerator.generate(1);
    return FlashState(
      round: 1,
      score: 0,
      lives: _initialLives,
      sequence: round.sequence,
      currentStepIndex: -1, // intro fazında henüz başlamadı
      correctAnswer: round.answer,
      choices: round.choices,
      streak: 0,
      bestStreak: 0,
      correctCount: 0,
      wrongCount: 0,
      hintsRemaining: initialHints,
      hintsUsed: 0,
      answerTimeMs: round.answerTimeMs,
      // İlk tur stage 1'in başlangıcı → stageBanner ile aç (celebration).
      // startIntro() sonra banner → intro → countdown akışını yönetir.
      phase: FlashPhase.stageBanner,
    );
  }

  /// İpucu kullan — sequence'i baştan tekrar oynat. UI `answering` fazından
  /// `flashing`'e döner ve kullanıcı sayıları tekrar görür. Hak azalır.
  /// Görsel olarak doğru cevabı vermez; sadece hatırlatma.
  void useHint() {
    if (state.phase != FlashPhase.answering) return;
    if (state.hintsRemaining <= 0) return;
    _replaySequence(consumeHint: true);
  }

  /// Reklam tamamlandıktan sonra çağrılır — hak sayısını TÜKETMEDEN replay.
  /// View `AdsController.showRewarded(onReward: vm.useHintAfterAd)` ile çağırır.
  void useHintAfterAd() {
    if (state.phase != FlashPhase.answering) return;
    _replaySequence(consumeHint: false);
  }

  /// Replay implementasyonu — currentStep'i sıfırla, faz flashing'e döndür.
  /// Mevcut adım + cevap timer'larını iptal et. Replay sonrası answering'e
  /// tekrar geçilince yeni answer timer başlar (`_scheduleNextStep` →
  /// `_startAnswerTimer`).
  void _replaySequence({required bool consumeHint}) {
    _stepTimer?.cancel();
    _answerTimer?.cancel();
    state = state.copyWith(
      phase: FlashPhase.flashing,
      currentStepIndex: 0,
      hintsRemaining:
          consumeHint ? state.hintsRemaining - 1 : state.hintsRemaining,
      hintsUsed: state.hintsUsed + 1,
    );
    _scheduleNextStep();
  }

  /// Cevap sayacı — `answering` fazına geçildiğinde başlatılır. Süre dolarsa
  /// `_resolveAnswer(correct: false, ...)` ile yanlış cevap işlenir. Kullanıcı
  /// süre dolmadan cevap verirse `submitAnswer` timer'ı cancel eder.
  void _startAnswerTimer(int durationMs) {
    _answerTimer?.cancel();
    _answerTimer = Timer(Duration(milliseconds: durationMs), () {
      if (state.isOver) return;
      if (state.phase != FlashPhase.answering) return;
      _resolveAnswer(correct: false);
    });
  }

  /// İlk açılışta veya yeni tur'da uygun timer'ı başlat. View
  /// `initState`'te bir kez çağırır.
  ///   - `stageBanner` ise: 2.2sn banner → `intro` fazı → countdown
  ///   - `intro` ise: doğrudan countdown
  void startIntro() {
    if (state.phase == FlashPhase.stageBanner) {
      _stepTimer?.cancel();
      _stepTimer = Timer(const Duration(milliseconds: _stageBannerMs), () {
        if (state.isOver) return;
        state = state.copyWith(phase: FlashPhase.intro);
        _startIntroCountdown();
      });
      return;
    }
    if (state.phase == FlashPhase.intro) {
      _startIntroCountdown();
    }
  }

  void _startIntroCountdown() {
    _introTimer?.cancel();
    _introTimer = Timer(
      const Duration(milliseconds: _introCountdownMs * 3),
      _startFlashing,
    );
  }

  void _startFlashing() {
    if (state.isOver) return;
    state = state.copyWith(
      phase: FlashPhase.flashing,
      currentStepIndex: 0,
    );
    _scheduleNextStep();
  }

  /// Recap fazının süresi (ms) — stage'e göre değişir. Kolay stage'de
  /// (1-3) kullanıcı acemi, biraz daha; ileri stage'lerde (4+) kullanıcı
  /// veteran, kısaltılır.
  static int _recapMsForRound(int round) {
    final stage = FlashGenerator.stageFromRound(round);
    if (stage <= 3) return 1200;
    if (stage <= 6) return 1000;
    return 800;
  }

  /// Stage celebration banner süresi (ms). Eski 2200ms uzundu — kullanıcı
  /// "hızlı başlayalım" diyor. 1400ms yeterli görünür.
  static const _stageBannerMs = 1400;

  /// Her adım için kendi süresinde sonraki step'i göster. **Tek tek flash**
  /// — biri görünür, kaybolur, sonraki gelir. Sequence bitince `recap`
  /// fazına geç (tüm sequence birden ekranda ~1.5sn), sonra `answering`.
  void _scheduleNextStep() {
    if (_pauseCount > 0) return;
    final idx = state.currentStepIndex;
    if (idx >= state.sequence.length) {
      // Tüm adımlar tek tek gösterildi → şimdi recap fazı: tüm sequence
      // bir kerede ekranda görünür, kullanıcı son kez bakar.
      _stepTimer?.cancel();
      state = state.copyWith(phase: FlashPhase.recap);
      _stepTimer = Timer(
          Duration(milliseconds: _recapMsForRound(state.round)), () {
        if (state.isOver) return;
        // Recap bitti → answering. Cevap sayacını burada başlat.
        _startAnswerTimer(state.answerTimeMs);
        state = state.copyWith(
          phase: FlashPhase.answering,
          answerStartedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
      });
      return;
    }
    final step = state.sequence[idx];
    final durationMs = step is OperatorFlash ? 500 : 800;
    _stepTimer?.cancel();
    _stepTimer = Timer(Duration(milliseconds: durationMs), () {
      if (state.isOver) return;
      state = state.copyWith(currentStepIndex: idx + 1);
      _scheduleNextStep();
    });
  }

  /// Kullanıcı bir şıkka tıkladı — `_resolveAnswer` çağırarak ortak akışı
  /// işletir. Timeout durumu `_startAnswerTimer` üzerinden aynı yola düşer
  /// (`correct: false`).
  void submitAnswer(int value) {
    if (state.phase != FlashPhase.answering) return;
    _resolveAnswer(correct: value == state.correctAnswer);
  }

  /// Doğru/yanlış cevap ortak işleyici. `submitAnswer` (kullanıcı tıklaması)
  /// ve `_startAnswerTimer` timeout callback'i bu metodu çağırır — sentinel
  /// magic value (`correctAnswer + 99999`) gerektirmez.
  void _resolveAnswer({required bool correct}) {
    if (state.phase != FlashPhase.answering) return;
    // Cevap geldi (manuel ya da timeout) — sayaç dursun.
    _answerTimer?.cancel();
    if (correct) {
      final newStreak = state.streak + 1;
      // Skor: base + streak bonus + tur bonusu + stage bonus + hız bonusu.
      final stage = FlashGenerator.stageFromRound(state.round);
      final stageBonus = (stage - 1) * 20;
      // Hız bonusu: cevap süresinin ilk %30'unda cevaplayan oyuncu +50 puan.
      // Stage-orantılı eşik (sabit 2sn değil) her seviyede gerçekçi hedef.
      final responseMs = state.answerStartedAtMs == null
          ? 99999
          : DateTime.now().millisecondsSinceEpoch - state.answerStartedAtMs!;
      final speedThresholdMs = (state.answerTimeMs * 0.30).round();
      final speedBonus = responseMs < speedThresholdMs ? 50 : 0;
      final delta = _basePoints +
          (state.streak * _streakBonusPerStep) +
          state.round * 5 +
          stageBonus +
          speedBonus;
      state = state.copyWith(
        lastSpeedBonus: speedBonus,
        score: state.score + delta,
        streak: newStreak,
        bestStreak: newStreak > state.bestStreak ? newStreak : state.bestStreak,
        correctCount: state.correctCount + 1,
        phase: FlashPhase.feedback,
        lastAnswerCorrect: true,
      );
    } else {
      final newLives = state.lives - 1;
      state = state.copyWith(
        lives: newLives,
        streak: 0,
        wrongCount: state.wrongCount + 1,
        phase: newLives <= 0 ? FlashPhase.gameOver : FlashPhase.feedback,
        lastAnswerCorrect: false,
      );
    }
    if (!state.isOver) {
      // 500ms feedback animasyonu, sonra sonraki tur. Hız oyunu için
      // 700ms uzun geliyor; daha snappy his.
      _stepTimer?.cancel();
      _stepTimer = Timer(const Duration(milliseconds: 500), _nextRound);
    }
  }

  void _nextRound() {
    if (state.isOver) return;
    final nextRound = state.round + 1;
    final round = FlashGenerator.generate(nextRound);
    final isNewStage = FlashGenerator.isStageStart(nextRound);
    if (isNewStage) {
      // Yeni stage → stageBanner ile aç (celebration). Kullanıcı zorluğun
      // değiştiğini hisseder; sonra intro countdown ve flashing.
      state = state.copyWith(
        round: nextRound,
        sequence: round.sequence,
        currentStepIndex: -1,
        correctAnswer: round.answer,
        choices: round.choices,
        answerTimeMs: round.answerTimeMs,
        // Hız bonusu floating text sadece bir kez görünsün — yeni turda sıfır
        lastSpeedBonus: 0,
        phase: FlashPhase.stageBanner,
        lastAnswerCorrect: null,
      );
      startIntro();
    } else {
      // Orta tur (stage değişmedi) — **"hazır ol" intro skip** edilir.
      // Şimşek modu hız oyunu, her tur tekrar 2.4sn beklemek doğasına aykırı.
      // Kullanıcı feedback gördükten sonra direkt flashing başlar.
      state = state.copyWith(
        round: nextRound,
        sequence: round.sequence,
        currentStepIndex: 0,
        correctAnswer: round.answer,
        choices: round.choices,
        answerTimeMs: round.answerTimeMs,
        lastSpeedBonus: 0,
        phase: FlashPhase.flashing,
        lastAnswerCorrect: null,
      );
      _scheduleNextStep();
    }
  }

  /// Lifecycle pause/resume — Classic GameViewModel ile aynı pattern.
  void pauseTimer() {
    _pauseCount++;
    _stepTimer?.cancel();
    _introTimer?.cancel();
    // Cevap timer'ı pause: kalan süreyi hatırla, resume'da o kadar başlat.
    if (state.phase == FlashPhase.answering &&
        state.answerStartedAtMs != null) {
      final elapsed = DateTime.now().millisecondsSinceEpoch -
          state.answerStartedAtMs!;
      _answerRemainingMsWhenPaused = (state.answerTimeMs - elapsed).clamp(
        0,
        state.answerTimeMs,
      );
      _answerTimer?.cancel();
    }
  }

  void resumeTimer() {
    if (_pauseCount > 0) _pauseCount--;
    if (_pauseCount > 0) return;
    if (state.isOver) return;
    switch (state.phase) {
      case FlashPhase.stageBanner:
        // Banner timer'ı tekrar başlat — kullanıcı banner sırasında app'i
        // background'a alıp döndüyse devam etsin.
        startIntro();
        break;
      case FlashPhase.intro:
        startIntro();
        break;
      case FlashPhase.flashing:
        _scheduleNextStep();
        break;
      case FlashPhase.recap:
        // Recap'in tamamını tekrar oynatmak yerine answering'e geç (kullanıcı
        // background'da kalmış, recap'i kaçırmış olabilir).
        _stepTimer = Timer(
            Duration(milliseconds: _recapMsForRound(state.round)), () {
          if (state.isOver) return;
          state = state.copyWith(phase: FlashPhase.answering);
        });
        break;
      case FlashPhase.feedback:
        // Feedback hızlandırma: 700 → 500ms (snappy hız oyunu hissi).
        _stepTimer = Timer(const Duration(milliseconds: 500), _nextRound);
        break;
      case FlashPhase.answering:
        // Pause'lu kalan süreyi geri yükle, answer timer yeniden başlat.
        // answerStartedAtMs'i resume anına güncelle ki countdown bar
        // doğru hesaplasın.
        final remaining = _answerRemainingMsWhenPaused ?? state.answerTimeMs;
        _answerRemainingMsWhenPaused = null;
        state = state.copyWith(
          answerStartedAtMs: DateTime.now().millisecondsSinceEpoch -
              (state.answerTimeMs - remaining),
        );
        _startAnswerTimer(remaining);
        break;
      case FlashPhase.gameOver:
        // Oyun bitti — timer yok.
        break;
    }
  }
}

final flashViewModelProvider =
    NotifierProvider.autoDispose<FlashViewModel, FlashState>(
        FlashViewModel.new);
