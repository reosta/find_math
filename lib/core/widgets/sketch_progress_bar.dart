import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';

/// Sketch çerçeve + tarama (hatch) dolu ilerleme çubuğu. Splash'taki
/// loading bar ve oyun ekranındaki countdown timer için ortak primitive.
///
/// `progress`: 0.0–1.0 (0 = boş, 1 = tam dolu).
/// Countdown için `remainingTime / totalTime` ver — azaldıkça çubuk küçülür.
class SketchProgressBar extends StatelessWidget {
  final double progress;
  final double width;
  final double height;
  final int seed;
  final Color? color;
  final double strokeWidth;
  final double radius;

  const SketchProgressBar({
    super.key,
    required this.progress,
    required this.width,
    required this.height,
    this.seed = 20,
    this.color,
    this.strokeWidth = 1.5,
    this.radius = 3,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final c = color ?? t.palette.pencil;
    final clamped = progress.clamp(0.0, 1.0);
    final fillThickness = height - 6; // 3px padding her tarafta
    final fillWidth = (width - 6) * clamped;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // Çerçeve
          CustomPaint(
            size: Size(width, height),
            painter: SketchRectPainter(
              color: c,
              strokeWidth: strokeWidth,
              seed: seed,
              radius: radius,
            ),
          ),
          // Tarama dolgu (animated width)
          Positioned(
            top: 3,
            left: 3,
            height: fillThickness,
            width: fillWidth,
            child: ClipRect(
              child: CustomPaint(
                size: Size(width, fillThickness),
                painter: SketchHatchPainter(
                  color: c,
                  spacing: 3,
                  angle: -30,
                  opacity: 0.7,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
