import 'package:flutter/material.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';

class SketchButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Widget? leading;
  final double width;
  final double height;
  final double fontSize;
  final Color? color;
  final int seed;
  final bool primary;
  final double tilt; // derece (negatif = sola)

  const SketchButton({
    super.key,
    required this.label,
    this.onTap,
    this.leading,
    this.width = 240,
    this.height = 64,
    this.fontSize = 28,
    this.color,
    this.seed = 7,
    this.primary = false,
    this.tilt = 0,
  });

  @override
  State<SketchButton> createState() => _SketchButtonState();
}

class _SketchButtonState extends State<SketchButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final c = widget.color ?? t.palette.pencil;
    return Transform.rotate(
      angle: widget.tilt * 3.14159 / 180,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: CustomPaint(
              painter: SketchRectPainter(
                color: c,
                strokeWidth: widget.primary ? 2.8 : 2.0,
                seed: widget.seed,
                doubleStroke: widget.primary,
                radius: 8,
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.leading != null) ...[widget.leading!, const SizedBox(width: 10)],
                    Text(widget.label, style: TextStyle(
                      fontFamily: 'Caveat', fontWeight: FontWeight.w700,
                      fontSize: widget.fontSize, color: c, height: 1.0,
                    )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
