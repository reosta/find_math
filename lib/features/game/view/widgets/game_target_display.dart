import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/active_game_mode_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/game/model/game_mode.dart';
import 'package:find_math/features/game/viewmodel/game_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Hedef sayı kartı + üstünde efektif zorluk badge.
/// Yeni puzzle gelince fade+scale ile değişir; zorluk değişiminde
/// AnimatedSwitcher ile geçiş.
class GameTargetDisplay extends ConsumerWidget {
  const GameTargetDisplay({super.key});

  static String _difficultyLabel(Difficulty d, AppLocalizations l) {
    switch (d) {
      case Difficulty.kolay: return l.difficultyEasy;
      case Difficulty.orta: return l.difficultyMedium;
      case Difficulty.zor: return l.difficultyHard;
      case Difficulty.usta: return l.difficultyMaster;
    }
  }

  static Color _difficultyColor(AppColorsPalette p, Difficulty d) {
    switch (d) {
      case Difficulty.kolay: return p.pencilFaded;
      case Difficulty.orta: return p.inkBlue;
      case Difficulty.zor: return p.inkGreen;
      case Difficulty.usta: return p.inkAmber;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameViewModelProvider);
    final target = state.current.target;
    final difficulty = state.difficulty;
    final difficultyColor = _difficultyColor(t.palette, difficulty);
    final mode = ref.read(activeGameModeProvider);
    // Practice'te zorluk badge'i anlamsız (trainer profili kullanılıyor) — gizle.
    final showDifficultyBadge = mode != GameMode.practice;

    final w = r.value(phone: 200.0, phoneLandscape: 180.0, tablet: 280.0, tabletLandscape: 320.0);
    final h = r.value(phone: 110.0, phoneLandscape: 90.0, tablet: 150.0, tabletLandscape: 160.0);
    final numberSize = r.value(phone: 56.0, phoneLandscape: 48.0, tablet: 80.0, tabletLandscape: 88.0);
    final labelSize = r.value(phone: 18.0, tablet: 24.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Difficulty badge — zorluk seviyesi değiştiğinde animated transition
        if (showDifficultyBadge) ...[
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: Tween(begin: 0.7, end: 1.0).animate(
                CurvedAnimation(parent: anim, curve: Curves.elasticOut),
              ),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: _DifficultyBadge(
              key: ValueKey(difficulty),
              label: _difficultyLabel(difficulty, l),
              color: difficultyColor,
            ),
          ),
          SizedBox(height: r.scale(6)),
        ],
        // Hedef kartı
        SizedBox(
          width: w,
          height: h,
          child: CustomPaint(
            painter: SketchRectPainter(
              color: difficultyColor,
              strokeWidth: 2.5,
              seed: 711,
              doubleStroke: true,
              radius: 10,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween(begin: 0.85, end: 1.0).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                  ),
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey(target),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l.gameTargetLabel,
                    style: TextStyle(
                      fontFamily: 'ArchitectsDaughter',
                      fontSize: labelSize,
                      color: t.palette.pencil.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: r.scale(4)),
                  Text(
                    '$target',
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: numberSize,
                      color: t.palette.pencil,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DifficultyBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _DifficultyBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.scale(10), vertical: r.scale(4)),
      child: CustomPaint(
        painter: SketchRectPainter(
          color: color, strokeWidth: 1.6, seed: 712, radius: 6),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.scale(10), vertical: r.scale(3)),
          child: Text(
            '★ ${label.toUpperCase()}',
            style: TextStyle(
              fontFamily: 'ArchitectsDaughter',
              fontSize: r.scale(14),
              letterSpacing: 1.5,
              color: color,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
