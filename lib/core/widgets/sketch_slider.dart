import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';

/// Tasarım sistemine uygun el-çizimi slider.
/// Track: SketchRectPainter (kareli kağıt çerçevesi).
/// Doluluk (sol tarafta): SketchHatchPainter taraması.
/// Thumb: SketchCirclePainter (sketch daire).
///
/// Değer 0.0–1.0 aralığında. Drag ile pozisyon değişir, [onChanged] tetiklenir.
class SketchSlider extends StatefulWidget {
  /// Mevcut değer (0.0 - 1.0).
  final double value;
  /// Değer değiştiğinde çağrılır (drag sırasında her tick).
  final ValueChanged<double> onChanged;
  /// Track + thumb rengi. Default: t.palette.pencil.
  final Color? color;
  /// Doluluk rengi (hatch). Default: t.palette.inkBlue.
  final Color? fillColor;
  final int seed;

  const SketchSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.color,
    this.fillColor,
    this.seed = 950,
  });

  @override
  State<SketchSlider> createState() => _SketchSliderState();
}

class _SketchSliderState extends State<SketchSlider> {
  void _updateFromGlobal(Offset globalPosition, RenderBox box) {
    final localX = box.globalToLocal(globalPosition).dx;
    final width = box.size.width;
    if (width <= 0) return;
    final v = (localX / width).clamp(0.0, 1.0);
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final track = widget.color ?? t.palette.pencil;
    final fill = widget.fillColor ?? t.palette.inkBlue;
    final h = r.value(phone: 28.0, tablet: 36.0);
    final thumbSize = r.value(phone: 24.0, tablet: 30.0);

    return SizedBox(
      height: h,
      child: LayoutBuilder(
        builder: (ctx, c) {
          final w = c.maxWidth;
          final clamped = widget.value.clamp(0.0, 1.0);
          // Thumb merkezi için x pozisyonu (kenarlardan thumb yarıçapı kadar pad)
          final innerPadding = thumbSize / 2;
          final innerW = (w - 2 * innerPadding).clamp(0.0, double.infinity);
          final thumbCenterX = innerPadding + innerW * clamped;
          final fillW = thumbCenterX.clamp(0.0, w);

          return RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              _ImmediateHorizontalDragRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                      _ImmediateHorizontalDragRecognizer>(
                () => _ImmediateHorizontalDragRecognizer(),
                (instance) {
                  instance.onDown = (details) {
                    final box = ctx.findRenderObject() as RenderBox?;
                    if (box != null) {
                      _updateFromGlobal(details.globalPosition, box);
                    }
                  };
                  instance.onUpdate = (details) {
                    final box = ctx.findRenderObject() as RenderBox?;
                    if (box != null) {
                      _updateFromGlobal(details.globalPosition, box);
                    }
                  };
                },
              ),
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Track (sketch çerçeve)
                Positioned(
                  left: 0, right: 0, top: 0, bottom: 0,
                  child: CustomPaint(
                    size: Size(w, h),
                    painter: SketchRectPainter(
                      color: track,
                      strokeWidth: 1.6,
                      seed: widget.seed,
                      radius: h / 2,
                    ),
                  ),
                ),
                // Doluluk (hatch tarama, sadece sol kısım)
                Positioned(
                  left: 0,
                  top: 2,
                  bottom: 2,
                  width: fillW,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(h / 2),
                    child: CustomPaint(
                      size: Size(fillW, h - 4),
                      painter: SketchHatchPainter(
                        color: fill,
                        spacing: 4,
                        angle: -45,
                        opacity: 0.45,
                      ),
                    ),
                  ),
                ),
                // Thumb (sketch daire)
                Positioned(
                  left: thumbCenterX - thumbSize / 2,
                  top: (h - thumbSize) / 2,
                  width: thumbSize,
                  height: thumbSize,
                  child: CustomPaint(
                    painter: SketchCirclePainter(
                      color: track,
                      strokeWidth: 2,
                      seed: widget.seed + 1,
                      fill: fill,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Yatay drag'i tek başına talep eden recognizer — slider üzerine bastığı an
/// tepki versin (parent ScrollView/ListView ile çakışmasın).
class _ImmediateHorizontalDragRecognizer extends HorizontalDragGestureRecognizer {
  @override
  void rejectGesture(int pointer) {
    acceptGesture(pointer);
  }
}
