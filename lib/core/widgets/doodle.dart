import 'package:flutter/material.dart';
import 'package:find_math/core/theme/colors.dart';

class DoodleStar extends StatelessWidget {
  final double size;
  final Color? color;
  const DoodleStar({super.key, this.size = 30, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.of(context).palette.pencil;
    return CustomPaint(size: Size(size, size), painter: _StarPainter(c));
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  _StarPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 30;
    final path = Path()
      ..moveTo(15 * s, 4 * s)
      ..lineTo(17 * s, 12 * s)..lineTo(24 * s, 13 * s)
      ..lineTo(18.5 * s, 18 * s)..lineTo(20 * s, 25 * s)
      ..lineTo(15 * s, 21 * s)..lineTo(10 * s, 25 * s)
      ..lineTo(11.5 * s, 18 * s)..lineTo(6 * s, 13 * s)
      ..lineTo(13 * s, 12 * s)..close();
    canvas.drawPath(path, Paint()
      ..color = color..strokeWidth = 1.5..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round);
  }
  @override bool shouldRepaint(_) => false;
}
