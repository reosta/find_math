import 'package:flutter/material.dart';

import 'package:find_math/core/widgets/icon_asset.dart';

/// Kalem ucunda yazılıyor efekti veren animasyonlu metin.
///
/// İlk mount'ta soldan sağa progresif olarak ortaya çıkar; pencil ikonu
/// metnin yazılan ucunda hareket eder. Animasyon bittiğinde kalem
/// fade-out olur, metin tam görünür olarak kalır.
///
/// Tek seferlik (loop yok). Tema değişimi gibi rebuild'lerde ticker
/// yeniden yaratılmaz — controller initState'te bir kez kurulur.
/// Metin/font değişirse caller `key` ile widget'ı remount etmeli.
class HandwrittenText extends StatefulWidget {
  final String text;
  /// Metin ve kalem rengi.
  final Color color;
  final double fontSize;
  final double pencilSize;
  final Duration duration;
  final Curve curve;
  /// Animation start delay'i (görünür olduktan sonra biraz beklesin diye).
  final Duration startDelay;

  const HandwrittenText({
    super.key,
    required this.text,
    required this.color,
    this.fontSize = 32,
    this.pencilSize = 26,
    this.duration = const Duration(milliseconds: 2800),
    this.curve = Curves.easeInOutCubic,
    this.startDelay = const Duration(milliseconds: 200),
  });

  @override
  State<HandwrittenText> createState() => _HandwrittenTextState();
}

class _HandwrittenTextState extends State<HandwrittenText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    Future.delayed(widget.startDelay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'Caveat',
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      fontSize: widget.fontSize,
      color: widget.color,
      height: 1.0,
    );

    // Metnin tam boyutunu TextPainter ile ölç — clip width ve pencil x için.
    final tp = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final measuredWidth = tp.width;
    final fullHeight = tp.height;
    tp.dispose();

    // Italic Caveat son glyph'i bound'undan sağa taşıyor (italic overhang).
    // Clip alanını fontSize'a göre biraz genişlet ki son karakter kesilmesin.
    final italicOverhang = widget.fontSize * 0.18;
    final fullWidth = measuredWidth + italicOverhang;

    // Kalem yukarıdan biraz çıksın — yazma jesti hissi
    final pencilOverhang = widget.pencilSize * 0.3;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (ctx, _) {
        final progress = widget.curve.transform(_ctrl.value);
        // Kalem ucu pozisyonu — gerçek metin genişliğine göre ilerlesin
        // (italic overhang dahil edilmesin, kalem son glyph'in ucunda dursun).
        final pencilX = measuredWidth * progress;
        // Clip width: progress × fullWidth (overhang dahil) — son frame'de
        // tam metin + italic taşma görünür.
        final clipWidth = (fullWidth * progress + italicOverhang)
            .clamp(0.0, fullWidth);
        // Kalem fade-out: animasyonun son %15'inde
        final pencilOpacity =
            progress < 0.85 ? 1.0 : (1.0 - (progress - 0.85) / 0.15);

        return SizedBox(
          width: fullWidth,
          height: fullHeight + pencilOverhang,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Yazılan kısmı: SizedBox + ClipRect ile soldan sağa progresif aç.
              // ClipRect içinde tam genişlikli text, soldan clipWidth kadarı görünür.
              Positioned(
                left: 0,
                top: pencilOverhang,
                width: clipWidth,
                height: fullHeight,
                child: ClipRect(
                  child: OverflowBox(
                    minWidth: 0,
                    maxWidth: fullWidth,
                    alignment: Alignment.topLeft,
                    child: Text(widget.text, style: style),
                  ),
                ),
              ),
              // Kalem — yazılan ucta hareket eder, eğri tutuş açısı
              if (pencilOpacity > 0)
                Positioned(
                  left: pencilX - widget.pencilSize * 0.15,
                  top: 0,
                  child: Opacity(
                    opacity: pencilOpacity,
                    child: Transform.rotate(
                      angle: -0.55,
                      alignment: Alignment.bottomLeft,
                      child: IconAsset(
                        'pencil',
                        size: widget.pencilSize,
                        color: widget.color,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
