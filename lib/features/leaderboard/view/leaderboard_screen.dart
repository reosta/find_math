import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/leaderboard_mode_provider.dart';
import 'package:find_math/core/providers/link_account_provider.dart';
import 'package:find_math/core/providers/unlock_thresholds.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/leaderboard/model/player.dart';
import 'package:find_math/features/leaderboard/viewmodel/leaderboard_view_model.dart';
import 'package:find_math/features/main_menu/viewmodel/main_menu_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/connectivity_service.dart';
import 'package:find_math/services/haptic_service.dart';

/// Sıralama sekmesi (şu an dummy data + tasarım). İleride sistemle bağlanacak.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final state = ref.watch(leaderboardViewModelProvider);
    final isOnline = ref.watch(connectivityProvider);
    // Anonim user için "hesabını bağla" banner'ı — sadece anonimse + banner
    // henüz dismiss edilmemişse. Linked olunca otomatik kaybolur.
    final isAnonymous = ref.watch(isAnonymousProvider);
    final bannerDismissed = ref.watch(linkBannerDismissedProvider);
    final showLinkBanner = isAnonymous && !bannerDismissed;

    final podiumHeight = r.value(
      phone: 210.0, phoneLandscape: 180.0, tablet: 270.0, tabletLandscape: 290.0);
    // Bar yükseklikleri (parent içine sığacak şekilde)
    final winnerBar = r.value(phone: 110.0, tablet: 150.0);
    final secondBar = r.value(phone: 80.0, tablet: 110.0);
    final thirdBar = r.value(phone: 60.0, tablet: 85.0);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(r.marginX + 14, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Transform.rotate(
              angle: -0.018,
              child: Text(
                AppLocalizations.of(context).navLeaderboard,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.value(phone: 52.0, tablet: 72.0),
                  color: t.palette.pencil,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Mode selector — Classic / Flash. Flash unlock olmadıysa
            // (highScore < eşik) tab disabled görünür.
            _LeaderboardModeTabs(),
            SizedBox(height: r.scale(12)),
            // Anonim user nudge — leaderboard ilk göründüğünde belirir, kalıcı
            // değil (dismiss veya hesap link sonrası kaybolur).
            if (showLinkBanner) ...[
              const _LinkAccountBanner(),
              SizedBox(height: r.scale(10)),
            ],
            // Connectivity / Loading / Empty / Has-data branch.
            // Offline + boş data → "çevrimdışısın" özel state. Eğer cache'li
            // veri varsa onu göster (Firestore offline persistence kullanırsa).
            if (!isOnline && state.isEmpty)
              const Expanded(child: _LeaderboardOfflineState())
            else if (state.isLoading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.isEmpty)
              const Expanded(child: _LeaderboardEmptyState())
            else ...[
              // Podyum (Top 3)
              SizedBox(
                height: podiumHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: state.podium.length >= 2
                          ? _PodiumStep(
                              player: state.podium[1],
                              barHeight: secondBar,
                            )
                          : const SizedBox(),
                    ),
                    SizedBox(width: r.scale(6)),
                    Expanded(
                      child: state.podium.isNotEmpty
                          ? _PodiumStep(
                              player: state.podium[0],
                              barHeight: winnerBar,
                              winner: true,
                            )
                          : const SizedBox(),
                    ),
                    SizedBox(width: r.scale(6)),
                    Expanded(
                      child: state.podium.length >= 3
                          ? _PodiumStep(
                              player: state.podium[2],
                              barHeight: thirdBar,
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: state.rest.length,
                  itemBuilder: (_, i) => _PlayerRow(player: state.rest[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LeaderboardEmptyState extends StatelessWidget {
  const _LeaderboardEmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _EmptyCard(
      icon: 'trophy',
      title: l.leaderboardEmptyTitle,
      hint: l.leaderboardEmptyHint,
    );
  }
}

/// Çevrimdışı durumda gösterilen empty state — emptyState ile aynı kart
/// tasarımı, sadece farklı metin/ikon. Kullanıcıya "internete bağlan"
/// hatırlatması; oyun yine de oynanmaya devam edebilir.
class _LeaderboardOfflineState extends StatelessWidget {
  const _LeaderboardOfflineState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _EmptyCard(
      icon: 'lock',
      title: l.leaderboardOfflineTitle,
      hint: l.leaderboardOfflineHint,
    );
  }
}

/// Empty/offline ortak kart layout'u.
class _EmptyCard extends StatelessWidget {
  final String icon;
  final String title;
  final String hint;

  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return Center(
      child: SizedBox(
        width: r.value(phone: 280.0, tablet: 380.0),
        child: CustomPaint(
          painter: SketchRectPainter(
            color: t.palette.pencilFaded,
            strokeWidth: 2,
            seed: 821,
            radius: 10,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.scale(20),
              vertical: r.scale(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconAsset(
                  icon,
                  size: r.value(phone: 56.0, tablet: 80.0),
                  color: t.palette.pencilFaded,
                ),
                SizedBox(height: r.scale(20)),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: r.value(phone: 24.0, tablet: 30.0),
                    color: t.palette.pencil,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: r.scale(8)),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Kalam',
                    fontSize: r.value(phone: 17.0, tablet: 20.0),
                    color: t.palette.pencil.withOpacity(0.7),
                    height: 1.4,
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

class _PodiumStep extends StatelessWidget {
  final Player player;
  final double barHeight;
  final bool winner;
  const _PodiumStep({
    required this.player,
    required this.barHeight,
    this.winner = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (winner)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: IconAsset('trophy', size: r.scale(26), color: t.palette.inkAmber),
          ),
        // Name (overflow safe)
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            player.name,
            style: TextStyle(
              fontFamily: 'Caveat',
              fontWeight: FontWeight.w700,
              fontSize: winner ? r.scale(22) : r.scale(18),
              color: t.palette.pencil,
              height: 1.0,
            ),
          ),
        ),
        // Score
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _format(player.score),
            style: TextStyle(
              fontFamily: 'ShadowsIntoLight',
              fontSize: r.scale(15),
              color: t.palette.pencil.withOpacity(0.75),
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Bar — genişliği parent (Expanded) belirler, küçük margin
        LayoutBuilder(
          builder: (ctx, c) {
            final w = (c.maxWidth - 8).clamp(0.0, double.infinity);
            return SizedBox(
              width: w,
              height: barHeight,
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(w, barHeight),
                    painter: SketchRectPainter(
                      color: t.palette.pencil,
                      strokeWidth: 2,
                      seed: player.rank * 13,
                      radius: 4,
                    ),
                  ),
                  ClipRect(
                    child: CustomPaint(
                      size: Size(w, barHeight),
                      painter: SketchHatchPainter(
                        color: t.palette.pencil,
                        spacing: 5,
                        angle: -45,
                        opacity: winner ? 0.3 : 0.15,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      '${player.rank}',
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(36),
                        color: winner ? t.palette.inkAmber : t.palette.pencil,
                        height: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  static String _format(int n) => n.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
}

class _PlayerRow extends StatelessWidget {
  final Player player;
  const _PlayerRow({required this.player});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return SizedBox(
      height: r.value(phone: 50.0, tablet: 60.0),
      child: Stack(
        children: [
          if (player.isYou)
            Positioned.fill(
              child: CustomPaint(
                painter: SketchRectPainter(
                  color: t.palette.inkBlue,
                  strokeWidth: 2,
                  seed: player.rank * 7,
                  radius: 6,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.scale(14), vertical: r.scale(8)),
            child: Row(
              children: [
                SizedBox(
                  width: r.scale(40),
                  child: Text(
                    '${player.rank}.',
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: r.scale(24),
                      color: t.palette.pencil,
                      height: 1.0,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${player.name}${player.isYou ? AppLocalizations.of(context).youSuffix : ""}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Kalam',
                      fontSize: r.scale(18),
                      fontWeight: player.isYou ? FontWeight.w700 : FontWeight.w400,
                      color: t.palette.pencil,
                    ),
                  ),
                ),
                SizedBox(width: r.scale(8)),
                Text(
                  _format(player.score),
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: r.scale(22),
                    color: t.palette.pencil,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _format(int n) => n.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
}

/// Anonim user'a "ilerlemen sadece bu cihazda" hatırlatması. Settings sekmesine
/// yönlendirir (oradaki Google/Apple butonları). Dismiss "later" ile
/// kapatılırsa bir daha gösterilmez.
class _LinkAccountBanner extends ConsumerWidget {
  const _LinkAccountBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);

    return CustomPaint(
      painter: SketchRectPainter(
        color: t.palette.inkAmber,
        strokeWidth: 2,
        seed: 720,
        radius: 8,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            r.scale(12), r.scale(10), r.scale(8), r.scale(10)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconAsset('restore', size: r.scale(28), color: t.palette.inkAmber),
            SizedBox(width: r.scale(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.leaderboardLinkBannerTitle,
                    style: TextStyle(
                      fontFamily: 'Caveat',
                      fontWeight: FontWeight.w700,
                      fontSize: r.scale(22),
                      color: t.palette.inkAmber,
                      height: 1.0,
                    ),
                  ),
                  SizedBox(height: r.scale(2)),
                  Text(
                    l.leaderboardLinkBannerBody,
                    style: TextStyle(
                      fontFamily: 'Kalam',
                      fontSize: r.scale(15),
                      color: t.palette.pencil,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: r.scale(8)),
                  Row(
                    children: [
                      _BannerCta(
                        label: l.leaderboardLinkBannerCta,
                        color: t.palette.inkAmber,
                        seed: 721,
                        onTap: () {
                          ref.read(settingsViewModelProvider).light();
                          // Settings sekmesine geç — index 3
                          ref
                              .read(mainMenuViewModelProvider.notifier)
                              .setTab(3);
                        },
                      ),
                      SizedBox(width: r.scale(8)),
                      _BannerCta(
                        label: l.leaderboardLinkBannerDismiss,
                        color: t.palette.pencilFaded,
                        seed: 722,
                        onTap: () {
                          ref.read(settingsViewModelProvider).selection();
                          // ignore: discarded_futures
                          ref
                              .read(linkBannerDismissedProvider.notifier)
                              .markDismissed();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCta extends StatelessWidget {
  final String label;
  final Color color;
  final int seed;
  final VoidCallback onTap;
  const _BannerCta({
    required this.label,
    required this.color,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: r.value(phone: 32.0, tablet: 38.0),
        child: CustomPaint(
          painter: SketchRectPainter(
              color: color, strokeWidth: 1.5, seed: seed, radius: 5),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: r.scale(12)),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.scale(18),
                  color: color,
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

/// Leaderboard üst tab selector — Classic / Flash arasında geçiş.
/// Flash sekmesi unlock olmadıysa (highScore < eşik) disabled görünür.
class _LeaderboardModeTabs extends ConsumerWidget {
  const _LeaderboardModeTabs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final mode = ref.watch(leaderboardModeProvider);
    final highScore = ref.watch(highScoreProvider);
    final flashUnlocked = highScore >= UnlockThresholds.flashMath;

    return Row(
      children: [
        Expanded(
          child: _ModeTab(
            label: l.leaderboardModeClassic,
            active: mode == LeaderboardMode.classic,
            disabled: false,
            seed: 730,
            onTap: () => ref
                .read(leaderboardModeProvider.notifier)
                .set(LeaderboardMode.classic),
          ),
        ),
        SizedBox(width: r.scale(8)),
        Expanded(
          child: _ModeTab(
            label: l.leaderboardModeFlash,
            active: mode == LeaderboardMode.flash,
            disabled: !flashUnlocked,
            seed: 731,
            // Locked durumda lock ikonu sağda
            trailingLock: !flashUnlocked,
            onTap: flashUnlocked
                ? () => ref
                    .read(leaderboardModeProvider.notifier)
                    .set(LeaderboardMode.flash)
                : null,
          ),
        ),
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool active;
  final bool disabled;
  final bool trailingLock;
  final int seed;
  final VoidCallback? onTap;
  const _ModeTab({
    required this.label,
    required this.active,
    required this.disabled,
    required this.seed,
    this.trailingLock = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = disabled
        ? t.palette.pencilFaded
        : active
            ? t.palette.inkAmber
            : t.palette.pencil;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: r.value(phone: 44.0, tablet: 52.0),
        child: CustomPaint(
          painter: SketchRectPainter(
            color: color,
            strokeWidth: active ? 2.5 : 1.8,
            seed: seed,
            doubleStroke: active,
            radius: 7,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: r.scale(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingLock) ...[
                  IconAsset('lock', size: r.scale(18), color: color),
                  SizedBox(width: r.scale(6)),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: r.value(phone: 22.0, tablet: 28.0),
                    color: color,
                    height: 1.0,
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
