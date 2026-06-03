import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';

/// Sketch-styled generic popup. Tasarım sistemine uyumlu modal:
/// - Kareli kağıt arka plan (`PaperPage(expand: false, doodles: false)` —
///   content-driven mod, popup boyutuna göre küçülür).
/// - Karakalem `doubleStroke` çerçeve
/// - Üstte eğik başlık + sketch underline + close X
/// - Açılışta scale + fade animasyonu (~220ms)
/// - Barrier'a tıklayınca veya X'e basınca kapanır
/// - İçerik uzun ise otomatik scroll
///
/// Kullanım:
/// ```dart
/// final selected = await SketchPopup.show<Locale>(
///   context,
///   title: 'dil',
///   seed: 600,
///   builder: (ctx) => MyContent(...),
/// );
/// ```
class SketchPopup extends StatelessWidget {
  final String title;
  final Widget child;
  final int seed;
  final double? maxWidth;

  const SketchPopup({
    super.key,
    required this.title,
    required this.child,
    required this.seed,
    this.maxWidth,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget Function(BuildContext) builder,
    required int seed,
    double? maxWidth,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      barrierDismissible: true,
      barrierLabel: 'dismiss',
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, __) => SketchPopup(
        title: title,
        seed: seed,
        maxWidth: maxWidth,
        child: builder(ctx),
      ),
      transitionBuilder: (_, anim, __, child) {
        final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final double w = maxWidth ??
        r.value<double>(
          phone: 320.0,
          phoneLandscape: 360.0,
          tablet: 460.0,
          tabletLandscape: 480.0,
        );
    final maxH = MediaQuery.of(context).size.height * 0.78;

    return SafeArea(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: w, maxHeight: maxH),
            child: SizedBox(
              width: w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: PaperPage(
                  expand: false,
                  doodles: false,
                  child: Stack(
                    children: [
                      // Karakalem çerçeve (kağıdın üzerinde)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: SketchRectPainter(
                              color: t.palette.pencil,
                              strokeWidth: 2.5,
                              seed: seed,
                              doubleStroke: true,
                              radius: 10,
                            ),
                          ),
                        ),
                      ),
                      // İçerik (Stack'i bu boyutlandırır, mainAxisSize.min)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          r.scale(20), r.scale(16), r.scale(16), r.scale(16)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Başlık + close
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Transform.rotate(
                                    angle: -0.018,
                                    child: Text(
                                      title,
                                      style: TextStyle(
                                        fontFamily: 'Caveat',
                                        fontWeight: FontWeight.w700,
                                        fontSize: r.scale(34),
                                        color: t.palette.pencil,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => Navigator.of(context).pop(),
                                  child: Padding(
                                    padding: EdgeInsets.all(r.scale(6)),
                                    child: IconAsset('close', size: r.scale(22)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 6,
                              child: CustomPaint(
                                painter: SketchLinePainter(
                                  color: t.palette.pencil,
                                  strokeWidth: 2,
                                  seed: seed + 1,
                                ),
                              ),
                            ),
                            SizedBox(height: r.scale(10)),
                            // Body
                            Flexible(
                              child: SingleChildScrollView(child: child),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
