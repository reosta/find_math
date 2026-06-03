import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Doğru/yanlış cevap kenar parlaması — sol ve sağ kenardan ince yeşil/kırmızı
/// gradient. Game ekranındaki `EdgeGlow` pattern'ı (subtle, dikkat çekmeyen).
class EdgeGlow extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  const EdgeGlow({super.key, required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) {
        if (controller.value == 0) return const SizedBox.shrink();
        final eased = Curves.easeInOutSine.transform(controller.value);
        final intensity = math.sin(eased * math.pi);
        final opacity = (intensity * 0.30).clamp(0.0, 1.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: const [0.0, 0.10, 0.90, 1.0],
              colors: [
                color.withValues(alpha: opacity),
                Colors.transparent,
                Colors.transparent,
                color.withValues(alpha: opacity),
              ],
            ),
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

/// Combo celebration overlay — "3× COMBO!" büyük amber italic.
/// Scale up → hold → fade out (~1.2sn). Game ekranındaki streak milestone
/// overlay pattern'ı.
class ComboOverlay extends StatelessWidget {
  final AnimationController controller;
  final int combo;
  const ComboOverlay({
    super.key,
    required this.controller,
    required this.combo,
  });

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
        // 0-0.2: scale up 0.5 → 1.1 (easeOutBack)
        // 0.2-0.7: hold 1.1
        // 0.7-1.0: fade-out + slight scale-down
        double scale;
        double opacity;
        if (v < 0.2) {
          final p = Curves.easeOutBack.transform(v / 0.2);
          scale = 0.5 + p * 0.6;
          opacity = p;
        } else if (v < 0.7) {
          scale = 1.1;
          opacity = 1.0;
        } else {
          final p = (v - 0.7) / 0.3;
          scale = 1.1 - p * 0.1;
          opacity = 1.0 - p;
        }
        // Combo seviyesine göre renk: 3→inkBlue, 5→inkGreen, 10+→inkAmber
        final color = combo >= 10
            ? t.palette.inkAmber
            : combo >= 5
                ? t.palette.inkGreen
                : t.palette.inkBlue;
        return Center(
          child: Transform.translate(
            offset: Offset(0, -r.scale(60)),
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: -0.04,
                  child: Text(
                    l.flashComboLabel(combo),
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      fontSize: r.value(phone: 58.0, tablet: 84.0),
                      color: color,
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

/// Hız bonusu floating text — "+50 hızlı!" ekranın orta üst tarafında yukarı
/// doğru süzülerek kaybolur. 1sn süre.
class SpeedBonusOverlay extends StatelessWidget {
  final AnimationController controller;
  final int points;
  const SpeedBonusOverlay({
    super.key,
    required this.controller,
    required this.points,
  });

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
        // 0-0.15: scale in + opacity 0→1
        // 0.15-1: yukarı kaydır + fade out
        double opacity;
        double dy;
        if (v < 0.15) {
          opacity = v / 0.15;
          dy = 0;
        } else {
          final p = (v - 0.15) / 0.85;
          opacity = (1.0 - p).clamp(0.0, 1.0);
          dy = -r.scale(60) * p;
        }
        return Center(
          child: Transform.translate(
            offset: Offset(0, dy - r.scale(40)),
            child: Opacity(
              opacity: opacity,
              child: Text(
                l.flashSpeedBonusLabel(points),
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.value(phone: 36.0, tablet: 48.0),
                  color: t.palette.inkGreen,
                  height: 1.0,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
