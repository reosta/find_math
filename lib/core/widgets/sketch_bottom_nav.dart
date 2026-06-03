import 'package:flutter/material.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';

/// Sketch-styled bottom navigation. 4 sekme, hepsi `IconAsset` + Caveat etiket.
/// Üstte SketchLine separator. Aktif sekme `inkBlue` rengi + alt çizgi.
/// Kilitli sekmeler `lock` ikonu ile soluk gösterilir, tıklamaya tepki vermez.
class SketchBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<SketchNavItem> items;

  const SketchBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final height = r.value(
      phone: 82.0,
      phoneLandscape: 70.0,
      tablet: 88.0,
      tabletLandscape: 80.0,
    );

    return SafeArea(
      top: false,
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned(
              top: 0, left: 0, right: 0, height: 8,
              child: CustomPaint(
                painter: SketchLinePainter(
                  color: t.palette.pencil, strokeWidth: 1.8, seed: 91),
              ),
            ),
            Positioned.fill(
              top: 6,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.value(phone: 12.0, tablet: 24.0),
                  vertical: r.value(phone: 6.0, tablet: 10.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (i) {
                    final item = items[i];
                    return Expanded(
                      child: _NavTab(
                        item: item,
                        active: i == currentIndex,
                        seed: 92 + i,
                        onTap: item.locked ? null : () => onTap(i),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SketchNavItem {
  final String icon;
  final String label;
  final bool locked;
  /// Locked durumda lock ikonunun ALTINDA gösterilen küçük etiket.
  /// Genelde "300 ★" gibi unlock eşiği. null ise hiç gösterilmez.
  final String? lockHintLabel;
  const SketchNavItem({
    required this.icon,
    required this.label,
    this.locked = false,
    this.lockHintLabel,
  });
}

class _NavTab extends StatelessWidget {
  final SketchNavItem item;
  final bool active;
  final int seed;
  final VoidCallback? onTap;
  const _NavTab({
    required this.item,
    required this.active,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final isLocked = item.locked;
    final color = isLocked
        ? t.palette.pencilFaded
        : (active ? t.palette.inkBlue : t.palette.pencilFaded);
    final iconName = isLocked ? 'lock' : item.icon;
    final iconSize = r.value(phone: 32.0, tablet: 42.0);
    final labelSize = r.value(phone: 22.0, tablet: 25.0);
    final hintSize = r.value(phone: 21.0, tablet: 24.0);
    final underlineW = r.value(phone: 42.0, tablet: 60.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconAsset(iconName, size: iconSize, color: color),
          const SizedBox(height: 2),
          if (isLocked)
            // Locked: title YERİNE küçük unlock hint'i ("300 ★")
            Text(
              item.lockHintLabel ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'ArchitectsDaughter',
                fontSize: hintSize,
                color: color,
                height: 1.0,
              ),
            )
          else
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                fontSize: labelSize,
                color: color,
                height: 1.0,
              ),
            ),
          SizedBox(
            width: underlineW,
            height: 6,
            child: (active && !isLocked)
                ? CustomPaint(
                    painter: SketchLinePainter(
                      color: t.palette.inkBlue,
                      strokeWidth: 2,
                      seed: seed,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
