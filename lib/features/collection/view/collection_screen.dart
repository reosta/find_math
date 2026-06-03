import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/collection/view/widgets/collection_empty_state.dart';
import 'package:find_math/features/collection/view/widgets/collection_filter_chips.dart';
import 'package:find_math/features/collection/view/widgets/puzzle_card.dart';
import 'package:find_math/features/collection/view/widgets/puzzle_detail_popup.dart';
import 'package:find_math/features/collection/viewmodel/collection_view_model.dart';
import 'package:find_math/features/game/model/puzzle.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/haptic_service.dart';

/// Koleksiyon sekmesi:
///   Başlık + sketch underline
///   Toplam sayı (büyük caveat)
///   Nadirlik filtre çipleri (yatay scroll)
///   Grid (responsive crossAxisCount) ya da empty state
///   Tap card → detay popup
class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key});

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  PuzzleRarity? _filter; // null = tümü

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(collectionViewModelProvider);

    final filtered = _filter == null
        ? state.entries
        : state.entries.where((e) => e.rarity == _filter).toList();
    // Yeni → eski sıralama
    final sorted = [...filtered]
      ..sort((a, b) => b.solvedAt.compareTo(a.solvedAt));

    final crossAxisCount = r.value(
      phone: 2, phoneLandscape: 3, tablet: 3, tabletLandscape: 4);
    final cardAspect = r.value(
      phone: 1.0, phoneLandscape: 1.1, tablet: 1.0, tabletLandscape: 1.1);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(r.marginX + 14, 16, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık + sketch underline (mevcut tasarımdan)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Transform.rotate(
                  angle: -0.018,
                  child: Text(
                    l.navCollection,
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: r.value(phone: 52.0, tablet: 72.0),
                      color: t.palette.pencil,
                      height: 1.0,
                    ),
                  ),
                ),
                SizedBox(width: r.scale(14)),
                if (state.entries.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(bottom: r.scale(8)),
                    child: Text(
                      l.collectionTotalSolved(state.entries.length),
                      style: TextStyle(
                        fontFamily: 'ArchitectsDaughter',
                        fontSize: r.scale(16),
                        color: t.palette.pencil.withOpacity(0.7),
                        height: 1.0,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: r.value(phone: 220.0, tablet: 320.0),
              height: 8,
              child: CustomPaint(
                painter: SketchLinePainter(
                  color: t.palette.pencil, strokeWidth: 2.5, seed: 101),
              ),
            ),
            SizedBox(height: r.scale(16)),
            // Filter chips (boş değilse göster)
            if (state.entries.isNotEmpty) ...[
              CollectionFilterChips(
                selected: _filter,
                onChanged: (rarity) => setState(() => _filter = rarity),
              ),
              SizedBox(height: r.scale(12)),
            ],
            // İçerik
            Expanded(
              child: state.entries.isEmpty
                  ? const CollectionEmptyState()
                  : sorted.isEmpty
                      ? Center(
                          child: Text(
                            '— ${l.collectionFilterAll}: 0 —',
                            style: TextStyle(
                              fontFamily: 'ShadowsIntoLight',
                              fontSize: r.scale(20),
                              color: t.palette.pencilFaded,
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.only(bottom: r.scale(8)),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: r.scale(12),
                            crossAxisSpacing: r.scale(12),
                            childAspectRatio: cardAspect,
                          ),
                          itemCount: sorted.length,
                          itemBuilder: (ctx, i) {
                            final entry = sorted[i];
                            return PuzzleCard(
                              entry: entry,
                              seed: 850 + i,
                              onTap: () {
                                ref.read(settingsViewModelProvider).light();
                                showPuzzleDetail(context, entry);
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
