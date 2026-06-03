import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/doodle.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/features/collection/model/collection_entry.dart';
import 'package:find_math/features/collection/view/widgets/rarity_helpers.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Tek puzzle'ın detay popup'ı: 4 sayı + hedef + örnek çözüm + meta.
Future<void> showPuzzleDetail(BuildContext context, CollectionEntry entry) {
  return SketchPopup.show<void>(
    context,
    title: '${entry.numbers.join(" · ")}  =  ${entry.target}',
    seed: 830,
    builder: (ctx) => _PuzzleDetailBody(entry: entry),
  );
}

class _PuzzleDetailBody extends StatelessWidget {
  final CollectionEntry entry;
  const _PuzzleDetailBody({required this.entry});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final rarity = entry.rarity;
    final color = rarityColor(t.palette, rarity);
    final dateStr = _formatDate(context, entry.solvedAt);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.scale(8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Yıldızlar + nadirlik etiketi
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < rarityStarCount(rarity); i++) ...[
                DoodleStar(size: r.scale(20), color: color),
                if (i < rarityStarCount(rarity) - 1) const SizedBox(width: 4),
              ],
              SizedBox(width: r.scale(8)),
              Text(
                rarityLabel(l, rarity).toUpperCase(),
                style: TextStyle(
                  fontFamily: 'ArchitectsDaughter',
                  fontSize: r.scale(15),
                  letterSpacing: 1.5,
                  color: color,
                  height: 1.0,
                ),
              ),
            ],
          ),
          SizedBox(height: r.scale(16)),
          // Örnek çözüm kutusu
          Padding(
            padding: EdgeInsets.symmetric(vertical: r.scale(4)),
            child: Text(
              l.collectionDetailExample,
              style: TextStyle(
                fontFamily: 'ArchitectsDaughter',
                fontSize: r.scale(15),
                color: t.palette.pencil.withOpacity(0.7),
                height: 1.0,
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: CustomPaint(
              painter: SketchRectPainter(
                color: t.palette.pencil,
                strokeWidth: 1.6,
                seed: 831,
                radius: 6,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.scale(14),
                  vertical: r.scale(14),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${entry.exampleSolution} = ${entry.target}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(28),
                        color: t.palette.inkBlue,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: r.scale(16)),
          // Meta
          Text(
            l.collectionDetailSolutions(entry.solutionCount),
            style: TextStyle(
              fontFamily: 'Kalam',
              fontSize: r.scale(16),
              color: t.palette.pencil,
              height: 1.2,
            ),
          ),
          SizedBox(height: r.scale(4)),
          Text(
            l.collectionDetailSolvedAt(dateStr),
            style: TextStyle(
              fontFamily: 'Kalam',
              fontSize: r.scale(15),
              color: t.palette.pencil.withOpacity(0.7),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat.yMMMd(locale).format(date);
    } catch (_) {
      return DateFormat.yMMMd().format(date);
    }
  }
}
