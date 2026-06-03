import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/collection/view/widgets/rarity_helpers.dart';
import 'package:find_math/features/collection/viewmodel/collection_view_model.dart';
import 'package:find_math/features/game/model/puzzle.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Yatay scroll edilebilir nadirlik filtre çipleri.
///   [tümü 12] [efsane 1] [nadir 3] [az bulunur 4] [sıradan 4]
/// `selected == null` → tümü; aksi halde seçili rarity.
class CollectionFilterChips extends ConsumerWidget {
  final PuzzleRarity? selected;
  final ValueChanged<PuzzleRarity?> onChanged;

  const CollectionFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(collectionViewModelProvider);
    final settings = ref.read(settingsViewModelProvider);

    final all = state.entries.length;
    final byRarity = <PuzzleRarity, int>{};
    for (final e in state.entries) {
      byRarity[e.rarity] = (byRarity[e.rarity] ?? 0) + 1;
    }

    final chips = <_ChipData>[
      _ChipData(label: l.collectionFilterAll, count: all, color: t.palette.pencil, rarity: null, seed: 800),
      _ChipData(label: rarityLabel(l, PuzzleRarity.epic), count: byRarity[PuzzleRarity.epic] ?? 0, color: rarityColor(t.palette, PuzzleRarity.epic), rarity: PuzzleRarity.epic, seed: 801),
      _ChipData(label: rarityLabel(l, PuzzleRarity.rare), count: byRarity[PuzzleRarity.rare] ?? 0, color: rarityColor(t.palette, PuzzleRarity.rare), rarity: PuzzleRarity.rare, seed: 802),
      _ChipData(label: rarityLabel(l, PuzzleRarity.uncommon), count: byRarity[PuzzleRarity.uncommon] ?? 0, color: rarityColor(t.palette, PuzzleRarity.uncommon), rarity: PuzzleRarity.uncommon, seed: 803),
      _ChipData(label: rarityLabel(l, PuzzleRarity.common), count: byRarity[PuzzleRarity.common] ?? 0, color: rarityColor(t.palette, PuzzleRarity.common), rarity: PuzzleRarity.common, seed: 804),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in chips) ...[
            _Chip(
              data: c,
              active: selected == c.rarity,
              onTap: () {
                if (settings.hapticEnabled) HapticFeedback.selectionClick();
                onChanged(c.rarity);
              },
            ),
            SizedBox(width: r.scale(8)),
          ],
        ],
      ),
    );
  }
}

class _ChipData {
  final String label;
  final int count;
  final Color color;
  final PuzzleRarity? rarity;
  final int seed;
  const _ChipData({
    required this.label,
    required this.count,
    required this.color,
    required this.rarity,
    required this.seed,
  });
}

class _Chip extends StatelessWidget {
  final _ChipData data;
  final bool active;
  final VoidCallback onTap;

  const _Chip({required this.data, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final h = r.value(phone: 32.0, tablet: 40.0);
    final fontSize = r.value(phone: 16.0, tablet: 20.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: h,
        child: CustomPaint(
          painter: SketchRectPainter(
            color: data.color,
            strokeWidth: active ? 2.6 : 1.6,
            seed: data.seed,
            doubleStroke: active,
            radius: 6,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: r.scale(12)),
            child: Center(
              child: Text(
                '${data.label} ${data.count}',
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  fontSize: fontSize,
                  color: data.color,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
