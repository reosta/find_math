import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';

/// Sketch tasarımına uygun inline loading göstergesi — Material
/// CircularProgressIndicator yerine. Dönüyor + dalgalanan üç nokta + opsiyonel
/// label. Kareli kağıt + karakalem hissini bozmaz.
///
/// Kullanım:
///   const SketchLoading()                       // sadece dönen kalem
///   SketchLoading(label: 'bağlanıyor')          // kalem + label + ...
///   SketchLoading(label: '...', color: ...)     // özel renk
class SketchLoading extends StatefulWidget {
  /// Yanında gösterilecek metin (opsiyonel). null → sadece ikon.
  final String? label;
  /// Renk; null → pencil (default).
  final Color? color;
  /// Kalem ikonu boyutu (label fontSize ile uyumlu).
  final double? iconSize;
  /// Label font size.
  final double? fontSize;

  const SketchLoading({
    super.key,
    this.label,
    this.color,
    this.iconSize,
    this.fontSize,
  });

  @override
  State<SketchLoading> createState() => _SketchLoadingState();
}

class _SketchLoadingState extends State<SketchLoading>
    with TickerProviderStateMixin {
  late final AnimationController _rotateCtrl;
  late final AnimationController _dotsCtrl;

  @override
  void initState() {
    super.initState();
    // Kalem rotasyonu — 1.2 sn full turn, sürekli döner
    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    // Üç nokta — 0.9 sn döngü
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = widget.color ?? t.palette.pencil;
    final double iconSz =
        widget.iconSize ?? r.value(phone: 24.0, tablet: 30.0);
    final double fontSz = widget.fontSize ?? r.scale(18);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _rotateCtrl,
          builder: (_, child) => Transform.rotate(
            angle: _rotateCtrl.value * 6.28318, // 2π
            child: child,
          ),
          child: IconAsset('pencil', size: iconSz, color: color),
        ),
        if (widget.label != null) ...[
          SizedBox(width: r.scale(10)),
          Text(
            widget.label!,
            style: TextStyle(
              fontFamily: 'Caveat',
              fontWeight: FontWeight.w700,
              fontSize: fontSz,
              color: color,
              height: 1.0,
            ),
          ),
          // Üç nokta — yumuşak step animasyonu (0,1,2,3 → 0)
          AnimatedBuilder(
            animation: _dotsCtrl,
            builder: (_, __) {
              final step = (_dotsCtrl.value * 4).floor().clamp(0, 3);
              final dots = '.' * step;
              return SizedBox(
                width: r.scale(16),
                child: Text(
                  dots,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: fontSz,
                    color: color,
                    height: 1.0,
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
