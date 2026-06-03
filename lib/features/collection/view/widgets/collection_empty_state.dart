import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Koleksiyon henüz boşken gösterilen motivasyon kartı.
/// Sketch çerçeve + büyük pencil ikonu + 2 satır yazı.
class CollectionEmptyState extends StatelessWidget {
  const CollectionEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);

    return Center(
      child: SizedBox(
        width: r.value(phone: 280.0, tablet: 380.0),
        child: CustomPaint(
          painter: SketchRectPainter(
            color: t.palette.pencilFaded,
            strokeWidth: 2,
            seed: 820,
            radius: 10,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.scale(20),
              vertical: r.scale(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconAsset(
                  'pencil',
                  size: r.value(phone: 64.0, tablet: 88.0),
                  color: t.palette.pencilFaded,
                ),
                SizedBox(height: r.scale(20)),
                Text(
                  l.collectionEmptyTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: r.value(phone: 24.0, tablet: 30.0),
                    color: t.palette.pencil,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: r.scale(8)),
                Text(
                  l.collectionEmptyHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Kalam',
                    fontSize: r.value(phone: 16.0, tablet: 20.0),
                    color: t.palette.pencil.withOpacity(0.6),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
