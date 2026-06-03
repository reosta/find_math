import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';

/// Privacy / Terms / About için ortak çerçeve. Üstte geri ok + başlık,
/// altta uzun metin (Kalam font) için kayan alan. PaperPage standalone
/// ekran olduğu için burada sağlanır (shell dışı).
///
/// İçerik iki şekilde verilebilir:
/// - `content`: senkron string (örn. ARB'den okunan About metni).
/// - `contentLoader`: async fetch (örn. Privacy/Terms asset'ten okuma).
///   Yüklenirken üç nokta gösterilir.
///
/// İkisinden biri verilmeli; ikisi birden verilirse `contentLoader` öncelikli.
class LegalDocumentLayout extends ConsumerWidget {
  final String title;
  final int titleSeed;
  final String? content;
  final Future<String> Function()? contentLoader;

  const LegalDocumentLayout({
    super.key,
    required this.title,
    required this.titleSeed,
    this.content,
    this.contentLoader,
  }) : assert(content != null || contentLoader != null,
            'content veya contentLoader verilmeli');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final settings = ref.read(settingsViewModelProvider);

    return PaperPage(
      withMargin: true,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst bar: geri + başlık
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.marginX + 14, r.scale(8), r.scale(16), r.scale(8)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (settings.hapticEnabled) HapticFeedback.lightImpact();
                      context.pop();
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.scale(4), vertical: r.scale(6)),
                      child: Text(
                        '‹',
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: r.scale(46),
                          color: t.palette.pencil,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: r.scale(10)),
                  Expanded(
                    child: Transform.rotate(
                      angle: -0.018,
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: r.value(phone: 36.0, tablet: 52.0),
                          color: t.palette.pencil,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: r.value(phone: 220.0, tablet: 320.0),
              height: 8,
              child: Padding(
                padding: EdgeInsets.only(left: r.marginX + 14),
                child: CustomPaint(
                  painter: SketchLinePainter(
                    color: t.palette.pencil, strokeWidth: 2.5, seed: titleSeed),
                ),
              ),
            ),
            SizedBox(height: r.scale(12)),
            // İçerik
            Expanded(
              child: _LegalBody(
                content: content,
                contentLoader: contentLoader,
                r: r,
                pencil: t.palette.pencil,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalBody extends StatelessWidget {
  final String? content;
  final Future<String> Function()? contentLoader;
  final Responsive r;
  final Color pencil;
  const _LegalBody({
    required this.content,
    required this.contentLoader,
    required this.r,
    required this.pencil,
  });

  @override
  Widget build(BuildContext context) {
    if (contentLoader != null) {
      return FutureBuilder<String>(
        future: contentLoader!(),
        builder: (context, snap) {
          final body = snap.connectionState == ConnectionState.done
              ? (snap.data ?? '')
              : '...';
          return _scroll(body);
        },
      );
    }
    return _scroll(content ?? '');
  }

  Widget _scroll(String body) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        r.marginX + 14, r.scale(8), r.scale(20), r.scale(20)),
      child: Text(
        body,
        style: TextStyle(
          fontFamily: 'Kalam',
          fontSize: r.scale(17),
          color: pencil,
          height: 1.6,
        ),
      ),
    );
  }
}
