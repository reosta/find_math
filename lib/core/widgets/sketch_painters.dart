import 'dart:math';
import 'package:flutter/material.dart';

/// Karakalem ile çizilmiş gibi duran dikdörtgen.
/// Her [seed] kendine özgü titrek bir hat üretir.
class SketchRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int seed;
  final bool doubleStroke;
  final double radius;

  SketchRectPainter({
    required this.color,
    this.strokeWidth = 2,
    this.seed = 1,
    this.doubleStroke = false,
    this.radius = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(seed);
    double j(double n) => (rand.nextDouble() - 0.5) * n;

    Path buildPath(double offset) {
      final x1 = 3 + j(1.2) + offset;
      final y1 = 3 + j(1.2) + offset;
      final x2 = size.width - 3 + j(1.2) - offset;
      final y2 = 3 + j(1.2) + offset;
      final x3 = size.width - 3 + j(1.2) - offset;
      final y3 = size.height - 3 + j(1.2) - offset;
      final x4 = 3 + j(1.2) + offset;
      final y4 = size.height - 3 + j(1.2) - offset;

      final p = Path();
      p.moveTo(x1 + radius, y1);
      p.quadraticBezierTo((x1 + x2) / 2 + j(1.5), (y1 + y2) / 2 + j(1.5), x2 - radius, y2);
      p.quadraticBezierTo(x2, y2, x2, y2 + radius);
      p.quadraticBezierTo((x2 + x3) / 2 + j(1.5), (y2 + y3) / 2 + j(1.5), x3, y3 - radius);
      p.quadraticBezierTo(x3, y3, x3 - radius, y3);
      p.quadraticBezierTo((x3 + x4) / 2 + j(1.5), (y3 + y4) / 2 + j(1.5), x4 + radius, y4);
      p.quadraticBezierTo(x4, y4, x4, y4 - radius);
      p.quadraticBezierTo((x4 + x1) / 2 + j(1.5), (y4 + y1) / 2 + j(1.5), x1, y1 + radius);
      p.quadraticBezierTo(x1, y1, x1 + radius, y1);
      p.close();
      return p;
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(buildPath(0), paint);

    if (doubleStroke) {
      final p2 = Paint()
        ..color = color.withOpacity(0.5)
        ..strokeWidth = strokeWidth * 0.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(buildPath(2.5), p2);
    }
  }

  @override
  bool shouldRepaint(covariant SketchRectPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth ||
          old.seed != seed || old.doubleStroke != doubleStroke || old.radius != radius;
}

/// Karakalem daire (toggle, slider thumb için)
class SketchCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int seed;
  final Color? fill;

  SketchCirclePainter({required this.color, this.strokeWidth = 2, this.seed = 1, this.fill});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(seed);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = (size.shortestSide / 2) - 3;

    final points = <Offset>[];
    for (int i = 0; i <= 12; i++) {
      final angle = (i / 12) * 2 * pi;
      final jitter = (rand.nextDouble() - 0.5) * 1.5;
      points.add(Offset(cx + cos(angle) * (r + jitter), cy + sin(angle) * (r + jitter)));
    }

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final cpx = (prev.dx + cur.dx) / 2 + (rand.nextDouble() - 0.5);
      final cpy = (prev.dy + cur.dy) / 2 + (rand.nextDouble() - 0.5);
      path.quadraticBezierTo(cpx, cpy, cur.dx, cur.dy);
    }
    path.close();

    if (fill != null) {
      canvas.drawPath(path, Paint()..color = fill!..style = PaintingStyle.fill);
    }
    canvas.drawPath(path, Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant SketchCirclePainter old) =>
      old.color != color || old.strokeWidth != strokeWidth || old.seed != seed || old.fill != fill;
}

/// Tek dalgalı çizgi (alt çizili, separator için)
class SketchLinePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int seed;
  final bool wavy;

  SketchLinePainter({required this.color, this.strokeWidth = 2, this.seed = 1, this.wavy = true});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(seed);
    const segments = 6;
    final path = Path()..moveTo(2, size.height / 2 + (rand.nextDouble() - 0.5) * 2);
    for (int i = 1; i <= segments; i++) {
      final x = (size.width / segments) * i;
      final y = size.height / 2 + (wavy ? (rand.nextDouble() - 0.5) * 2.5 : 0);
      final cpx = x - (size.width / segments) / 2;
      final cpy = size.height / 2 + (rand.nextDouble() - 0.5) * 2.5;
      path.quadraticBezierTo(cpx, cpy, x, y);
    }
    canvas.drawPath(path, Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant SketchLinePainter old) =>
      old.color != color || old.strokeWidth != strokeWidth || old.seed != seed;
}

/// Tarama dolgusu — slider fill, podyum dolgu için
class SketchHatchPainter extends CustomPainter {
  final Color color;
  final double spacing;
  final double angle; // derece
  final double opacity;

  SketchHatchPainter({required this.color, this.spacing = 6, this.angle = -45, this.opacity = 0.4});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(angle * pi / 180);
    canvas.translate(-size.width / 2, -size.height / 2);

    final diag = sqrt(size.width * size.width + size.height * size.height);
    final count = (diag / spacing).ceil() + 4;
    for (int i = -count; i < count; i++) {
      final off = i * spacing;
      canvas.drawLine(Offset(off, -diag), Offset(off + diag, diag), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SketchHatchPainter old) =>
      old.color != color || old.spacing != spacing || old.angle != angle || old.opacity != opacity;
}
