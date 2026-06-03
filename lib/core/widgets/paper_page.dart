import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/responsive.dart';

class PaperPage extends StatelessWidget {
  final Widget child;
  final bool withMargin;
  final bool doodles;
  /// Arka plana serpiştirilecek matematik sembolü adedi.
  /// `null` => cihaza göre otomatik (telefon 8, tablet 13)
  final int? doodleCount;

  /// `true` (default): tam ekran modu — Scaffold + Stack.expand + child
  /// Positioned.fill ile genişler. Splash, MainMenu, Game gibi tam-ekran
  /// kullanımlar için.
  ///
  /// `false`: content-driven mod — Scaffold yok, Stack.loose, child
  /// Stack'i kendi boyutuna göre belirler. SketchPopup veya kart gibi
  /// kendi boyutunu kendi belirleyen contexler için.
  final bool expand;

  const PaperPage({
    super.key,
    required this.child,
    this.withMargin = false,
    this.doodles = true,
    this.doodleCount,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final gridSize = r.isPhone ? 22.0 : 28.0;
    final count = doodleCount ?? (r.isPhone ? 8 : 13);

    final body = Container(
      color: t.palette.paperBg,
      child: Stack(
        fit: expand ? StackFit.expand : StackFit.loose,
        children: [
          // Grid — her iki modda da Positioned.fill ile çalışır.
          // expand=true => Stack ekranı doldurur, grid de doldurur.
          // expand=false => Stack child boyutuna küçülür, grid o boyutu doldurur.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _GridPainter(
                  color: t.palette.gridLine, gridSize: gridSize,
                  strongColor: t.palette.marginRed.withOpacity(0.10))),
            ),
          ),
          // Vinyet — kağıt köşelerine sıcak gölge
          /*Positioned.fill(child: IgnorePointer(child: Container(decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: t.isDark
                  ? [Colors.transparent, Colors.black.withOpacity(0.42)]
                  : [Colors.transparent, const Color(0x33785A32)],
              stops: const [0.55, 1.0,1.2],
            ),
          )))),*/
          // Margin çizgisi — kırmızı dikey
          if (withMargin) Positioned(left: r.marginX, top: 0, bottom: 0, width: 1.5,
              child: Container(color: t.palette.marginRed)),
          // Doodle'lar — her ekranda
          if (doodles) Positioned.fill(child: IgnorePointer(child: CustomPaint(
            painter: _MathDoodlesPainter(
              color: t.palette.pencilFaded,
              inkRed: t.palette.inkRed,
              inkBlue: t.palette.inkBlue,
              inkGreen: t.palette.inkGreen,
              inkAmber: t.palette.inkAmber,
              count: count,
              seed:12
            ),
          ))),
          // Child: expand modunda Positioned.fill ile genişler;
          // loose modda non-positioned olarak Stack'i boyutlandırır.
          if (expand) Positioned.fill(child: child) else child,
        ],
      ),
    );

    return expand ? Scaffold(body: body) : body;
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  final Color strongColor;
  final double gridSize;
  _GridPainter({required this.color, required this.strongColor, required this.gridSize});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = 1;
    final pStrong = Paint()..color = strongColor..strokeWidth = 1;
    int i = 0;
    for (double x = gridSize; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), (i++ % 5 == 0) ? pStrong : p);
    }
    i = 0;
    for (double y = gridSize; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), (i++ % 5 == 0) ? pStrong : p);
    }
  }
  @override bool shouldRepaint(_GridPainter old) =>
      old.color != color || old.gridSize != gridSize || old.strongColor != strongColor;
}

/// Sayfaya rastgele dağıtılmış matematik sembolleri / denklemler.
class _MathDoodlesPainter extends CustomPainter {
  final Color color;
  final Color inkRed, inkBlue, inkGreen, inkAmber;
  final int count;
  final int seed;
  _MathDoodlesPainter({
    required this.color, required this.inkRed, required this.inkBlue,
    required this.inkGreen, required this.inkAmber,
    required this.count, required this.seed,
  });

  static const _items = [
    '7×8=56', '12+9', '∑', 'π', 'π≈3.14', 'x²+y²', '√2', '∞',
    '+', '−', '×', '÷', '=', 'a²+b²=c²', '½', 'sin θ', 'cos α',
    '6+7=13', '9×4', '3.14', '2ⁿ', 'log', 'Σ', '%', '?',
    '15-8', '4!', 'e^x', 'tan β', '∂', '24÷6',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed);
    final fonts = ['ShadowsIntoLight', 'Caveat', 'ArchitectsDaughter'];
    final palette = [color, color, color, color,                 // çoğu silik kalem
      inkRed.withOpacity(0.28), inkBlue.withOpacity(0.30),
      inkGreen.withOpacity(0.28), inkAmber.withOpacity(0.30)];

    for (int i = 0; i < count; i++) {
      final text = _items[rng.nextInt(_items.length)];
      final fontSize = 14 + rng.nextDouble() * 22;     // 14–36
      final angle = (rng.nextDouble() - 0.5) * 0.5;     // -0.25 .. 0.25 rad
      final x = rng.nextDouble() * (size.width - 40) + 8;
      final y = rng.nextDouble() * (size.height - 40) + 8;
      final col = palette[rng.nextInt(palette.length)];
      final font = fonts[rng.nextInt(fonts.length)];

      final tp = TextPainter(
        text: TextSpan(text: text, style: TextStyle(
          fontFamily: font, fontSize: fontSize, color: col,
          fontWeight: rng.nextBool() ? FontWeight.w400 : FontWeight.w700,
        )),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MathDoodlesPainter old) =>
      old.color != color || old.count != count || old.seed != seed;
}
