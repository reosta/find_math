import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/providers/ads_provider.dart';
import 'package:find_math/core/providers/flash_high_score_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/features/flash/domain/flash_generator.dart';
import 'package:find_math/features/flash/model/flash_state.dart';
import 'package:find_math/features/flash/view/widgets/flash_answer_time_bar.dart';
import 'package:find_math/features/flash/view/widgets/flash_choices.dart';
import 'package:find_math/features/flash/view/widgets/flash_hint_chip.dart';
import 'package:find_math/features/flash/view/widgets/flash_overlays.dart';
import 'package:find_math/features/flash/view/widgets/flash_stage.dart';
import 'package:find_math/features/flash/view/widgets/flash_top_bar.dart';
import 'package:find_math/features/flash/viewmodel/flash_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Flash Aritmetik ekranı. Faz makinesinin (`FlashPhase`) görselleri:
///   intro       → büyük "hazır ol" + countdown
///   flashing    → ekrana sırayla sayı/operatör flash
///   answering   → "= ?" + 4 sketch buton 2x2 grid
///   feedback    → kısa yeşil/kırmızı pulse
///   gameOver    → result popup
class FlashScreen extends ConsumerStatefulWidget {
  const FlashScreen({super.key});

  @override
  ConsumerState<FlashScreen> createState() => _FlashScreenState();
}

class _FlashScreenState extends ConsumerState<FlashScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  bool _wasBackgrounded = false;
  bool _gameOverShown = false;
  /// Game over popup'ı "yeni rekor!" celebration göstermek için, skor
  /// `recordIfBest` ile güncellenmeden ÖNCE'ki en iyi skor.
  int _bestBeforeRun = 0;

  // Visual juice controller'ları.
  /// Doğru cevap → yeşil edge glow.
  late final AnimationController _correctGlowCtrl;
  /// Yanlış cevap → kırmızı edge glow. (Shake animasyonu kaldırıldı; cihaz
  /// titreşimi yeterli görsel ödevini görüyor.)
  late final AnimationController _wrongGlowCtrl;
  late final AnimationController _comboCtrl;
  late final AnimationController _speedBonusCtrl;
  /// Şu an gösterilen combo değeri (3, 5, 10). 0 = combo overlay yok.
  int _activeCombo = 0;
  /// Şu an gösterilen hız bonusu puanı. 0 = floating text yok.
  int _activeSpeedBonus = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _correctGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _wrongGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _comboCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _speedBonusCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    // Intro fazını tetikle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(flashViewModelProvider.notifier).startIntro();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _correctGlowCtrl.dispose();
    _wrongGlowCtrl.dispose();
    _comboCtrl.dispose();
    _speedBonusCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final vm = ref.read(flashViewModelProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      if (!_wasBackgrounded) {
        _wasBackgrounded = true;
        vm.pauseTimer();
      }
    } else if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      vm.resumeTimer();
    }
  }

  Future<void> _onExitRequest() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final shouldExit = await SketchPopup.show<bool>(
      context,
      title: l.exitGameTitle,
      seed: 920,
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
                    seed: 921,
                    tilt: -1,
                    onTap: () {
                      _haptic('light');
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
                    seed: 922,
                    tilt: 1,
                    color: t.palette.inkRed,
                    onTap: () {
                      _haptic('medium');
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
      context.go('/menu');
    }
  }

  /// İpucu chip tıklandığında:
  ///   - Hak > 0 → `useHint()` (sequence replay)
  ///   - Hak = 0 + rewarded ad ready → ad göster + `useHintAfterAd`
  ///   - Hak = 0 + ad yok → chip zaten disabled, hiç çağrılmaz
  void _onHintPressed() {
    final vm = ref.read(flashViewModelProvider.notifier);
    final state = ref.read(flashViewModelProvider);
    if (state.hintsRemaining > 0) {
      _haptic('light');
      vm.useHint();
      return;
    }
    final adsCtl = ref.read(adsControllerProvider);
    if (!adsCtl.isRewardedReady) return;
    _haptic('light');
    vm.pauseTimer();
    // ignore: discarded_futures
    adsCtl
        .showRewarded(onReward: () => vm.useHintAfterAd())
        .whenComplete(() {
      if (mounted) vm.resumeTimer();
    });
  }

  void _haptic(String kind) {
    final s = ref.read(settingsViewModelProvider);
    if (!s.hapticEnabled) return;
    switch (kind) {
      case 'light': HapticFeedback.lightImpact(); break;
      case 'medium': HapticFeedback.mediumImpact(); break;
      case 'heavy': HapticFeedback.heavyImpact(); break;
      case 'vibrate': HapticFeedback.vibrate(); break;
      case 'selection': HapticFeedback.selectionClick(); break;
    }
  }

  /// Streak milestone — combo celebration tetikleyici. Sabit set yerine
  /// formül: 3, 5, 10 erken motivasyon; 15+ her 5'in katında celebration
  /// (kullanıcı 20+ streak'te de görsel ödül alır).
  static bool _isComboMilestone(int streak) {
    if (streak < 3) return false;
    if (streak <= 5) return streak == 3 || streak == 5;
    if (streak < 15) return streak == 10;
    return streak % 5 == 0; // 15, 20, 25, 30...
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(flashViewModelProvider);

    ref.listen(flashViewModelProvider, (prev, next) {
      if (prev != null) {
        if (next.correctCount > prev.correctCount) {
          _haptic('medium');
          _correctGlowCtrl.forward(from: 0);
          if (next.lastSpeedBonus > 0) {
            setState(() => _activeSpeedBonus = next.lastSpeedBonus);
            _speedBonusCtrl.forward(from: 0).whenComplete(() {
              if (mounted) setState(() => _activeSpeedBonus = 0);
            });
          }
          if (_isComboMilestone(next.streak)) {
            setState(() => _activeCombo = next.streak);
            _comboCtrl.forward(from: 0).whenComplete(() {
              if (mounted) setState(() => _activeCombo = 0);
            });
          }
        }
        if (next.wrongCount > prev.wrongCount) {
          _haptic('heavy');
          _haptic('vibrate');
          _wrongGlowCtrl.forward(from: 0);
        }
      }
      if (next.isOver && !_gameOverShown) {
        _gameOverShown = true;
        // Önce eski best'i yakala (popup "yeni rekor!" göstermek için),
        // sonra recordIfBest. Sıra önemli — recordIfBest senkron state günceller.
        _bestBeforeRun = ref.read(flashHighScoreProvider);
        // ignore: discarded_futures
        ref.read(flashHighScoreProvider.notifier).recordIfBest(next.score);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showGameOverPopup();
        });
      }
    });

    final t = AppTheme.of(context);
    final r = Responsive.of(context);

    final mainContent = PaperPage(
      withMargin: true,
      doodles: false,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              r.marginX + 14, r.scale(12), r.scale(20), r.scale(12)),
          child: Column(
            children: [
              FlashTopBar(onExit: _onExitRequest, state: state),
              Expanded(child: FlashStage(state: state)),
              if (state.phase == FlashPhase.answering)
                FlashAnswerTimeBar(state: state),
              if (state.phase == FlashPhase.answering)
                FlashHintChip(state: state, onUseHint: _onHintPressed),
              if (state.phase == FlashPhase.answering)
                FlashChoices(
                  choices: state.choices,
                  onPick: (v) {
                    _haptic('selection');
                    ref.read(flashViewModelProvider.notifier).submitAnswer(v);
                  },
                ),
            ],
          ),
        ),
      ),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onExitRequest();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          mainContent,
          Positioned.fill(
            child: IgnorePointer(
              child: EdgeGlow(
                controller: _correctGlowCtrl,
                color: t.palette.inkGreen,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: EdgeGlow(
                controller: _wrongGlowCtrl,
                color: t.palette.inkRed,
              ),
            ),
          ),
          if (_activeCombo > 0)
            Positioned.fill(
              child: IgnorePointer(
                child: ComboOverlay(
                  controller: _comboCtrl,
                  combo: _activeCombo,
                ),
              ),
            ),
          if (_activeSpeedBonus > 0)
            Positioned.fill(
              child: IgnorePointer(
                child: SpeedBonusOverlay(
                  controller: _speedBonusCtrl,
                  points: _activeSpeedBonus,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showGameOverPopup() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final state = ref.read(flashViewModelProvider);
    final best = ref.read(flashHighScoreProvider);
    final isNewBest = state.score > 0 && state.score > _bestBeforeRun;
    final stage = FlashGenerator.stageFromRound(state.round);
    await SketchPopup.show<void>(
      context,
      title: l.flashGameOver,
      seed: 930,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Yeni rekor banner — sadece bu run high score'u kırdıysa
            if (isNewBest) ...[
              Transform.rotate(
                angle: -0.025,
                child: Text(
                  l.flashNewBestBanner,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    fontSize: r.value(phone: 32.0, tablet: 44.0),
                    color: t.palette.inkAmber,
                    height: 1.0,
                  ),
                ),
              ),
              SizedBox(height: r.scale(8)),
            ],
            Text(
              l.flashYourScore,
              style: TextStyle(
                fontFamily: 'ArchitectsDaughter',
                fontSize: r.scale(15),
                color: t.palette.pencil.withValues(alpha: 0.7),
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '${state.score}',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: r.value(phone: 56.0, tablet: 76.0),
                color: isNewBest ? t.palette.inkAmber : t.palette.pencil,
                height: 1.0,
              ),
            ),
            SizedBox(height: r.scale(4)),
            Text(
              '${l.flashBestScore}: $best',
              style: TextStyle(
                fontFamily: 'Kalam',
                fontWeight: FontWeight.w700,
                fontSize: r.scale(18),
                color: t.palette.pencil,
              ),
            ),
            SizedBox(height: r.scale(14)),
            // Stat satırları — 2x2 grid hissinde
            _FlashStatRow(
              left: _StatItem(label: l.flashStatStage, value: '$stage'),
              right: _StatItem(label: l.flashStatRound, value: '${state.round}'),
            ),
            SizedBox(height: r.scale(8)),
            _FlashStatRow(
              left: _StatItem(
                  label: l.flashStatStreak, value: '${state.bestStreak}'),
              right: _StatItem(
                label: l.flashStatCorrect,
                value: '${state.correctCount}',
                color: t.palette.inkGreen,
              ),
            ),
            SizedBox(height: r.scale(20)),
            SketchButton(
              label: l.flashPlayAgain,
              primary: true,
              width: r.value(phone: 240.0, tablet: 300.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 24.0, tablet: 28.0),
              seed: 931,
              tilt: -1,
              color: t.palette.inkGreen,
              leading: IconAsset('play', size: r.scale(22)),
              onTap: () {
                _haptic('light');
                Navigator.of(ctx).pop();
                _gameOverShown = false;
                ref.invalidate(flashViewModelProvider);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    ref.read(flashViewModelProvider.notifier).startIntro();
                  }
                });
              },
            ),
            SizedBox(height: r.scale(10)),
            SketchButton(
              label: l.flashBackToMenu,
              width: r.value(phone: 240.0, tablet: 300.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 20.0, tablet: 24.0),
              seed: 932,
              tilt: 1,
              color: t.palette.pencil,
              onTap: () {
                _haptic('light');
                Navigator.of(ctx).pop();
                if (mounted) context.go('/menu');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Game-over popup'taki stat satırı (sol/sağ iki etiket).
class _StatItem {
  final String label;
  final String value;
  final Color? color;
  _StatItem({required this.label, required this.value, this.color});
}

class _FlashStatRow extends StatelessWidget {
  final _StatItem left;
  final _StatItem right;
  const _FlashStatRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    Widget cell(_StatItem item) => Expanded(
          child: Column(
            children: [
              Text(
                item.label,
                style: TextStyle(
                  fontFamily: 'ArchitectsDaughter',
                  fontSize: r.scale(13),
                  color: t.palette.pencil.withValues(alpha: 0.7),
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(height: r.scale(2)),
              Text(
                item.value,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.value(phone: 28.0, tablet: 36.0),
                  color: item.color ?? t.palette.pencil,
                  height: 1.0,
                ),
              ),
            ],
          ),
        );
    return Row(children: [cell(left), cell(right)]);
  }
}
