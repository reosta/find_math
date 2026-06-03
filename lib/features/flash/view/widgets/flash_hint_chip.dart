import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/ads_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/flash/model/flash_state.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// İpucu chip — answering fazında ekran altında, choices'ın üstünde görünür.
/// 3 farklı state:
///   - `hintsRemaining > 0`: "ipucu (N)" aktif, sketch inkBlue
///   - `hintsRemaining == 0 && rewarded ready`: "reklam izle, ipucu" aktif,
///     ads_play ikonu + inkAmber
///   - `hintsRemaining == 0 && no ad`: chip disabled gri, tıklanamaz
class FlashHintChip extends ConsumerWidget {
  final FlashState state;
  final VoidCallback onUseHint;
  const FlashHintChip({
    super.key,
    required this.state,
    required this.onUseHint,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final adsCtl = ref.read(adsControllerProvider);
    final adReady = adsCtl.isRewardedReady;
    final hasHints = state.hintsRemaining > 0;
    final canUse = hasHints || adReady;

    final label = hasHints
        ? '${l.flashHintChipLabel} (${state.hintsRemaining})'
        : l.flashHintAdChipLabel;
    final color = !canUse
        ? t.palette.pencilFaded
        : hasHints
            ? t.palette.inkBlue
            : t.palette.inkAmber;
    final iconName = hasHints ? null : 'ads_play';

    return Padding(
      // Telefon dikey'de dikey yığın sıkışıyor — chip'in dikey paddingi
      // burada minimuma çekildi (4px), tablet'te biraz nefes var (8px).
      padding: EdgeInsets.symmetric(
          vertical: r.value(phone: 4.0, tablet: 8.0)),
      child: Center(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: canUse ? onUseHint : null,
          child: SizedBox(
            height: r.value(phone: 42.0, tablet: 50.0),
            child: CustomPaint(
              painter: SketchRectPainter(
                color: color,
                strokeWidth: 2.0,
                seed: 945,
                radius: 7,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: r.scale(16)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (iconName != null) ...[
                      IconAsset(iconName,
                          size: r.value(phone: 20.0, tablet: 24.0),
                          color: color),
                      SizedBox(width: r.scale(8)),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.value(phone: 20.0, tablet: 24.0),
                        color: color,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
