import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Tasarım sistemine uygun saat seçici — `ListWheelScrollView` tabanlı,
/// sketch çerçeve + Caveat font. Saat (0-23) ve dakika (0-59) için iki ayrı
/// scroll wheel; ortadaki seçili öğe sketch border ile vurgulanır.
///
/// Kullanım:
/// ```dart
/// final picked = await SketchTimePicker.show(
///   context,
///   initial: TimeOfDay(hour: 19, minute: 0),
///   seed: 800,
/// );
/// ```
class SketchTimePicker {
  SketchTimePicker._();

  static Future<TimeOfDay?> show(
    BuildContext context, {
    required TimeOfDay initial,
    int seed = 800,
  }) async {
    final l = AppLocalizations.of(context);
    int hour = initial.hour;
    int minute = initial.minute;

    return await SketchPopup.show<TimeOfDay>(
      context,
      title: l.settingsNotificationsTime,
      seed: seed,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final t = AppTheme.of(ctx);
          final r = Responsive.of(ctx);
          return Padding(
            padding: EdgeInsets.symmetric(vertical: r.scale(8)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Wheel(
                      max: 24,
                      initial: hour,
                      seed: seed + 1,
                      onChanged: (v) => setState(() => hour = v),
                    ),
                    SizedBox(width: r.scale(10)),
                    Text(
                      ':',
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(48),
                        color: t.palette.pencil,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: r.scale(10)),
                    _Wheel(
                      max: 60,
                      initial: minute,
                      seed: seed + 2,
                      onChanged: (v) => setState(() => minute = v),
                    ),
                  ],
                ),
                SizedBox(height: r.scale(20)),
                SketchButton(
                  label: l.commonDone,
                  primary: true,
                  width: r.value(phone: 200.0, tablet: 240.0),
                  height: r.value(phone: 56.0, tablet: 64.0),
                  fontSize: r.value(phone: 24.0, tablet: 28.0),
                  seed: seed + 3,
                  tilt: -1,
                  color: t.palette.inkGreen,
                  onTap: () => Navigator.of(ctx).pop(
                    TimeOfDay(hour: hour, minute: minute),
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

/// Tek bir scroll wheel — 0..[max-1] arası tam sayılar, ortada seçili.
/// Sketch çerçeveli kutu içinde, ortadaki item highlight box ile vurgulanır.
/// Üst+alt fade overlay (gradient) "perspective" hissi verir.
class _Wheel extends StatefulWidget {
  final int max;
  final int initial;
  final int seed;
  final ValueChanged<int> onChanged;

  const _Wheel({
    required this.max,
    required this.initial,
    required this.seed,
    required this.onChanged,
  });

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(initialItem: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final w = r.value(phone: 70.0, tablet: 90.0);
    final h = r.value(phone: 140.0, tablet: 180.0);
    final itemSize = r.value(phone: 44.0, tablet: 56.0);
    final fontSize = r.value(phone: 36.0, tablet: 46.0);

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Wheel
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: itemSize,
            physics: const FixedExtentScrollPhysics(),
            perspective: 0.005,
            diameterRatio: 1.4,
            onSelectedItemChanged: widget.onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.max,
              builder: (ctx, i) => Center(
                child: Text(
                  i.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: fontSize,
                    color: t.palette.pencil,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
          // Üst fade overlay (paper bg → transparent)
          Positioned(
            top: 0, left: 0, right: 0, height: h * 0.32,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      t.palette.paperBg,
                      t.palette.paperBg.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Alt fade overlay
          Positioned(
            bottom: 0, left: 0, right: 0, height: h * 0.32,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      t.palette.paperBg,
                      t.palette.paperBg.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Ortadaki seçili öğeye sketch çerçeve
          Positioned(
            top: (h - itemSize) / 2,
            left: 0, right: 0,
            height: itemSize,
            child: IgnorePointer(
              child: CustomPaint(
                painter: SketchRectPainter(
                  color: t.palette.inkBlue,
                  strokeWidth: 1.8,
                  seed: widget.seed,
                  radius: 6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
