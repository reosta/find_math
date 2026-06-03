import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/providers/active_game_mode_provider.dart';
import 'package:find_math/core/providers/ads_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/game/model/game_mode.dart';
import 'package:find_math/features/game/viewmodel/game_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Üst bar: SOL: X | ORTA: Score (centered) | SAĞ: Skip chip ("atla N").
/// Hearts ve hint GameTimerPanel'da. Skip oyun başına 3 hakla sınırlı —
/// tükenince disabled. Daily mode'da skip butonu gizli (zaten no-op).
class GameTopBar extends ConsumerWidget {
  final VoidCallback? onExitRequest;
  const GameTopBar({super.key, this.onExitRequest});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameViewModelProvider);
    final vm = ref.read(gameViewModelProvider.notifier);
    final mode = ref.read(activeGameModeProvider);
    final settings = ref.read(settingsViewModelProvider);

    final skipsRemaining = GameViewModel.maxSkips - state.skipsUsed;
    final adsCtl = ref.read(adsControllerProvider);
    // Skip chip classic ve practice'te görünür (combo/daily/review'da yok).
    final isClassic = mode == GameMode.classic;
    final isPractice = mode == GameMode.practice;
    final canShowSkip = isClassic || isPractice;
    // Practice'te sınırsız skip; classic'te hak kontrolü.
    final canSkipNormally = !state.isOver
        && canShowSkip
        && (isPractice || skipsRemaining > 0);
    // Skip hakkı bittiyse rewarded ad ile bonus skip — sadece classic'te.
    final canSkipViaAd = !state.isOver
        && skipsRemaining <= 0
        && isClassic
        && adsCtl.isRewardedReady;
    final showSkipChip = canSkipNormally || canSkipViaAd;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.scale(4)),
      child: Row(
        children: [
          _ExitButton(
            seed: 700,
            onTap: () {
              if (settings.hapticEnabled) HapticFeedback.lightImpact();
              if (onExitRequest != null) {
                onExitRequest!();
              } else {
                context.go('/menu');
              }
            },
          ),
          const Spacer(),
          // Review ve Practice modunda skor tutulmuyor (0 kalır) → göstermek
          // kullanıcı için bilgi kirliliği. İkisinde de _ScoreWithStreak yerine
          // placeholder ki layout simetrisi bozulmasın.
          if (mode == GameMode.review || mode == GameMode.practice)
            const SizedBox.shrink()
          else
            _ScoreWithStreak(score: state.score, streak: state.streak),
          const Spacer(),
          // Combo/daily/review'de skip yok — placeholder ile X simetriği
          if (!canShowSkip)
            SizedBox(width: r.value(phone: 42.0, tablet: 50.0))
          else if (showSkipChip)
            _SkipChip(
              // Practice → sayı yok, classic → '(N)', reklam yolu → ads_play
              label: isPractice
                  ? l.gameSkipLabel
                  : canSkipNormally
                      ? '${l.gameSkipLabel} ($skipsRemaining)'
                      : l.gameSkipLabel,
              leading: canSkipNormally
                  ? null
                  : IconAsset('ads_play', size: r.scale(16), color: t.palette.inkAmber),
              seed: 702,
              color: t.palette.inkAmber,
              disabled: false,
              onTap: () {
                if (settings.hapticEnabled) HapticFeedback.mediumImpact();
                if (canSkipNormally) {
                  vm.skip();
                } else {
                  // Reklam açıkken timer pause; ad kapanınca resume.
                  vm.pauseTimer();
                  // ignore: discarded_futures
                  adsCtl
                      .showRewarded(onReward: () => vm.extraSkipAfterAd())
                      .whenComplete(() => vm.resumeTimer());
                }
              },
            )
          else
            // Hak yok ve reklam hazır değil — disabled chip
            _SkipChip(
              label: '${l.gameSkipLabel} (0)',
              seed: 702,
              color: t.palette.inkAmber,
              disabled: true,
              onTap: () {},
            ),
        ],
      ),
    );
  }
}

class _ExitButton extends StatelessWidget {
  final int seed;
  final VoidCallback onTap;
  const _ExitButton({required this.seed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    // Skip chip ve hint chip ile uyumlu (h:42). Aynı zamanda Apple HIG
    // 44dp tap target önerisine yaklaşıyor.
    final size = r.value(phone: 42.0, tablet: 50.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: SketchRectPainter(
            color: t.palette.pencil, strokeWidth: 2.0, seed: seed, radius: 7),
          child: Center(
            child: IconAsset('close', size: size * 0.55),
          ),
        ),
      ),
    );
  }
}

/// Skor + streak göstergesi. Streak 0'sa chip görünmez; >0'da yanda "×N"
/// chip belirir. Score değişiminde scale+fade, streak değişiminde scale.
class _ScoreWithStreak extends StatelessWidget {
  final int score;
  final int streak;
  const _ScoreWithStreak({required this.score, required this.streak});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final scoreFont = r.value(
      phone: 44.0, phoneLandscape: 36.0, tablet: 56.0, tabletLandscape: 60.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: Text(
            '$score',
            key: ValueKey(score),
            style: TextStyle(
              fontFamily: 'Caveat',
              fontWeight: FontWeight.w700,
              fontSize: scoreFont,
              color: t.palette.pencil,
              height: 1.0,
            ),
          ),
        ),
        SizedBox(width: r.scale(8)),
        // Streak chip — 0'sa görünmez
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => ScaleTransition(
            scale: Tween(begin: 0.6, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.elasticOut),
            ),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: streak > 0
              ? _StreakChip(key: ValueKey(streak), streak: streak)
              : const SizedBox.shrink(key: ValueKey('none')),
        ),
      ],
    );
  }
}

class _StreakChip extends StatelessWidget {
  final int streak;
  const _StreakChip({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final h = r.value(phone: 28.0, tablet: 36.0);
    final fontSize = r.value(phone: 18.0, tablet: 22.0);
    return SizedBox(
      height: h,
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.inkAmber,
          strokeWidth: 1.8,
          seed: 703,
          radius: 6,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.scale(10)),
          child: Center(
            child: Text(
              '×$streak',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: fontSize,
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

class _SkipChip extends StatelessWidget {
  final String label;
  final int seed;
  final Color color;
  final bool disabled;
  final VoidCallback onTap;
  final Widget? leading;

  const _SkipChip({
    required this.label,
    required this.seed,
    required this.color,
    required this.disabled,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final actualColor = disabled ? t.palette.pencilFaded : color;
    // _HintChip ile uyumlu — 32/16 küçüktü, 42/20'ye yükseltildi (tap target
    // + okunabilirlik).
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    leading!,
                    SizedBox(width: r.scale(6)),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: fontSize,
                      color: actualColor,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
