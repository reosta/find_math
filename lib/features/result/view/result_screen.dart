import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:find_math/core/providers/active_game_mode_provider.dart';
import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/last_failed_puzzle_provider.dart';
import 'package:find_math/core/providers/last_game_result_provider.dart';
import 'package:find_math/core/providers/link_account_provider.dart';
import 'package:find_math/core/providers/unlock_thresholds.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/doodle.dart';
import 'package:find_math/features/game/model/game_mode.dart';
import 'package:find_math/features/main_menu/viewmodel/main_menu_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/haptic_service.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  @override
  void initState() {
    super.initState();
    // Anonim user için leaderboard nudge popup'ı — yeni rekor ve leaderboard
    // eşiği üstündeyse bir kez göster. Game biter bitmez burada tetiklenir.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowLinkPrompt());
  }

  Future<void> _maybeShowLinkPrompt() async {
    if (!mounted) return;
    final shown = ref.read(linkHighScorePromptShownProvider);
    if (shown) return;
    if (!ref.read(isAnonymousProvider)) return; // Zaten linked
    final result = ref.read(lastGameResultProvider);
    if (result == null || !result.won) return;
    if (result.score < UnlockThresholds.leaderboard) return; // Sıralamaya girmedi
    // Bir kez gösterilecek — markShown önce, dialog sırasında race olmasın
    await ref.read(linkHighScorePromptShownProvider.notifier).markShown();
    if (!mounted) return;
    await _showLinkPrompt();
  }

  Future<void> _showLinkPrompt() async {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    await SketchPopup.show<void>(
      context,
      title: l.highScoreLinkPromptTitle,
      seed: 850,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.highScoreLinkPromptBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(17),
                color: t.palette.pencil,
                height: 1.4,
              ),
            ),
            SizedBox(height: r.scale(20)),
            SketchButton(
              label: l.highScoreLinkPromptCta,
              primary: true,
              width: r.value(phone: 240.0, tablet: 300.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 22.0, tablet: 26.0),
              seed: 851,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () {
                ref.read(settingsViewModelProvider).light();
                Navigator.of(ctx).pop();
                // Settings sekmesine atla — kullanıcı oradaki Google/Apple
                // butonlarına basabilsin. Menü shell'i index 3 = settings.
                ref.read(mainMenuViewModelProvider.notifier).setTab(3);
                context.go('/menu');
              },
            ),
            SizedBox(height: r.scale(10)),
            SketchButton(
              label: l.highScoreLinkPromptDismiss,
              width: r.value(phone: 240.0, tablet: 300.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 20.0, tablet: 24.0),
              seed: 852,
              tilt: 1,
              color: t.palette.pencilFaded,
              onTap: () {
                ref.read(settingsViewModelProvider).selection();
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final result = ref.watch(lastGameResultProvider);
    final l = AppLocalizations.of(context);

    final won = result?.won ?? false;
    final score = result?.score ?? (won ? 2340 : 420);
    final correct = result?.correctCount ?? (won ? 23 : 7);
    final wrong = result?.wrongCount ?? (won ? 2 : 8);
    final bestStreak = result?.bestStreak ?? (won ? 12 : 3);
    // Near-miss: kaybedildi + skor önceki rekora 1-100 puan kaldıysa
    // motivasyonel mesaj göster ("X puan kala bitti, bir el daha?").
    final highScore = ref.watch(highScoreProvider);
    final nearMissPoints = (!won && highScore > 0 && score < highScore)
        ? highScore - score
        : -1;
    final showNearMiss = nearMissPoints > 0 && nearMissPoints <= 100;

    final titleSize = r.value(phone: 80.0, tablet: 130.0);
    final boxW = r.value(phone: 320.0, tablet: 480.0);
    final boxH = r.value(phone: 170.0, tablet: 220.0);
    final scoreSize = r.value(phone: 64.0, tablet: 90.0);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Sonuç ekranında geri = menüye dön (oyun bitti).
        context.go('/menu');
      },
      child: PaperPage(
        withMargin: true,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(left: r.marginX),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                SizedBox(height: r.scale(20)),
                Transform.rotate(
                  angle: -0.035,
                  child: Text(won ? l.resultWonTitle : l.resultLostTitle,
                    style: TextStyle(fontFamily: 'Caveat', fontWeight: FontWeight.w700,
                      fontSize: titleSize,
                      color: won ? t.palette.inkGreen : t.palette.inkRed,
                      height: 1.0)),
                ),
                const SizedBox(height: 4),
                SizedBox(width: r.value(phone: 320.0, tablet: 500.0), height: 8,
                  child: CustomPaint(painter: SketchLinePainter(
                    color: t.palette.pencil, strokeWidth: 3, seed: 71))),
                SizedBox(height: r.scale(20)),
                SizedBox(
                  width: boxW, height: boxH,
                  child: CustomPaint(
                    painter: SketchRectPainter(color: t.palette.pencil, strokeWidth: 2.5,
                      seed: 72, doubleStroke: true, radius: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(l.scoreLabel, style: TextStyle(fontFamily: 'ArchitectsDaughter',
                            fontSize: r.scale(18), color: t.palette.pencil.withOpacity(0.7))),
                          Text(score.toString(), style: TextStyle(fontFamily: 'Caveat',
                            fontWeight: FontWeight.w700, fontSize: scoreSize,
                            color: t.palette.pencil, height: 1.0)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: DoodleStar(size: r.scale(28),
                                color: (won ? i < 3 : i < 1)
                                  ? t.palette.inkAmber : t.palette.pencilFaded))),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.scale(24)),
                Wrap(
                  spacing: 30, runSpacing: 12, alignment: WrapAlignment.center,
                  children: [
                    _Stat(label: l.correctLabel, value: '$correct', color: t.palette.inkGreen),
                    _Stat(label: l.wrongLabel, value: '$wrong', color: t.palette.inkRed),
                    _Stat(label: l.bestStreakLabel, value: '×$bestStreak', color: t.palette.inkBlue),
                  ],
                ),
                // Near-miss mesajı: rekorun 100 puan altında bittiyse
                // kullanıcıya cesaret veren satır.
                if (showNearMiss) ...[
                  SizedBox(height: r.scale(20)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.scale(12)),
                    child: Text(
                      l.resultNearMiss('$nearMissPoints'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Kalam',
                        fontWeight: FontWeight.w700,
                        fontSize: r.value(phone: 18.0, tablet: 22.0),
                        color: t.palette.inkAmber,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: r.scale(60)),
                // Kaybedildi + bekleyen review puzzle'ı varsa "bu soruyu çöz"
                // butonu görünür. Tek tap ile review modunda /game açılır.
                if (!won && ref.watch(lastFailedPuzzleProvider) != null) ...[
                  SketchButton(
                    label: l.resultSolveThisPuzzle,
                    width: r.value(phone: 280.0, tablet: 360.0),
                    height: r.value(phone: 60.0, tablet: 70.0),
                    fontSize: r.value(phone: 24.0, tablet: 28.0),
                    seed: 83, tilt: -1,
                    color: t.palette.inkBlue,
                    leading: IconAsset('pencil', size: r.scale(24), color: t.palette.inkBlue),
                    onTap: () {
                      ref.read(settingsViewModelProvider).light();
                      ref.read(activeGameModeProvider.notifier).set(GameMode.review);
                      context.go('/game');
                    }),
                  SizedBox(height: r.scale(16)),
                ],
                Wrap(
                  spacing: 18, runSpacing: 12, alignment: WrapAlignment.center,
                  children: [
                    SketchButton(label: l.menuButton,
                      width: r.value(phone: 160.0, tablet: 200.0),
                      height: r.value(phone: 56.0, tablet: 64.0),
                      fontSize: r.value(phone: 24.0, tablet: 28.0),
                      seed: 81, tilt: -1,
                      leading: IconAsset('home', size: r.scale(22)),
                      onTap: () {
                        ref.read(settingsViewModelProvider).light();
                        context.go('/menu');
                      }),
                    SketchButton(label: l.playAgainButton, primary: true,
                      width: r.value(phone: 220.0, tablet: 260.0),
                      height: r.value(phone: 64.0, tablet: 72.0),
                      fontSize: r.value(phone: 28.0, tablet: 32.0),
                      seed: 82, tilt: 1,
                      leading: IconAsset('play', size: r.scale(26)),
                      onTap: () {
                        ref.read(settingsViewModelProvider).light();
                        // Yeni klasik oyuna başlamadan modu sıfırla
                        ref.read(activeGameModeProvider.notifier).set(GameMode.classic);
                        context.go('/game');
                      }),
                  ],
                ),
                SizedBox(height: r.scale(20)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return Column(children: [
      Text(value, style: TextStyle(fontFamily: 'Caveat', fontWeight: FontWeight.w700,
        fontSize: r.scale(36), color: color, height: 1.0)),
      const SizedBox(height: 2),
      Text(label, style: TextStyle(fontFamily: 'ArchitectsDaughter',
        fontSize: r.scale(15), color: t.palette.pencil.withOpacity(0.7))),
    ]);
  }
}
