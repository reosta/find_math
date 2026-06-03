import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/flash/domain/flash_generator.dart';
import 'package:find_math/features/flash/model/flash_state.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Üst bar: X | (skor üstte / 'AŞAMA N · TUR M' chip altta) | canlar.
/// AnimatedSwitcher ile tur değişiminde elastic scale.
class FlashTopBar extends StatelessWidget {
  final VoidCallback onExit;
  final FlashState state;
  const FlashTopBar({super.key, required this.onExit, required this.state});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final stage = FlashGenerator.stageFromRound(state.round);
    return Padding(
      padding: EdgeInsets.only(bottom: r.scale(10)),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onExit,
            child: SizedBox(
              width: r.value(phone: 42.0, tablet: 50.0),
              height: r.value(phone: 42.0, tablet: 50.0),
              child: CustomPaint(
                painter: SketchRectPainter(
                  color: t.palette.pencil,
                  strokeWidth: 2.0,
                  seed: 900,
                  radius: 7,
                ),
                child: Center(
                  child: IconAsset('close',
                      size: r.value(phone: 22.0, tablet: 28.0)),
                ),
              ),
            ),
          ),
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${state.score}',
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.value(phone: 36.0, tablet: 48.0),
                  color: t.palette.pencil,
                  height: 1.0,
                ),
              ),
              SizedBox(height: r.scale(4)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.92, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                child: _StageRoundChip(
                  key: ValueKey('s$stage-r${state.round}'),
                  stage: stage,
                  round: state.round,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final alive = i < state.lives;
              return Padding(
                padding: EdgeInsets.only(left: r.scale(3)),
                child: IconAsset(
                  alive ? 'heart_filled' : 'heart',
                  size: r.value(phone: 24.0, tablet: 30.0),
                  color: alive ? t.palette.inkRed : t.palette.pencilFaded,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Top bar 'AŞAMA N · TUR M' chip — amber sketch frame içinde tek satır.
class _StageRoundChip extends StatelessWidget {
  final int stage;
  final int round;
  const _StageRoundChip({
    super.key,
    required this.stage,
    required this.round,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: r.value(phone: 28.0, tablet: 34.0),
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.inkAmber,
          strokeWidth: 1.8,
          seed: 960 + stage,
          radius: 6,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.scale(10)),
          child: Center(
            child: Text(
              '${l.flashStageLabel(stage)} · ${l.flashRoundLabel(round)}',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: r.value(phone: 16.0, tablet: 20.0),
                color: t.palette.inkAmber,
                letterSpacing: 0.5,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
