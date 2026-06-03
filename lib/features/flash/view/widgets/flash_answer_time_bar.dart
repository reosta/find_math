import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/flash/model/flash_state.dart';

/// Cevap süre limiti — answering fazında '= ?' altında ince linear bar.
/// Soldan sağa azalır, son 2 sn'de kırmızıya döner. Bitince ViewModel
/// otomatik yanlış cevap submit eder.
///
/// Önceki implementasyon `Ticker` + `setState`'le her frame widget tree'yi
/// rebuild ediyordu. Yeni implementasyon `AnimationController` + tek bir
/// `AnimatedBuilder` ile paint'i bir `RepaintBoundary` içine hapseder —
/// üst widget'lar rebuild olmaz, sadece bar bölgesi her frame repaint olur.
class FlashAnswerTimeBar extends StatefulWidget {
  final FlashState state;
  const FlashAnswerTimeBar({super.key, required this.state});

  @override
  State<FlashAnswerTimeBar> createState() => _FlashAnswerTimeBarState();
}

class _FlashAnswerTimeBarState extends State<FlashAnswerTimeBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  /// Controller'ın bu çalıştırmada kullanacağı duration (ms). Pause sonrası
  /// resume veya hint replay durumunda farklı olur — `answerTimeMs` değil,
  /// `remaining` ile başlatılır ki bar gerçek hızda dolsun.
  int _activeDurationMs = 1;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this);
    _restart();
  }

  @override
  void didUpdateWidget(FlashAnswerTimeBar old) {
    super.didUpdateWidget(old);
    // answerStartedAtMs (yeni tur veya hint replay) veya answerTimeMs (stage
    // değişimi) güncellendiyse controller'ı yeniden başlat.
    if (old.state.answerStartedAtMs != widget.state.answerStartedAtMs ||
        old.state.answerTimeMs != widget.state.answerTimeMs) {
      _restart();
    }
  }

  void _restart() {
    final s = widget.state;
    final start = s.answerStartedAtMs;
    if (start == null) {
      // Henüz answering'e geçilmedi — controller'ı durdur, dolu bar göster.
      _ctrl.stop();
      _ctrl.value = 0;
      _activeDurationMs = s.answerTimeMs;
      return;
    }
    final elapsed = DateTime.now().millisecondsSinceEpoch - start;
    final remainingMs = (s.answerTimeMs - elapsed).clamp(0, s.answerTimeMs);
    _activeDurationMs = remainingMs > 0 ? remainingMs : 1;
    _ctrl
      ..stop()
      ..duration = Duration(milliseconds: _activeDurationMs)
      ..value = 0
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: r.scale(40),
            // Telefon dikey'de dikey paddingi sıkıştır (alt yığın #15).
            vertical: r.value(phone: 4.0, tablet: 10.0)),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, _) {
            final remainingMs =
                ((1 - _ctrl.value) * _activeDurationMs).round();
            final progress =
                (remainingMs / widget.state.answerTimeMs).clamp(0.0, 1.0);
            final sec = (remainingMs / 1000).ceil();
            final isLow = sec <= 2;
            final color = isLow ? t.palette.inkRed : t.palette.inkBlue;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween(begin: 0.7, end: 1.0).animate(
                      CurvedAnimation(
                          parent: anim, curve: Curves.easeOutBack),
                    ),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Text(
                    '$sec',
                    key: ValueKey(sec),
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: r.value(phone: 26.0, tablet: 34.0),
                      color: color,
                      height: 1.0,
                    ),
                  ),
                ),
                SizedBox(height: r.scale(6)),
                LayoutBuilder(builder: (ctx, c) {
                  final width = c.maxWidth;
                  return SizedBox(
                    width: width,
                    height: r.value(phone: 12.0, tablet: 16.0),
                    child: Stack(
                      children: [
                        CustomPaint(
                          size:
                              Size(width, r.value(phone: 12.0, tablet: 16.0)),
                          painter: SketchRectPainter(
                            color: t.palette.pencil,
                            strokeWidth: 1.5,
                            seed: 970,
                            radius: 3,
                          ),
                        ),
                        Positioned(
                          left: 3,
                          top: 3,
                          height: r.value(phone: 6.0, tablet: 10.0),
                          width: ((width - 6) * progress).clamp(0.0, width - 6),
                          child: ClipRect(
                            child: CustomPaint(
                              size: Size(width, 6),
                              painter: SketchHatchPainter(
                                color: color,
                                spacing: 3,
                                angle: -30,
                                opacity: 0.9,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
