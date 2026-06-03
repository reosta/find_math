import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/providers/active_game_mode_provider.dart';
import 'package:find_math/core/providers/daily_challenge_provider.dart';
import 'package:find_math/core/providers/flash_high_score_provider.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/last_game_result_provider.dart';
import 'package:find_math/core/providers/unlock_thresholds.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/handwritten_text.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/game/model/game_mode.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/haptic_service.dart';

/// Menü sekmesi içeriği — find math logosu + günün sorusu + oyna + son skor.
/// Shell `PaperPage` ve bottom nav'ı sağlar; burada sadece içerik var.
class MenuTab extends ConsumerWidget {
  const MenuTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = Responsive.of(context);
    return SafeArea(
      child: r.isPhone && r.isPortrait
          ? _phonePortrait(context, ref)
          : _wideLayout(context, ref),
    );
  }

  void _startClassic(BuildContext context, WidgetRef ref) {
    ref.read(settingsViewModelProvider).light();
    ref.read(activeGameModeProvider.notifier).set(GameMode.classic);
    context.go('/game');
  }

  void _startDaily(BuildContext context, WidgetRef ref) {
    final daily = ref.read(dailyChallengeProvider);
    final highScore = ref.read(highScoreProvider);
    if (daily.isOnCooldown) return;
    if (highScore < UnlockThresholds.dailyChallenge) return;
    ref.read(settingsViewModelProvider).light();
    ref.read(activeGameModeProvider.notifier).set(GameMode.daily);
    context.go('/game');
  }

  void _startComboRun(BuildContext context, WidgetRef ref) {
    final highScore = ref.read(highScoreProvider);
    if (highScore < UnlockThresholds.comboRun) return;
    ref.read(settingsViewModelProvider).light();
    ref.read(activeGameModeProvider.notifier).set(GameMode.comboRun);
    context.go('/game');
  }

  void _startPractice(BuildContext context, WidgetRef ref) {
    ref.read(settingsViewModelProvider).light();
    ref.read(activeGameModeProvider.notifier).set(GameMode.practice);
    context.go('/game');
  }

  void _startFlash(BuildContext context, WidgetRef ref) {
    final highScore = ref.read(highScoreProvider);
    if (highScore < UnlockThresholds.flashMath) return;
    ref.read(settingsViewModelProvider).light();
    // Flash kendi ekranı; activeGameMode set etmeye gerek yok ama tutarlılık
    // için set edilebilir. /flash kendi state machine'i kullanıyor.
    context.go('/flash');
  }

  // Telefon dikey: tek kolon, başlık üstte, son skor ortada,
  // oyna butonu en altta (bottom nav'ın hemen üstünde).
  Widget _phonePortrait(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final titleSize = r.scale(90);
    final subtitleSize = r.scale(22);
    final lineWidth = r.value(phone: 240.0, tablet: 320.0);
    final daily = ref.watch(dailyChallengeProvider);
    final highScore = ref.watch(highScoreProvider);
    final username = ref.watch(usernameProvider);
    final dailyLocked = highScore < UnlockThresholds.dailyChallenge;
    final greeting = (username != null && username.isNotEmpty)
        ? l.menuWelcomeGreetingNamed(username)
        : l.menuWelcomeGreeting;

    return LayoutBuilder(builder: (_, constraints) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          r.marginX + 20, r.scale(24), r.scale(24), r.scale(5)),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Transform.rotate(
                  angle: -0.025,
                  child: Text(
                    'find math',
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: titleSize,
                      color: t.palette.pencil,
                      height: 1.0,
                    ),
                  ),
                ),
                SizedBox(
                  width: lineWidth, height: 8,
                  child: CustomPaint(
                    painter: SketchLinePainter(
                      color: t.palette.inkAmber, strokeWidth: 2, seed: 11),
                  ),
                ),
                SizedBox(height: r.scale(12)),
                HandwrittenText(
                  text: greeting,
                  color: t.palette.inkAmber,
                  fontSize: subtitleSize * 1.4,
                  pencilSize: r.scale(26),
                ),
                SizedBox(height: r.scale(16)),
                const _LastScore(),
                const Spacer(),
                // Mod butonları: günün sorusu, zincir modu (combo run),
                // egzersiz (practice). Hepsi ikincil; primary "OYNA" altta.
                _DailyButton(
                  locked: dailyLocked,
                  solved: daily.isOnCooldown,
                  onTap: () => _startDaily(context, ref),
                ),
                SizedBox(height: r.scale(8)),
                Row(
                  children: [
                    Expanded(
                      child: _SecondaryModeButton(
                        title: l.comboRunTitle,
                        hint: l.comboRunHint,
                        icon: 'heart',
                        color: t.palette.inkRed,
                        seed: 33,
                        locked: highScore < UnlockThresholds.comboRun,
                        lockHint: '${UnlockThresholds.comboRun} ★',
                        onTap: () => _startComboRun(context, ref),
                      ),
                    ),
                    SizedBox(width: r.scale(8)),
                    Expanded(
                      child: _SecondaryModeButton(
                        title: l.flashTitle,
                        hint: l.flashShortHint,
                        icon: 'clock',
                        color: t.palette.inkAmber,
                        seed: 35,
                        locked: highScore < UnlockThresholds.flashMath,
                        lockHint: '${UnlockThresholds.flashMath} ★',
                        onTap: () => _startFlash(context, ref),
                      ),
                    ),
                    SizedBox(width: r.scale(8)),
                    Expanded(
                      child: _SecondaryModeButton(
                        title: l.practiceTitle,
                        hint: l.practiceHint,
                        icon: 'pencil',
                        color: t.palette.inkGreen,
                        seed: 34,
                        onTap: () => _startPractice(context, ref),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.scale(10)),
                SketchButton(
                  label: l.playButton,
                  primary: true,
                  width: r.value(phone: 260.0, tablet: 320.0),
                  height: r.value(phone: 72.0, tablet: 88.0),
                  fontSize: r.value(phone: 36.0, tablet: 44.0),
                  seed: 31, tilt: -1,
                  leading: IconAsset('play', size: r.scale(30)),
                  onTap: () => _startClassic(context, ref),
                ),
                SizedBox(height: r.scale(6)),
              ],
            ),
          ),
        ),
      );
    });
  }

  // Tablet/yatay: solda logo + son skor, sağ alt köşede oyna butonu.
  Widget _wideLayout(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final daily = ref.watch(dailyChallengeProvider);
    final highScore = ref.watch(highScoreProvider);
    final username = ref.watch(usernameProvider);
    final dailyLocked = highScore < UnlockThresholds.dailyChallenge;
    final greeting = (username != null && username.isNotEmpty)
        ? l.menuWelcomeGreetingNamed(username)
        : l.menuWelcomeGreeting;
    final titleSize = r.value(
      phone: 90.0, phoneLandscape: 80.0, tablet: 100.0, tabletLandscape: 110.0);
    final subtitleSize = r.value(
      phone: 22.0, phoneLandscape: 20.0, tablet: 24.0, tabletLandscape: 26.0);
    final lineWidth = r.value(
      phone: 240.0, phoneLandscape: 220.0, tablet: 280.0, tabletLandscape: 320.0);
    final rightPadding = r.value(
      phone: 32.0, phoneLandscape: 32.0, tablet: 60.0, tabletLandscape: 80.0);
    final bottomPadding = r.value(
      phone: 24.0, phoneLandscape: 16.0, tablet: 32.0, tabletLandscape: 40.0);

    return Stack(
      children: [
        Positioned(
          top: r.scale(40), left: r.marginX + 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.rotate(
                angle: -0.025,
                child: Text(
                  'find math',
                  style: TextStyle(
                    fontFamily: 'Caveat', fontWeight: FontWeight.w700,
                    fontSize: titleSize, color: t.palette.pencil, height: 1.0),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: lineWidth, height: 8,
                child: CustomPaint(
                  painter: SketchLinePainter(
                    color: t.palette.pencil, strokeWidth: 2.5, seed: 11),
                ),
              ),
              SizedBox(height: r.scale(12)),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: HandwrittenText(
                  text: greeting,
                  color: t.palette.inkAmber,
                  fontSize: subtitleSize * 1.4,
                  pencilSize: r.scale(24),
                ),
              ),
            ],
          ),
        ),
        // Son skor: sol-alt köşede
        Positioned(
          left: r.marginX + 30,
          bottom: bottomPadding,
          child: const _LastScore(),
        ),
        // Sağ-alt köşe: günün sorusu + oyna (üst üste)
        Positioned(
          right: rightPadding,
          bottom: bottomPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _DailyButton(
                locked: dailyLocked,
                solved: daily.isOnCooldown,
                onTap: () => _startDaily(context, ref),
                wide: true,
              ),
              SizedBox(height: r.scale(8)),
              SizedBox(
                // Wide layout: 3 buton sığması için container genişliği biraz
                // arttırıldı (240→320 phone, 300→400 tablet).
                width: r.value(
                  phone: 320.0, phoneLandscape: 320.0,
                  tablet: 400.0, tabletLandscape: 440.0),
                child: Row(
                  children: [
                    Expanded(
                      child: _SecondaryModeButton(
                        title: l.comboRunTitle,
                        hint: l.comboRunHint,
                        icon: 'heart',
                        color: t.palette.inkRed,
                        seed: 33,
                        locked: highScore < UnlockThresholds.comboRun,
                        lockHint: '${UnlockThresholds.comboRun} ★',
                        onTap: () => _startComboRun(context, ref),
                      ),
                    ),
                    SizedBox(width: r.scale(8)),
                    Expanded(
                      child: _SecondaryModeButton(
                        title: l.flashTitle,
                        hint: l.flashShortHint,
                        icon: 'clock',
                        color: t.palette.inkAmber,
                        seed: 35,
                        locked: highScore < UnlockThresholds.flashMath,
                        lockHint: '${UnlockThresholds.flashMath} ★',
                        onTap: () => _startFlash(context, ref),
                      ),
                    ),
                    SizedBox(width: r.scale(8)),
                    Expanded(
                      child: _SecondaryModeButton(
                        title: l.practiceTitle,
                        hint: l.practiceHint,
                        icon: 'pencil',
                        color: t.palette.inkGreen,
                        seed: 34,
                        onTap: () => _startPractice(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.scale(10)),
              SketchButton(
                label: l.playButton, primary: true,
                width: r.value(
                  phone: 240.0, phoneLandscape: 240.0,
                  tablet: 300.0, tabletLandscape: 320.0),
                height: r.value(
                  phone: 70.0, phoneLandscape: 70.0,
                  tablet: 84.0, tabletLandscape: 92.0),
                fontSize: r.value(
                  phone: 36.0, phoneLandscape: 36.0,
                  tablet: 44.0, tabletLandscape: 48.0),
                seed: 31, tilt: -1,
                leading: IconAsset('play', size: r.scale(32)),
                onTap: () => _startClassic(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LastScore extends ConsumerWidget {
  const _LastScore();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final lastResult = ref.watch(lastGameResultProvider);
    final highScore = ref.watch(highScoreProvider);
    // Flash skor — `> 0` ise rekorlar bölümünde küçük satır olarak görünür.
    // Unlock eşiği debug=0/release=1500; kullanıcı flash oynayıp puan kazandıysa
    // skor > 0 olur, eşik kontrolüne gerek yok.
    final flashHighScore = ref.watch(flashHighScoreProvider);

    final lastScoreText =
        lastResult != null ? lastResult.score.toString() : l.noScoreYet;
    final hasRecord = highScore > 0;
    final hasFlashRecord = flashHighScore > 0;

    final width = r.value(
      phone: 280.0, phoneLandscape: 260.0,
      tablet: 360.0, tabletLandscape: 380.0);
    final captionSize = r.value(phone: 18.0, tablet: 22.0);
    // En yüksek skor — büyük, vurgulu (ön planda)
    final recordSize = r.value(phone: 52.0, tablet: 68.0);
    // Son oyun skoru — orta, ikincil
    final lastSize = r.value(phone: 30.0, tablet: 38.0);

    return SizedBox(
      width: width,
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.pencil, strokeWidth: 1.8, seed: 41),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.value(phone: 18.0, tablet: 24.0),
            vertical: r.value(phone: 14.0, tablet: 18.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── ÜST: rekor (vurgulu) ──
              Row(
                children: [
                  IconAsset(
                    'star_filled',
                    size: r.scale(20),
                    color: t.palette.inkAmber,
                  ),
                  SizedBox(width: r.scale(6)),
                  Text(
                    l.menuRecordLabel,
                    style: TextStyle(
                      fontFamily: 'ArchitectsDaughter',
                      fontSize: captionSize,
                      color: t.palette.inkAmber.withOpacity(0.85),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.scale(2)),
              Text(
                hasRecord ? '$highScore' : l.menuNoRecordYet,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: hasRecord ? recordSize : recordSize * 0.45,
                  color: t.palette.inkAmber,
                  height: 1.0,
                ),
              ),
              // Flash skor satırı — sadece kullanıcı flash oynayıp puan
              // kazandıysa görünür. Küçük, ikincil görünümde.
              if (hasFlashRecord) ...[
                SizedBox(height: r.scale(4)),
                Row(
                  children: [
                    IconAsset(
                      'clock',
                      size: r.scale(16),
                      color: t.palette.inkBlue,
                    ),
                    SizedBox(width: r.scale(6)),
                    Text(
                      '${l.menuRecordFlashLabel}: $flashHighScore',
                      style: TextStyle(
                        fontFamily: 'Kalam',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(18),
                        color: t.palette.inkBlue,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
              // ── ORTA: ince ayraç ──
              SizedBox(height: r.scale(10)),
              SizedBox(
                width: double.infinity,
                height: 6,
                child: CustomPaint(
                  painter: SketchLinePainter(
                    color: t.palette.pencilFaded,
                    strokeWidth: 1.5,
                    seed: 46,
                  ),
                ),
              ),
              SizedBox(height: r.scale(8)),
              // ── ALT: son oyun (ikincil) ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    l.lastGameLabel,
                    style: TextStyle(
                      fontFamily: 'ArchitectsDaughter',
                      fontSize: r.scale(15),
                      color: t.palette.pencil.withOpacity(0.7),
                      height: 1.0,
                    ),
                  ),
                  if (lastResult?.won == true) ...[
                    SizedBox(width: r.scale(6)),
                    _WonBadge(),
                  ],
                  const Spacer(),
                  Text(
                    lastScoreText,
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: lastResult != null ? lastSize : lastSize * 0.7,
                      color: t.palette.pencil,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
              // 3 mini istatistik çipi: doğru / yanlış / en uzun streak
              if (lastResult != null) ...[
                SizedBox(height: r.scale(8)),
                Wrap(
                  spacing: r.scale(8),
                  runSpacing: r.scale(6),
                  children: [
                    _MiniStatChip(
                      icon: '✓',
                      value: '${lastResult.correctCount}',
                      color: t.palette.inkGreen,
                      seed: 42,
                    ),
                    _MiniStatChip(
                      icon: '✗',
                      value: '${lastResult.wrongCount}',
                      color: t.palette.inkRed,
                      seed: 43,
                    ),
                    _MiniStatChip(
                      icon: '×',
                      value: '${lastResult.bestStreak}',
                      color: t.palette.inkAmber,
                      seed: 44,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Kazandın!" rozeti — son oyun won=true olduğunda son skor caption'ının
/// yanında belirir. Sketch çerçeve + inkGreen + ArchitectsDaughter caps.
class _WonBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: r.value(phone: 22.0, tablet: 28.0),
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.inkGreen, strokeWidth: 1.5, seed: 45, radius: 4),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.scale(8)),
          child: Center(
            child: Text(
              l.menuWonBadge.toUpperCase(),
              style: TextStyle(
                fontFamily: 'ArchitectsDaughter',
                fontSize: r.scale(13),
                letterSpacing: 1.3,
                color: t.palette.inkGreen,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kompakt istatistik çipi: ikon (✓ / ✗ / ×) + sayı.
/// Sketch çerçeve, renge göre ayrılır (yeşil/kırmızı/sarı).
class _MiniStatChip extends StatelessWidget {
  final String icon;
  final String value;
  final Color color;
  final int seed;

  const _MiniStatChip({
    required this.icon,
    required this.value,
    required this.color,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return SizedBox(
      height: r.value(phone: 26.0, tablet: 32.0),
      child: CustomPaint(
        painter: SketchRectPainter(
          color: color, strokeWidth: 1.5, seed: seed, radius: 5),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.scale(10)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                icon,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.scale(18),
                  color: color,
                  height: 1.0,
                ),
              ),
              SizedBox(width: r.scale(4)),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.scale(20),
                  color: color,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Günün sorusu butonu — 3 state:
///  1) Locked: lock leading + faded color, altında "300 ★ ile açılır"
///  2) Cooldown (24h): faded + label "günün sorusu", altında "23:45:12 sonra"
///                     countdown — her saniye Timer.periodic ile güncellenir
///  3) Available: inkAmber + "günün sorusu"
class _DailyButton extends ConsumerStatefulWidget {
  final bool locked;
  final bool solved; // == isOnCooldown
  final VoidCallback onTap;
  final bool wide;

  const _DailyButton({
    required this.locked,
    required this.solved,
    required this.onTap,
    this.wide = false,
  });

  @override
  ConsumerState<_DailyButton> createState() => _DailyButtonState();
}

class _DailyButtonState extends ConsumerState<_DailyButton> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _maybeStartTicker();
  }

  @override
  void didUpdateWidget(covariant _DailyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStartTicker();
  }

  void _maybeStartTicker() {
    if (widget.solved) {
      // Cooldown aktif → her saniye rebuild
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final daily = ref.watch(dailyChallengeProvider);

    final width = widget.wide
        ? r.value(
            phone: 240.0, phoneLandscape: 240.0,
            tablet: 300.0, tabletLandscape: 320.0)
        : r.value(phone: 260.0, tablet: 320.0);
    final height = widget.wide
        ? r.value(
            phone: 56.0, phoneLandscape: 52.0,
            tablet: 64.0, tabletLandscape: 68.0)
        : r.value(phone: 56.0, tablet: 68.0);
    final fontSize = widget.wide
        ? r.value(
            phone: 22.0, phoneLandscape: 20.0,
            tablet: 26.0, tabletLandscape: 28.0)
        : r.value(phone: 22.0, tablet: 28.0);

    final disabled = widget.locked || widget.solved;
    final color = disabled ? t.palette.pencilFaded : t.palette.inkAmber;
    final label = l.dailyChallengeTitle;
    final leadingIcon = widget.locked
        ? 'lock'
        : (widget.solved ? 'star' : 'star_filled');

    // Subtitle: locked → "300 ★", cooldown → "23:45:12 sonra"
    String? subtitle;
    if (widget.locked) {
      subtitle = l.unlockAtScore(UnlockThresholds.dailyChallenge);
    } else if (widget.solved) {
      final remaining = daily.timeUntilNext;
      if (remaining != null) {
        subtitle = l.dailyChallengeNextIn(_formatDuration(remaining));
      } else {
        subtitle = l.dailyChallengeAlreadyDone;
      }
    }

    return Column(
      crossAxisAlignment:
          widget.wide ? CrossAxisAlignment.end : CrossAxisAlignment.center,
      children: [
        SketchButton(
          label: label,
          width: width,
          height: height,
          fontSize: fontSize,
          seed: 30,
          tilt: 1,
          color: color,
          leading: IconAsset(leadingIcon, size: r.scale(22), color: color),
          onTap: disabled ? null : widget.onTap,
        ),
        if (subtitle != null) ...[
          SizedBox(height: r.scale(4)),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'ArchitectsDaughter',
              fontSize: r.scale(15),
              color: t.palette.pencil.withOpacity(0.65),
              height: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

/// Combo Run / Practice gibi ikincil mod butonu — küçük sketch kart.
/// Üstte ikon + başlık, altta tek satır hint. Locked durumunda lock ikonu
/// + skor eşik metni gösterir, tıklamaya tepki vermez.
class _SecondaryModeButton extends StatelessWidget {
  final String title;
  final String hint;
  final String icon;
  final Color color;
  final int seed;
  final bool locked;
  final String? lockHint;
  final VoidCallback onTap;

  const _SecondaryModeButton({
    required this.title,
    required this.hint,
    required this.icon,
    required this.color,
    required this.seed,
    required this.onTap,
    this.locked = false,
    this.lockHint,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final actualColor = locked ? t.palette.pencilFaded : color;
    final h = r.value(phone: 64.0, tablet: 76.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: locked ? null : onTap,
      child: SizedBox(
        height: h,
        child: CustomPaint(
          painter: SketchRectPainter(
            color: actualColor, strokeWidth: 1.8, seed: seed, radius: 6),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.scale(8), vertical: r.scale(6)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconAsset(
                  locked ? 'lock' : icon,
                  size: r.scale(22),
                  color: actualColor,
                ),
                SizedBox(width: r.scale(8)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: r.value(phone: 22.0, tablet: 26.0),
                          color: actualColor,
                          height: 1.0,
                        ),
                      ),
                      SizedBox(height: r.scale(2)),
                      Text(
                        locked && lockHint != null ? lockHint! : hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'ArchitectsDaughter',
                          fontSize: r.scale(13),
                          color: actualColor.withOpacity(0.8),
                          height: 1.0,
                        ),
                      ),
                    ],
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
