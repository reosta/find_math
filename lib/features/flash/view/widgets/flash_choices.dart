import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';

/// 4 şık 2x2 grid sketch buton.
class FlashChoices extends StatelessWidget {
  final List<int> choices;
  final ValueChanged<int> onPick;
  const FlashChoices({
    super.key,
    required this.choices,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Padding(
      // Üst boşluk telefon dikey'de küçülür — `=?` daha çok dikey alan alsın.
      padding: EdgeInsets.only(top: r.value(phone: 8.0, tablet: 16.0)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var row = 0; row < 2; row++) ...[
            Row(
              children: [
                for (var col = 0; col < 2; col++) ...[
                  if (col > 0) SizedBox(width: r.scale(12)),
                  Expanded(
                    child: _ChoiceButton(
                      value: choices[row * 2 + col],
                      seed: 940 + row * 2 + col,
                      onTap: () => onPick(choices[row * 2 + col]),
                    ),
                  ),
                ],
              ],
            ),
            if (row == 0) SizedBox(height: r.scale(12)),
          ],
        ],
      ),
    );
  }
}

class _ChoiceButton extends StatefulWidget {
  final int value;
  final int seed;
  final VoidCallback onTap;
  const _ChoiceButton({
    required this.value,
    required this.seed,
    required this.onTap,
  });

  @override
  State<_ChoiceButton> createState() => _ChoiceButtonState();
}

class _ChoiceButtonState extends State<_ChoiceButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: SizedBox(
          height: r.value(phone: 70.0, tablet: 90.0),
          child: CustomPaint(
            painter: SketchRectPainter(
              color: t.palette.pencil,
              strokeWidth: 2.5,
              seed: widget.seed,
              doubleStroke: true,
              radius: 8,
            ),
            child: Center(
              child: Text(
                '${widget.value}',
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.value(phone: 42.0, tablet: 56.0),
                  color: t.palette.inkBlue,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
