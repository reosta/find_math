import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/flash/domain/flash_generator.dart';
import 'package:find_math/features/flash/model/flash_state.dart';
import 'package:find_math/features/flash/model/flash_step.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Faza göre sayı/operatör flash'ı veya intro countdown veya "= ?" göster.
class FlashStage extends StatelessWidget {
  final FlashState state;
  const FlashStage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    switch (state.phase) {
      case FlashPhase.stageBanner:
        return _buildStageBanner(context);
      case FlashPhase.intro:
        return _buildIntro(context);
      case FlashPhase.answering:
        return _buildAnswering(context);
      case FlashPhase.feedback:
        return _buildFeedback(context);
      case FlashPhase.recap:
        return _buildRecap(context);
      case FlashPhase.flashing:
        return _buildFlashing(context);
      case FlashPhase.gameOver:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStageBanner(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final stage = FlashGenerator.stageFromRound(state.round);
    // Banner genişliği cihaz tipine göre sabitlenir — eski intrinsic-only
    // versiyon tablet landscape'te ortada küçük kalıyordu. Şimdi her cihaz
    // sınıfı kendi orantısını korur.
    final bannerWidth = r.value(
      phone: 280.0,
      phoneLandscape: 360.0,
      tablet: 440.0,
      tabletLandscape: 520.0,
    );
    final underlineWidth = bannerWidth * 0.4;
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: Tween(begin: 0.7, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.elasticOut),
          ),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Column(
          key: ValueKey('stage-$stage'),
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: bannerWidth,
              height: r.value(phone: 72.0, tablet: 96.0),
              child: CustomPaint(
                painter: SketchRectPainter(
                  color: t.palette.inkAmber,
                  strokeWidth: 3,
                  seed: 950 + stage,
                  doubleStroke: true,
                  radius: 10,
                ),
                child: Center(
                  child: Text(
                    l.flashStageLabel(stage),
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: r.value(phone: 48.0, tablet: 64.0),
                      color: t.palette.inkAmber,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: r.scale(12)),
            Text(
              l.flashStageBannerHint,
              style: TextStyle(
                fontFamily: 'ShadowsIntoLight',
                fontSize: r.value(phone: 22.0, tablet: 28.0),
                color: t.palette.pencil.withValues(alpha: 0.85),
              ),
            ),
            SizedBox(height: r.scale(8)),
            // Dekoratif sketch underline — celebration vurgusu.
            SizedBox(
              width: underlineWidth,
              height: 8,
              child: CustomPaint(
                painter: SketchLinePainter(
                  color: t.palette.inkAmber,
                  strokeWidth: 2,
                  seed: 956 + stage,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    return Center(
      child: Text(
        l.flashGetReady,
        style: TextStyle(
          fontFamily: 'Caveat',
          fontWeight: FontWeight.w700,
          fontSize: r.value(phone: 64.0, tablet: 100.0),
          color: t.palette.inkAmber,
          height: 1.0,
        ),
      ),
    );
  }

  Widget _buildAnswering(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    // FittedBox scaleDown: küçük telefonlarda altta bar + chip + 4 şık yığını
    // ezdiğinde `=?` otomatik küçülür; tablet'te tam boyut kalır.
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          l.flashEqualsPrompt,
          style: TextStyle(
            fontFamily: 'Caveat',
            fontWeight: FontWeight.w700,
            fontSize: r.value(phone: 120.0, tablet: 180.0),
            color: t.palette.pencil,
            height: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildFeedback(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final correct = state.lastAnswerCorrect ?? false;
    final color = correct ? t.palette.inkGreen : t.palette.inkRed;
    final icon = correct ? 'check' : 'close';
    return Center(
      child: SizedBox(
        width: r.value(phone: 120.0, tablet: 180.0),
        height: r.value(phone: 120.0, tablet: 180.0),
        child: CustomPaint(
          painter: SketchCirclePainter(
            color: color,
            strokeWidth: 3,
            seed: 935,
            fill: color.withValues(alpha: 0.15),
          ),
          child: Center(
            child: IconAsset(icon,
                size: r.value(phone: 60.0, tablet: 90.0), color: color),
          ),
        ),
      ),
    );
  }

  /// Recap fazı — tüm sequence bir kerede ekranda. Uzun sequence'lerde
  /// (stage 7-8: 5-6 sayı + 4-5 op) `Wrap` küçük telefonlarda 2 satıra böler.
  Widget _buildRecap(BuildContext context) {
    final r = Responsive.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.scale(12)),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (child, anim) => ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            ),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: Wrap(
            key: ValueKey('recap-${state.round}-${state.hintsUsed}'),
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: r.scale(8),
            runSpacing: r.scale(8),
            children: [
              for (var i = 0; i < state.sequence.length; i++)
                _StepToken(step: state.sequence[i], indexKey: i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlashing(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final idx = state.currentStepIndex;
    if (idx < 0 || idx >= state.sequence.length) {
      return const SizedBox.shrink();
    }
    final step = state.sequence[idx];
    final isOp = step is OperatorFlash;
    final text = isOp ? step.op : (step as NumberFlash).value.toString();
    final color = isOp ? t.palette.inkBlue : t.palette.pencil;
    final fontSize = isOp
        ? r.value(phone: 90.0, tablet: 130.0)
        : r.value(phone: 140.0, tablet: 200.0);

    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: Tween(begin: 0.7, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Text(
          text,
          key: ValueKey('$idx-$text'),
          style: TextStyle(
            fontFamily: 'Caveat',
            fontWeight: FontWeight.w700,
            fontSize: fontSize,
            color: color,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

/// Sequence içinde tek bir sayı veya operatör — eklenirken scale-in
/// animasyonu. Number ve operator farklı stil: number büyük pencil,
/// operator biraz daha küçük inkBlue.
class _StepToken extends StatefulWidget {
  final FlashStep step;
  final int indexKey;
  const _StepToken({required this.step, required this.indexKey});

  @override
  State<_StepToken> createState() => _StepTokenState();
}

class _StepTokenState extends State<_StepToken>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final step = widget.step;
    final isOp = step is OperatorFlash;
    final text = isOp ? step.op : (step as NumberFlash).value.toString();
    final color = isOp ? t.palette.inkBlue : t.palette.pencil;
    final fontSize = isOp
        ? r.value(phone: 64.0, tablet: 90.0)
        : r.value(phone: 90.0, tablet: 128.0);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final curve = Curves.easeOutBack.transform(_ctrl.value);
        return Transform.scale(
          scale: 0.6 + curve * 0.4,
          child: Opacity(opacity: _ctrl.value, child: child),
        );
      },
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Caveat',
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          color: color,
          height: 1.0,
        ),
      ),
    );
  }
}
