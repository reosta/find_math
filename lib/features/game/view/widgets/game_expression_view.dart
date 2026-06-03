import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/game/model/expression_token.dart';
import 'package:find_math/features/game/viewmodel/game_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Kullanıcının kurduğu ifadeyi gösterir. Canlı sonuç **gösterilmez** —
/// kullanıcı kafadan hesaplayarak doğru olup olmadığını kendi keşfeder.
/// Hint açılmışsa expression'ın ÜSTÜNDE ayrı bir sketch banner görünür
/// (inkBlue, "İPUCU" etiketi + büyük Caveat italic metin).
class GameExpressionView extends ConsumerWidget {
  const GameExpressionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameViewModelProvider);
    final vm = ref.read(gameViewModelProvider.notifier);

    final tokens = state.tokens;
    final hasTokens = tokens.isNotEmpty;
    final hint = state.hintRevealLength > 0
        ? state.current.exampleSolution
            .substring(0, state.hintRevealLength.clamp(0, state.current.exampleSolution.length))
        : '';
    // Live result: hint açıldığında etkin. Yalnızca tokens varken ve
    // ifade syntax-valid olduğunda gösterilir (null ise gizli).
    final liveResult = state.liveResultEnabled && hasTokens
        ? vm.currentExpressionValue
        : null;

    final boxH = r.value(phone: 78.0, phoneLandscape: 64.0, tablet: 100.0, tabletLandscape: 110.0);
    final exprSize = r.value(phone: 26.0, phoneLandscape: 22.0, tablet: 34.0, tabletLandscape: 38.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Hint banner — sadece hint varsa, AnimatedSwitcher ile fade-in
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) => SizeTransition(
            sizeFactor: anim,
            axisAlignment: -1,
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: hint.isEmpty
              ? const SizedBox.shrink(key: ValueKey('no-hint'))
              : Padding(
                  key: const ValueKey('hint'),
                  padding: EdgeInsets.only(bottom: r.scale(8)),
                  child: _HintBanner(hint: hint, label: l.gameHintLabel),
                ),
        ),
        // Expression box — sadece kullanıcının ifadesi
        SizedBox(
          width: double.infinity,
          height: boxH,
          child: CustomPaint(
            painter: SketchRectPainter(
              color: t.palette.pencil,
              strokeWidth: 2.0,
              seed: 721,
              radius: 8,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: r.scale(14), vertical: r.scale(8)),
              child: Center(
                child: !hasTokens
                    ? Text(
                        l.gameExpressionPlaceholder,
                        style: TextStyle(
                          fontFamily: 'Kalam',
                          fontSize: exprSize * 0.75,
                          color: t.palette.pencil.withOpacity(0.45),
                        ),
                      )
                    : Text(
                        formatTokens(tokens),
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: exprSize,
                          color: t.palette.inkBlue,
                          height: 1.0,
                        ),
                      ),
              ),
            ),
          ),
        ),
        // Live result chip — sadece hint açılmışsa, ifade geçerliyse görünür
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => SizeTransition(
            sizeFactor: anim,
            axisAlignment: -1,
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: liveResult == null
              ? const SizedBox.shrink(key: ValueKey('no-live'))
              : Padding(
                  key: ValueKey(liveResult.toString()),
                  padding: EdgeInsets.only(top: r.scale(6)),
                  child: _LiveResultChip(value: liveResult),
                ),
        ),
      ],
    );
  }
}

/// Hint açıkken kullanıcının kurduğu ifadenin anlık sonucunu gösteren chip.
/// "= 24" gibi kısa, sketch çerçeveli, inkAmber rengi.
class _LiveResultChip extends StatelessWidget {
  final double value;
  const _LiveResultChip({required this.value});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    // Tam sayı ise int, değilse 2 ondalık
    final displayValue = (value - value.roundToDouble()).abs() < 1e-9
        ? value.round().toString()
        : value.toStringAsFixed(2);
    return SizedBox(
      height: r.value(phone: 28.0, tablet: 36.0),
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.inkAmber,
          strokeWidth: 1.6,
          seed: 732,
          radius: 6,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.scale(12)),
          child: Center(
            child: Text(
              l.gameLiveResultLabel(displayValue),
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: r.value(phone: 20.0, tablet: 24.0),
                color: t.palette.inkAmber,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// İpucu banner'ı: sketch çerçeve (inkBlue) + "İPUCU" etiketi + dikey ayraç +
/// büyük Caveat italic ipucu metni. İçerik değişiminde slide+fade.
class _HintBanner extends StatelessWidget {
  final String hint;
  final String label;
  const _HintBanner({required this.hint, required this.label});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return SizedBox(
      width: double.infinity,
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.inkBlue,
          strokeWidth: 1.8,
          seed: 731,
          radius: 6,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.scale(14), vertical: r.scale(10)),
          child: Row(
            children: [
              // Etiket
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'ArchitectsDaughter',
                  fontSize: r.scale(13),
                  letterSpacing: 1.5,
                  color: t.palette.inkBlue,
                  height: 1.0,
                ),
              ),
              SizedBox(width: r.scale(10)),
              // Dikey ayraç (sketch çizgi hissi için ince Container)
              SizedBox(
                width: 1.5,
                height: r.scale(22),
                child: ColoredBox(
                  color: t.palette.inkBlue.withOpacity(0.6),
                ),
              ),
              SizedBox(width: r.scale(10)),
              // İpucu metni — değişimde fade+slide
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(-0.05, 0),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: anim,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      child: child,
                    ),
                  ),
                  child: Text(
                    '$hint…',
                    key: ValueKey(hint),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      fontSize: r.value(
                        phone: 24.0, phoneLandscape: 20.0,
                        tablet: 30.0, tabletLandscape: 32.0),
                      color: t.palette.inkBlue,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
