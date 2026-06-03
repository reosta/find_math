import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/doodle.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/collection/model/collection_entry.dart';
import 'package:find_math/features/collection/view/widgets/rarity_helpers.dart';
import 'package:find_math/features/game/model/puzzle.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Koleksiyon ızgarasındaki tek puzzle kartı.
/// 4 sayı (üstte) + hedef (ortada büyük) + nadirlik yıldızları & etiket (altta).
/// Tıklanınca [onTap] çağrılır (popup açmak için).
class PuzzleCard extends StatelessWidget {
  final CollectionEntry entry;
  final int seed;
  final VoidCallback onTap;

  const PuzzleCard({
    super.key,
    required this.entry,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final rarity = entry.rarity;
    final color = rarityColor(t.palette, rarity);
    final isEpic = rarity == PuzzleRarity.epic;

    final numberFont = r.value(phone: 16.0, tablet: 22.0);
    final targetFont = r.value(phone: 30.0, tablet: 42.0);
    final labelFont = r.value(phone: 12.0, tablet: 16.0);
    final starSize = r.value(phone: 14.0, tablet: 18.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CustomPaint(
        painter: SketchRectPainter(
          color: color,
          strokeWidth: isEpic ? 2.6 : 2.0,
          seed: seed,
          doubleStroke: isEpic,
          radius: 8,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.scale(10),
            vertical: r.scale(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Üst: 4 sayı
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < entry.numbers.length; i++) ...[
                      Text(
                        '${entry.numbers[i]}',
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: numberFont,
                          color: t.palette.pencil.withOpacity(0.7),
                          height: 1.0,
                        ),
                      ),
                      if (i < entry.numbers.length - 1)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: r.scale(4)),
                          child: Text(
                            '·',
                            style: TextStyle(
                              fontFamily: 'Caveat',
                              fontSize: numberFont,
                              color: color.withOpacity(0.5),
                              height: 1.0,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              // Orta: = target
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '=',
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: targetFont * 0.7,
                        color: color.withOpacity(0.5),
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: r.scale(4)),
                    Text(
                      '${entry.target}',
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: targetFont,
                        color: t.palette.pencil,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              // Alt: yıldızlar + nadirlik etiketi
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < rarityStarCount(rarity); i++) ...[
                    DoodleStar(size: starSize, color: color),
                    if (i < rarityStarCount(rarity) - 1) const SizedBox(width: 2),
                  ],
                  SizedBox(width: r.scale(6)),
                  Text(
                    rarityLabel(l, rarity),
                    style: TextStyle(
                      fontFamily: 'ArchitectsDaughter',
                      fontSize: labelFont,
                      color: color,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
