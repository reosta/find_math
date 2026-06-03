import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/providers/active_game_mode_provider.dart';
import 'package:find_math/core/providers/ads_provider.dart';
import 'package:find_math/core/providers/game_active_provider.dart';
import 'package:find_math/core/providers/has_played_provider.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/last_failed_puzzle_provider.dart';
import 'package:find_math/core/providers/last_game_result_provider.dart';
import 'package:find_math/core/providers/notification_settings_provider.dart';
import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/core/providers/tutorial_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/features/game/model/game_mode.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/doodle.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/features/game/view/widgets/game_expression_view.dart';
import 'package:find_math/features/game/view/widgets/game_keypad.dart';
import 'package:find_math/features/game/view/widgets/game_target_display.dart';
import 'package:find_math/features/game/view/widgets/game_timer_panel.dart';
import 'package:find_math/features/game/view/widgets/game_top_bar.dart';
import 'package:find_math/features/game/viewmodel/game_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/analytics_service.dart';
import 'package:find_math/services/haptic_service.dart';
import 'package:find_math/services/notification_service.dart';

/// Endless oyun ekranı + auto-submit + animasyonlar (shake/burst) + confirm
/// dialog. Sonuç ekranı SADECE game over'da.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  bool _navigatedToResult = false;
  bool _reviewSolvedShown = false;
  int _lastWrongCount = 0;
  int _lastCorrectCount = 0;
  int _lastLives = -1;
  int _lastMilestone = 0;
  /// Şu an gösterilen milestone (0 → tırnak görünmüyor).
  int _activeMilestone = 0;
  /// Analytics: oyun süresini ölçmek için başlangıç zamanı.
  DateTime? _gameStartTime;
  /// Background'dan döndüğümüzde AppOpenAd göstermek + timer resume etmek için.
  bool _wasBackgrounded = false;
  /// `gameActiveProvider.notifier` referansı initState'te cache. `dispose()`
  /// içinde `ref.read` Riverpod 3.x'te güvensiz; field üzerinden flag'i
  /// kapatıyoruz.
  GameActiveNotifier? _gameActive;

  late final AnimationController _shakeCtrl;
  late final AnimationController _burstCtrl;
  late final AnimationController _heartbeatCtrl;
  /// Milestone tırnağı için scale + fade controller (1.4 saniye).
  late final AnimationController _milestoneCtrl;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // Kalp atışı: can düşünce ~2 hızlı pulse, eaze çıkışı
    _heartbeatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _milestoneCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _gameStartTime = DateTime.now();
    // Lifecycle observer — app background/foreground geçişinde timer'ı
    // pause/resume yapıp AppOpenAd ile senkronize etmek için. Aksi halde
    // background'dan dönüşte ad gösterilirken timer akar (adaletsizlik).
    WidgetsBinding.instance.addObserver(this);
    // /game rotasında olduğumuzu işaretle — main.dart'taki _AppOpenLifecycle
    // bu flag'i görüp AppOpenAd çağrısını GameScreen'e devreder. Notifier
    // referansını dispose'da kullanmak üzere field'a sakla.
    _gameActive = ref.read(gameActiveProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _gameActive?.set(true);
    });
    // İlk girişte tutorial popup'ını açar (timer pause edilir)
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowTutorial());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final vm = ref.read(gameViewModelProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      // Background / homescreen / notification panel. Timer'ı pause et —
      // OS Dart isolate'ı pause etse bile bizim semantic state'imiz net olsun.
      // Aynı kullanıcı dönüş anına kadar pause counter +1.
      if (!_wasBackgrounded) {
        _wasBackgrounded = true;
        vm.pauseTimer();
      }
    } else if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      // Resume olduk. Önce AppOpenAd'i göster (loaded ise), ardından timer'ı
      // devam ettir. Ad yoksa Future hemen complete → resume hemen olur.
      // Premium user: AdsController.showAppOpen() içeride bypass → false döner,
      // Future hemen complete → resume hemen.
      // ignore: discarded_futures
      ref.read(adsControllerProvider).showAppOpen().whenComplete(() {
        if (mounted) vm.resumeTimer();
      });
    }
  }

  Future<void> _maybeShowTutorial() async {
    if (!mounted) return;
    final shown = ref.read(tutorialShownProvider);
    if (shown) return;
    final vm = ref.read(gameViewModelProvider.notifier);
    vm.pauseTimer();
    await _showTutorialPopup();
    if (!mounted) return;
    await ref.read(tutorialShownProvider.notifier).markShown();
    vm.resumeTimer();
  }

  Future<void> _showTutorialPopup() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final steps = [
      l.tutorialStep1,
      l.tutorialStep2,
      l.tutorialStep3,
      l.tutorialStep4,
      l.tutorialStep5,
    ];
    await SketchPopup.show<void>(
      context,
      title: l.tutorialTitle,
      seed: 670,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(4)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              Padding(
                padding: EdgeInsets.symmetric(vertical: r.scale(6)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: r.scale(28),
                      child: Text(
                        '${i + 1}.',
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: r.scale(22),
                          color: t.palette.inkBlue,
                          height: 1.0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        steps[i],
                        style: TextStyle(
                          fontFamily: 'Kalam',
                          fontSize: r.scale(16),
                          color: t.palette.pencil,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: r.scale(12)),
            Center(
              child: SketchButton(
                label: l.tutorialGotIt,
                primary: true,
                width: r.value(phone: 200.0, tablet: 240.0),
                height: r.value(phone: 52.0, tablet: 60.0),
                fontSize: r.value(phone: 24.0, tablet: 28.0),
                seed: 671,
                tilt: -1,
                color: t.palette.inkGreen,
                onTap: () {
                  ref.read(settingsViewModelProvider).light();
                  Navigator.of(ctx).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // /game rotasından çıkıyoruz — _AppOpenLifecycle artık normal AppOpenAd
    // davranışına dönsün. Field referansı initState'te cache edildi; ref.read
    // burada güvensiz (widget unmount).
    _gameActive?.set(false);
    _shakeCtrl.dispose();
    _burstCtrl.dispose();
    _heartbeatCtrl.dispose();
    _milestoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _onExitRequest() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final shouldExit = await SketchPopup.show<bool>(
      context,
      title: l.exitGameTitle,
      seed: 660,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.exitGameMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(18),
                color: t.palette.pencil,
              ),
            ),
            SizedBox(height: r.scale(20)),
            Row(
              children: [
                Expanded(
                  child: SketchButton(
                    label: l.exitGameCancel,
                    width: double.infinity,
                    height: r.value(phone: 52.0, tablet: 60.0),
                    fontSize: r.value(phone: 22.0, tablet: 26.0),
                    seed: 661,
                    tilt: -1,
                    onTap: () {
                      ref.read(settingsViewModelProvider).light();
                      Navigator.of(ctx).pop(false);
                    },
                  ),
                ),
                SizedBox(width: r.scale(10)),
                Expanded(
                  child: SketchButton(
                    label: l.exitGameConfirm,
                    primary: true,
                    width: double.infinity,
                    height: r.value(phone: 52.0, tablet: 60.0),
                    fontSize: r.value(phone: 22.0, tablet: 26.0),
                    seed: 662,
                    tilt: 1,
                    color: t.palette.inkRed,
                    onTap: () {
                      ref.read(settingsViewModelProvider).medium();
                      Navigator.of(ctx).pop(true);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (shouldExit == true && mounted) {
      // Review/Practice: skor takibi yok; ekstra kayıt yapma, sadece menüye dön.
      final activeMode = ref.read(activeGameModeProvider);
      if (activeMode == GameMode.review || activeMode == GameMode.practice) {
        context.go('/menu');
        return;
      }
      // Çıkmadan önce mevcut oyun durumunu kalıcı yerlere yaz:
      // - lastGameResultProvider: menüdeki "son oyunun" güncel kalsın
      // - hasPlayedProvider: koleksiyon/sıralama kilidini aç
      // - highScoreProvider: yeni rekorsa kaydet
      // - lastFailedPuzzleProvider: review için son puzzle'ı sakla (kaybetmişse)
      final s = ref.read(gameViewModelProvider);
      // Analytics: erken çıkış da bir game_ended olayı
      final gameMode = ref.read(activeGameModeProvider);
      final durationSec = _gameStartTime == null
          ? 0
          : DateTime.now().difference(_gameStartTime!).inSeconds;
      Analytics.gameEnded(
        ref,
        mode: gameMode.name,
        won: s.won,
        score: s.score,
        correctCount: s.correctCount,
        wrongCount: s.wrongCount,
        bestStreak: s.bestStreak,
        durationSec: durationSec,
        finalDifficulty: s.difficulty.name,
      );
      if (!s.won) {
        ref.read(lastFailedPuzzleProvider.notifier).set(s.current, s.difficulty);
      }
      ref.read(lastGameResultProvider.notifier).set(GameResult(
            won: s.won,
            score: s.score,
            correctCount: s.correctCount,
            wrongCount: s.wrongCount,
            bestStreak: s.bestStreak,
          ));
      await ref.read(hasPlayedProvider.notifier).markPlayed();
      await ref.read(highScoreProvider.notifier).recordIfBest(s.score);
      // bestStreak'i lokal persist et — offline → online retry'da cloud'a
      // yansıtılır ki cloud'daki streak ezilmesin.
      await ref.read(bestStreakProvider.notifier).recordIfBest(s.bestStreak);
      // Fire-and-forget — cloud network hang UI'ı bloklamasın.
      // ignore: discarded_futures
      ref.read(scoreSyncControllerProvider).recordIfPossible(
            score: s.score,
            bestStreak: s.bestStreak,
            correctCount: s.correctCount,
            wrongCount: s.wrongCount,
          );
      if (mounted) context.go('/menu');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);

    final gameMode = ref.read(activeGameModeProvider);
    final isReview = gameMode == GameMode.review;

    // ─── Sub: state changes ───
    ref.listen(gameViewModelProvider, (prev, next) {
      // Lives delta → kalp atışı animasyonu (yanlış cevap veya drain'de)
      if (_lastLives < 0) {
        _lastLives = next.lives;
      } else if (next.lives < _lastLives) {
        _lastLives = next.lives;
        _heartbeatCtrl.forward(from: 0);
      } else if (next.lives > _lastLives) {
        _lastLives = next.lives; // reset case
      }
      // Wrong shake — wrongCount delta
      if (next.wrongCount > _lastWrongCount) {
        _lastWrongCount = next.wrongCount;
        _shakeCtrl.forward(from: 0);
      }
      // Correct burst — correctCount delta
      if (next.correctCount > _lastCorrectCount) {
        _lastCorrectCount = next.correctCount;
        _burstCtrl.forward(from: 0);
        // Review modunda doğru cevap = oyun tamam → success popup
        if (isReview && !_reviewSolvedShown) {
          _reviewSolvedShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showReviewSolvedPopup();
          });
        }
      }
      // Milestone tırnağı: yeni bir milestone'a ulaşıldıysa ekrana büyük yazı
      if (next.lastStreakMilestone > _lastMilestone) {
        _lastMilestone = next.lastStreakMilestone;
        setState(() => _activeMilestone = next.lastStreakMilestone);
        _milestoneCtrl.forward(from: 0).whenComplete(() {
          if (mounted) setState(() => _activeMilestone = 0);
        });
      } else if (next.lastStreakMilestone == 0 && _lastMilestone != 0) {
        // Streak sıfırlandı (yanlış/skip) → milestone tracking reset
        _lastMilestone = 0;
      }
      // Game over → result screen (sadece bir kez, review hariç)
      if (!_navigatedToResult && next.isOver && !isReview) {
        _navigatedToResult = true;
        // Analytics: game_ended + son puzzle'ın failed event'i (lives_exhausted)
        final gameMode = ref.read(activeGameModeProvider);
        final durationSec = _gameStartTime == null
            ? 0
            : DateTime.now().difference(_gameStartTime!).inSeconds;
        if (!next.won) {
          // Aktif puzzle başarısız sayılır
          Analytics.puzzleFailed(
            ref,
            difficulty: next.difficulty.name,
            solutionCount: next.current.solutionCount,
            attemptCount: next.wrongCount,
            elapsedSec: next.puzzleElapsedSeconds,
            reason: 'lives_exhausted',
          );
        }
        Analytics.gameEnded(
          ref,
          mode: gameMode.name,
          won: next.won,
          score: next.score,
          correctCount: next.correctCount,
          wrongCount: next.wrongCount,
          bestStreak: next.bestStreak,
          durationSec: durationSec,
          finalDifficulty: next.difficulty.name,
        );
        // Kaybedildi (won=false) ise son puzzle'ı pin et — review için
        if (!next.won) {
          ref.read(lastFailedPuzzleProvider.notifier).set(
                next.current,
                next.difficulty,
              );
        }
        ref.read(lastGameResultProvider.notifier).set(GameResult(
              won: next.won,
              score: next.score,
              correctCount: next.correctCount,
              wrongCount: next.wrongCount,
              bestStreak: next.bestStreak,
            ));
        ref.read(hasPlayedProvider.notifier).markPlayed();
        ref.read(highScoreProvider.notifier).recordIfBest(next.score);
        // bestStreak persistent — offline → online retry'da cloud'a yansır.
        // ignore: discarded_futures
        ref.read(bestStreakProvider.notifier).recordIfBest(next.bestStreak);
        // Last played + streak break re-schedule (kullanıcı geri çekilsin diye)
        // ignore: discarded_futures
        ref.read(lastPlayedAtProvider.notifier).markNow();
        if (ref.read(notificationsEnabledProvider)) {
          final l = AppLocalizations.of(context);
          final username = ref.read(usernameProvider);
          final displayName = (username != null && username.isNotEmpty)
              ? username
              : l.notifFallbackName;
          // ignore: discarded_futures
          ref.read(notificationServiceProvider).rescheduleStreakBreak(
                lastPlayedAt: DateTime.now(),
                displayName: displayName,
                l: l,
              );
        }
        // Cloud sync (auth + username varsa, sessiz fail)
        ref.read(scoreSyncControllerProvider).recordIfPossible(
              score: next.score,
              bestStreak: next.bestStreak,
              correctCount: next.correctCount,
              wrongCount: next.wrongCount,
            );
        // Game over interstitial: ~her 3. oyunda 1 + 90s frequency cap.
        // Premium ise hiç gösterilmez. Reklam dönüşü beklenmeden navigate.
        // ignore: discarded_futures
        ref.read(adsControllerProvider).maybeShowGameOverInterstitial();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/result');
        });
      }
    });

    final t = AppTheme.of(context);

    final layout = PaperPage(
      withMargin: true,
      doodles: false,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            r.marginX + 14, r.scale(8), r.scale(16), r.scale(8)),
          child: r.isPhone && r.isPortrait
              ? _phonePortrait(context)
              : _wideLayout(context),
        ),
      ),
    );

    // Wrong cevap shake animasyonu KALDIRILDI — kullanıcı testlerinde "ekran
    // görüntüsü kötü duruyor" geri bildirimi. Yerine cihaz fiziksel titreşimi
    // (`HapticFeedback.vibrate`) `_onWrong` içinde tetikleniyor. Edge glow
    // (kırmızı kenar parlaması) hâlâ `_shakeCtrl` üzerinden çalışır.

    // Kalp atışı: can düşünce 2 hızlı pulse (sin × 2π × 2). Subtle scale (3%).
    final heartbeatLayout = AnimatedBuilder(
      animation: _heartbeatCtrl,
      builder: (ctx, child) {
        if (_heartbeatCtrl.value == 0) return child!;
        final v = _heartbeatCtrl.value;
        // İki "thump": ilk 0-0.5 büyük, 0.5-1 küçük (decay)
        final pulse = math.sin(v * math.pi * 4).abs();
        final decay = Curves.easeOutCubic.transform(1 - v);
        final scale = 1.0 + (pulse * 0.03 * decay);
        return Transform.scale(scale: scale, child: child!);
      },
      child: layout,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Geri tuşu = X butonuyla aynı confirm dialog
        _onExitRequest();
      },
      child: Stack(
      fit: StackFit.expand,
      children: [
        heartbeatLayout,
        // Wrong: kırmızı kenar parlaması (sol+sağ gradient)
        Positioned.fill(
          child: IgnorePointer(
            child: _EdgeGlow(controller: _shakeCtrl, color: t.palette.inkRed),
          ),
        ),
        // Correct: yeşil kenar parlaması (sol+sağ gradient)
        Positioned.fill(
          child: IgnorePointer(
            child: _EdgeGlow(controller: _burstCtrl, color: t.palette.inkGreen),
          ),
        ),
        // Drain: kalp atışı tetiklendiğinde kırmızı kenar parlaması (yumuşak)
        Positioned.fill(
          child: IgnorePointer(
            child: _EdgeGlow(controller: _heartbeatCtrl, color: t.palette.inkRed),
          ),
        ),
        // Doğru cevap: ekranın üst-orta kısmında yıldız parıltısı yağmuru
        Positioned.fill(
          child: IgnorePointer(
            child: _StarBurstOverlay(controller: _burstCtrl),
          ),
        ),
        // Streak milestone tırnağı (3, 5, 10, 15, 20)
        if (_activeMilestone > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: _MilestoneOverlay(
                controller: _milestoneCtrl,
                milestone: _activeMilestone,
              ),
            ),
          ),
      ],
      ),
    );
  }

  /// Review modu: doğru çözünce başarı popup'ı, kullanıcı menüye döner.
  Future<void> _showReviewSolvedPopup() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    await SketchPopup.show<void>(
      context,
      title: l.reviewModeSolved,
      seed: 680,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.reviewModeSolvedHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(18),
                color: t.palette.pencil,
                height: 1.35,
              ),
            ),
            SizedBox(height: r.scale(20)),
            SketchButton(
              label: l.reviewModeBackToMenu,
              primary: true,
              width: r.value(phone: 220.0, tablet: 280.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 24.0, tablet: 28.0),
              seed: 681,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () {
                ref.read(settingsViewModelProvider).light();
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
    if (mounted) context.go('/menu');
  }

  Widget _phonePortrait(BuildContext context) {
    final r = Responsive.of(context);
    final mode = ref.read(activeGameModeProvider);
    // Timer panel sadece timer'lı modlarda (classic + comboRun)
    final showTimer = mode == GameMode.classic || mode == GameMode.comboRun;
    return Column(
      children: [
        GameTopBar(onExitRequest: _onExitRequest),
        SizedBox(height: r.scale(10)),
        if (showTimer) ...[
          const GameTimerPanel(),
          SizedBox(height: r.scale(14)),
        ],
        Center(child: _BurstWrapper(controller: _burstCtrl, child: const GameTargetDisplay())),
        SizedBox(height: r.scale(12)),
        const GameExpressionView(),
        const Spacer(),
        const GameKeypad(),
        SizedBox(height: r.scale(4)),
      ],
    );
  }

  Widget _wideLayout(BuildContext context) {
    final r = Responsive.of(context);
    final mode = ref.read(activeGameModeProvider);
    // Timer panel sadece timer'lı modlarda (classic + comboRun)
    final showTimer = mode == GameMode.classic || mode == GameMode.comboRun;
    return Column(
      children: [
        GameTopBar(onExitRequest: _onExitRequest),
        SizedBox(height: r.scale(8)),
        if (showTimer) ...[
          const GameTimerPanel(),
          SizedBox(height: r.scale(8)),
        ],
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _BurstWrapper(controller: _burstCtrl, child: const GameTargetDisplay()),
                    SizedBox(height: r.scale(16)),
                    const GameExpressionView(),
                  ],
                ),
              ),
              SizedBox(width: r.scale(20)),
              Expanded(
                flex: 6,
                child: const SingleChildScrollView(child: GameKeypad()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ekran kenarlarında soldan ve sağdan içe doğru fade olan renk parlaması.
/// Wrong (kırmızı) ve Correct (yeşil) feedback için aynı widget kullanılır,
/// sadece controller ve renk farklı. İncelikli: dar şeritler, düşük opacity.
/// `Positioned.fill` içinde sarmalanmalı.
class _EdgeGlow extends StatelessWidget {
  final AnimationController controller;
  final Color color;

  const _EdgeGlow({required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) {
        if (controller.value == 0) return const SizedBox.shrink();
        // easeInOutSine + sin yarım dalga — yumuşak fade in/out, peak ortada
        final eased = Curves.easeInOutSine.transform(controller.value);
        final intensity = math.sin(eased * math.pi);
        // Daha hafif: max 0.30 opacity (önceki 0.65). Şerit 0→0.10 ve 0.90→1.0.
        final opacity = (intensity * 0.30).clamp(0.0, 1.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: const [0.0, 0.10, 0.90, 1.0],
              colors: [
                color.withOpacity(opacity),
                Colors.transparent,
                Colors.transparent,
                color.withOpacity(opacity),
              ],
            ),
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

/// Doğru cevap burst'u: target display'i yumuşak scale-pulse (1.0 → 1.20 → 1.0).
class _BurstWrapper extends StatelessWidget {
  final AnimationController controller;
  final Widget child;

  const _BurstWrapper({required this.controller, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (ctx, c) {
        if (controller.value == 0) return c!;
        // easeOutBack benzeri: hızlı yukarı, yavaş geri (overshoot illüzyonu)
        final curve = Curves.easeInOutCubic.transform(controller.value);
        final scale = 1.0 + (math.sin(curve * math.pi) * 0.20);
        return Transform.scale(scale: scale, child: c);
      },
      child: child,
    );
  }
}

/// Doğru cevapta ekranın üst kısmında 8 sketch yıldız patlar — radial yayılma
/// + scale + fade-out. `_burstCtrl` (~900ms) ile senkron.
class _StarBurstOverlay extends StatelessWidget {
  final AnimationController controller;
  const _StarBurstOverlay({required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) {
        if (controller.value == 0) return const SizedBox.shrink();
        final progress = controller.value;
        // Yıldız pozisyonları — sabit, deterministik (her doğru cevapta aynı)
        // Açı * radius ile origin (target ortası ~%30 yukarıdan) etrafında
        const starCount = 8;
        final size = MediaQuery.of(ctx).size;
        final originX = size.width / 2;
        final originY = size.height * 0.32;
        final maxRadius = size.shortestSide * 0.28;

        // Her yıldız ayrı zamanlama: stagger
        final stars = <Widget>[];
        for (var i = 0; i < starCount; i++) {
          // Yıldız bazlı zamanlama: sırayla 0.0..0.4 arası başlar
          final localStart = i / (starCount * 2);
          if (progress < localStart) continue;
          final localProgress =
              ((progress - localStart) / (1.0 - localStart)).clamp(0.0, 1.0);
          // Eased dışa açılma + sondan fade-out
          final eased = Curves.easeOutCubic.transform(localProgress);
          final radius = eased * maxRadius;
          final angle = (i * 2 * math.pi / starCount) - math.pi / 2;
          final x = originX + math.cos(angle) * radius;
          final y = originY + math.sin(angle) * radius;
          // Opacity peak ortada, sondan fade
          final opacity = localProgress < 0.7
              ? 1.0
              : (1.0 - (localProgress - 0.7) / 0.3);
          // Boyut: küçükten büyür, sonda çok hafif daralır
          final scale = 0.4 + (eased * 1.0) - (localProgress * localProgress * 0.3);

          // Renk: çift index amber, tek index green — sketch defter hissi
          final color = i.isEven ? t.palette.inkAmber : t.palette.inkGreen;
          stars.add(
            Positioned(
              left: x - 12,
              top: y - 12,
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: scale.clamp(0.0, 2.0),
                  child: DoodleStar(size: 24, color: color),
                ),
              ),
            ),
          );
        }
        return Stack(children: stars);
      },
    );
  }
}

/// Streak milestone tırnağı: ekrana büyük italic Caveat metin, scale-up +
/// hafif fade-out (1400ms toplam). Tırnağı [_milestoneCtrl] tetikler.
class _MilestoneOverlay extends StatelessWidget {
  final AnimationController controller;
  final int milestone;
  const _MilestoneOverlay({
    required this.controller,
    required this.milestone,
  });

  String _label(AppLocalizations l) {
    switch (milestone) {
      case 20: return l.gameMilestone20;
      case 15: return l.gameMilestone15;
      case 10: return l.gameMilestone10;
      case 5: return l.gameMilestone5;
      default: return l.gameMilestone3;
    }
  }

  Color _color(AppColorsPalette p) {
    if (milestone >= 15) return p.inkAmber;
    if (milestone >= 10) return p.inkGreen;
    return p.inkBlue;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) {
        if (controller.value == 0) return const SizedBox.shrink();
        final v = controller.value;
        // 0-0.2: scale up (0.5 → 1.1)
        // 0.2-0.6: hold (1.1)
        // 0.6-1.0: fade-out + slight scale down to 1.0
        double scale;
        double opacity;
        if (v < 0.2) {
          final p = Curves.easeOutBack.transform(v / 0.2);
          scale = 0.5 + p * 0.6;
          opacity = p;
        } else if (v < 0.6) {
          scale = 1.1;
          opacity = 1.0;
        } else {
          final p = (v - 0.6) / 0.4;
          scale = 1.1 - p * 0.1;
          opacity = 1.0 - p;
        }
        return Center(
          child: Transform.translate(
            offset: Offset(0, -r.scale(80)),
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: -0.04,
                  child: Text(
                    _label(l),
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      fontSize: r.value(phone: 64.0, tablet: 96.0),
                      color: _color(t.palette),
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
