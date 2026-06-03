import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/ads_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/core/widgets/sketch_progress_bar.dart';
import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/game/viewmodel/game_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Sayaç paneli:
///   [ipucu]      MM:SS      ❤❤❤
///   ─── full-width countdown slider ───
///
/// Hint butonu solda, sayaç ortada, canlar sağda.
class GameTimerPanel extends ConsumerWidget {
  final int totalSeconds;

  const GameTimerPanel({super.key, this.totalSeconds = 90});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameViewModelProvider);
    final settings = ref.read(settingsViewModelProvider);

    final time = state.timeRemaining;
    final mins = (time ~/ 60).toString().padLeft(2, '0');
    final secs = (time % 60).toString().padLeft(2, '0');
    // Drain modu: süre 0, can düşüyor → kırmızı + yanıp sön
    final isDrain = time <= 0;
    final isLow = !isDrain && time <= 10;
    final color = (isLow || isDrain) ? t.palette.inkRed : t.palette.pencil;

    final numberSize = r.value(phone: 34.0, phoneLandscape: 28.0, tablet: 44.0, tabletLandscape: 50.0);
    final barHeight = r.value(phone: 14.0, tablet: 18.0);

    // Per-puzzle timer: progress = mevcut zorluğun puzzle süresine göre
    final puzzleTotal = state.difficulty.puzzleTimeSeconds;
    final progress = puzzleTotal > 0 ? time / puzzleTotal : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Üst sıra: hint | timer (centered) | hearts.
        // Yükseklik chip büyüklüğüne göre genişletildi (chip h:42 + nefes).
        SizedBox(
          height: r.value(phone: 48.0, tablet: 56.0),
          child: Stack(
            children: [
              // Sol: hearts
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Center(child: _Hearts(lives: state.lives)),
              ),
              // Orta: timer (mutlak ortalı). Drain'de kırmızı yanıp söner.
              Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: numberSize,
                    color: color,
                    height: 1.0,
                  ),
                  child: isDrain
                      ? _DrainBlinkText(label: l.gameTimeUpDrain, color: color)
                      : Text('$mins:$secs'),
                ),
              ),
              // Sağ: ipucu chip — sadece her puzzle başladıktan
              // [hintRevealAfterSeconds] saniye sonra sağdan kayarak görünür.
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Builder(builder: (ctx) {
                    final hasExample = state.current.exampleSolution.isNotEmpty;
                    final hasScore = state.score >= GameViewModel.hintScorePenalty;
                    final adsCtl = ref.read(adsControllerProvider);
                    final adReady = adsCtl.isRewardedReady;
                    // En az bir yol (skor ≥50 VEYA reklam hazır) açık mı?
                    final canUse = !state.isOver && hasExample && (hasScore || adReady);
                    // Chip 10 saniye sonra her zaman görünür — yol kapalıysa
                    // sadece disabled (faded) durumda durur, tıklanmaz. Bu sayede
                    // kullanıcı hint olduğunu bilir; skor/reklam gelince aktifleşir.
                    final visible = state.puzzleElapsedSeconds >=
                        GameViewModel.hintRevealAfterSeconds &&
                        !state.isOver &&
                        hasExample;
                    final disabled = !canUse;

                    return AnimatedSlide(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      offset: visible ? Offset.zero : const Offset(2.0, 0),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 350),
                        opacity: visible ? 1.0 : 0.0,
                        child: IgnorePointer(
                          ignoring: !visible,
                          child: _HintChip(
                            label: l.gameHintLabel,
                            seed: 716,
                            color: t.palette.inkBlue,
                            disabled: disabled,
                            onTap: () {
                              if (settings.hapticEnabled) {
                                HapticFeedback.lightImpact();
                              }
                              // Tek seçenek varsa direkt uygula, iki seçenek
                              // varsa kullanıcıya sor (popup).
                              if (hasScore && adReady) {
                                _showHintDialog(context: context, ref: ref);
                              } else if (adReady) {
                                // Skor < 50 → direkt reklam izlet
                                final vm =
                                    ref.read(gameViewModelProvider.notifier);
                                final adsCtl = ref.read(adsControllerProvider);
                                vm.pauseTimer();
                                // ignore: discarded_futures
                                adsCtl
                                    .showRewarded(
                                        onReward: () => vm.useHintAfterAd())
                                    .whenComplete(() => vm.resumeTimer());
                              } else if (hasScore) {
                                // Reklam hazır değil → direkt −50 puan
                                ref
                                    .read(gameViewModelProvider.notifier)
                                    .useHint();
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.scale(6)),
        // Full-width slider
        LayoutBuilder(
          builder: (ctx, c) => SketchProgressBar(
            key: ValueKey(isLow),
            progress: progress.clamp(0.0, 1.0),
            width: c.maxWidth,
            height: barHeight,
            seed: 715,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Drain modunda timer alanında "süre bitti, can düşüyor" mesajı, ~1Hz blink
/// ile yanıp söner — kullanıcının baskı hissetmesi için.
class _DrainBlinkText extends StatefulWidget {
  final String label;
  final Color color;
  const _DrainBlinkText({required this.label, required this.color});

  @override
  State<_DrainBlinkText> createState() => _DrainBlinkTextState();
}

class _DrainBlinkTextState extends State<_DrainBlinkText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: 0.55 + (_ctrl.value * 0.45),
        child: Text(
          widget.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'ArchitectsDaughter',
            fontWeight: FontWeight.w700,
            fontSize: r.value(phone: 16.0, tablet: 20.0),
            letterSpacing: 1.2,
            color: widget.color,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

class _Hearts extends StatelessWidget {
  final int lives;
  const _Hearts({required this.lives});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final alive = i < lives;
        return Padding(
          padding: EdgeInsets.only(left: r.scale(3)),
          child: AnimatedScale(
            scale: alive ? 1.0 : 0.85,
            duration: const Duration(milliseconds: 250),
            child: AnimatedOpacity(
              opacity: alive ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 250),
              child: IconAsset(
                alive ? 'heart_filled' : 'heart' ,
                size: r.value(phone: 22.0, tablet: 28.0),
                color: alive ? t.palette.inkRed : t.palette.pencilFaded,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _HintChip extends StatelessWidget {
  final String label;
  final int seed;
  final Color color;
  final bool disabled;
  final VoidCallback onTap;

  const _HintChip({
    required this.label,
    required this.seed,
    required this.color,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final actualColor = disabled ? t.palette.pencilFaded : color;
    // Kullanıcı testleri: 32/16 küçüktü, parmak değdiği yerde okunmuyordu.
    // Yeni: 42/20 — Apple HIG 44dp tap target'a yakın, Caveat font da
    // okunabilir boyutta.
    final h = r.value(phone: 42.0, tablet: 50.0);
    final fontSize = r.value(phone: 20.0, tablet: 24.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: disabled ? null : onTap,
      child: SizedBox(
        height: h,
        child: CustomPaint(
          painter: SketchRectPainter(
            color: actualColor, strokeWidth: 2.0, seed: seed, radius: 7),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: r.scale(14)),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: fontSize,
                  color: actualColor,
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


/// İpucu seçim dialog'u — sadece **iki seçenek de mevcut** olduğunda açılır
/// (skor ≥ 50 VE reklam hazır). Tek seçenek varsa caller direkt uygular,
/// popup'a gerek yok. Reklam izleme oranını artırmak için "reklam izle"
/// primary buton olarak yukarıda durur.
Future<void> _showHintDialog({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final t = AppTheme.of(context);
  final r = Responsive.of(context);
  final l = AppLocalizations.of(context);
  final settings = ref.read(settingsViewModelProvider);
  final vm = ref.read(gameViewModelProvider.notifier);
  final adsCtl = ref.read(adsControllerProvider);

  await SketchPopup.show<void>(
    context,
    title: l.gameHintLabel,
    seed: 740,
    builder: (ctx) => Padding(
      padding: EdgeInsets.symmetric(vertical: r.scale(8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Reklam izle (primary) — reklam izleme oranını artırmak için üstte
          SketchButton(
            label: l.gameHintDialogWatchAd,
            primary: true,
            width: r.value(phone: 240.0, tablet: 300.0),
            height: r.value(phone: 56.0, tablet: 64.0),
            fontSize: r.value(phone: 22.0, tablet: 26.0),
            seed: 741,
            tilt: -1,
            color: t.palette.inkBlue,
            leading: IconAsset(
              'ads_play',
              size: r.scale(20),
              color: t.palette.inkBlue,
            ),
            onTap: () {
              if (settings.hapticEnabled) HapticFeedback.lightImpact();
              Navigator.of(ctx).pop();
              // Reklam açıkken timer pause; ad kapanınca resume.
              vm.pauseTimer();
              // ignore: discarded_futures
              adsCtl
                  .showRewarded(onReward: () => vm.useHintAfterAd())
                  .whenComplete(() => vm.resumeTimer());
            },
          ),
          SizedBox(height: r.scale(10)),
          // −50 puan ile aç (secondary)
          SketchButton(
            label: l.gameHintDialogSpendPoints,
            width: r.value(phone: 240.0, tablet: 300.0),
            height: r.value(phone: 56.0, tablet: 64.0),
            fontSize: r.value(phone: 22.0, tablet: 26.0),
            seed: 742,
            tilt: 1,
            color: t.palette.pencil,
            onTap: () {
              if (settings.hapticEnabled) HapticFeedback.lightImpact();
              Navigator.of(ctx).pop();
              vm.useHint();
            },
          ),
        ],
      ),
    ),
  );
}
