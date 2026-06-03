import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/unlock_thresholds.dart';
import 'package:find_math/core/widgets/back_to_exit_scope.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_bottom_nav.dart';
import 'package:find_math/features/collection/view/collection_screen.dart';
import 'package:find_math/features/leaderboard/view/leaderboard_screen.dart';
import 'package:find_math/features/main_menu/view/tabs/menu_tab.dart';
import 'package:find_math/core/providers/notification_prompt_provider.dart';
import 'package:find_math/core/providers/notification_settings_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/features/main_menu/viewmodel/main_menu_view_model.dart';
import 'package:find_math/features/settings/view/settings_screen.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/audio_service.dart';
import 'package:find_math/services/haptic_service.dart';
import 'package:find_math/services/notification_service.dart';

import '../../settings/model/settings_state.dart';

/// Bottom nav shell. Koleksiyon ve sıralama, kullanıcının `highScore`'u eşiği
/// geçene kadar kilitlidir. Lock altında "{score} ★" ipucu görünür.
///
/// **Müzik lifecycle**: ilk menü açılışında başlar (`soundEnabled` ve
/// `musicVolume > 0` ise) ve **/game'e geçişte durmaz** — oyun süresince çalmaya
/// devam eder. Settings'ten ses kapatılınca anında durur, tekrar açılınca anında
/// başlar (`ref.listen` ile reaktif; settings UI yalnızca menüde görünür olduğu
/// için ref.listen tekrar bağlanması yeterli). Menüye dönünce idempotent
/// `startMenuMusic` zaten çalan akışı bozmaz.
class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen> {
  /// Şu an müzik çalmaya çalıştığımız etkili volume (yani settings doğrudan
  /// veya indirekt bunu izliyor). 0 → çalmıyor demek.
  bool _shouldPlayMusic(SettingsState s) =>
      s.soundEnabled && s.musicVolume > 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final s = ref.read(settingsViewModelProvider);
      if (_shouldPlayMusic(s)) {
        // ignore: discarded_futures
        ref.read(audioServiceProvider).startMenuMusic(volume: s.musicVolume);
      }
      // Bildirimler aktifse her menü açılışında schedule yenile
      // (telefon yeniden başladıysa veya 7+ gün geçtiyse schedule uçmuş olabilir).
      _refreshNotificationsIfEnabled();
      // Tutorial sonrası ilk menü açılışında bildirim prompt göster.
      // (Tutorial popup'ları üzerine binmesin diye burada — TutorialScreen'da değil.)
      await _maybeShowNotificationPrompt();
    });
  }

  /// Tutorial bittikten sonra menüye iner inmez **bir kez** "bildirim açalım mı?"
  /// dialog'u. Provider flag'i ile tek seferlik garanti edilir; ileri açılışlarda
  /// hiç tetiklenmez. Kullanıcı zaten bildirim açıksa sessizce atlanır.
  Future<void> _maybeShowNotificationPrompt() async {
    if (!mounted) return;
    if (ref.read(notificationPromptShownProvider)) return;
    // Kullanıcı zaten bildirim açıksa sorma — sadece "shown" işaretle
    if (ref.read(notificationsEnabledProvider)) {
      await ref.read(notificationPromptShownProvider.notifier).markShown();
      return;
    }
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);

    await SketchPopup.show<void>(
      context,
      title: l.notifPromptTitle,
      seed: 954,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.notifPromptBody,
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
              label: l.notifPromptYes,
              primary: true,
              width: r.value(phone: 240.0, tablet: 300.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 24.0, tablet: 28.0),
              seed: 955,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () async {
                ref.read(settingsViewModelProvider).light();
                Navigator.of(ctx).pop();
                await _enableNotificationsFlow();
              },
            ),
            SizedBox(height: r.scale(10)),
            SketchButton(
              label: l.notifPromptNo,
              width: r.value(phone: 240.0, tablet: 300.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 22.0, tablet: 26.0),
              seed: 956,
              tilt: 1,
              color: t.palette.pencilFaded,
              onTap: () {
                ref.read(settingsViewModelProvider).light();
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
    // Cevap ne olursa olsun "soruldu" işaretle (bir daha sorulmasın)
    await ref.read(notificationPromptShownProvider.notifier).markShown();
  }

  Future<void> _enableNotificationsFlow() async {
    if (!mounted) return;
    final notif = ref.read(notificationServiceProvider);
    final granted = await notif.requestPermission();
    if (!granted || !mounted) return;
    await ref.read(notificationsEnabledProvider.notifier).set(true);
    final time = ref.read(notificationTimeProvider);
    final username = ref.read(usernameProvider);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final displayName =
        (username != null && username.isNotEmpty) ? username : l.notifFallbackName;
    await notif.scheduleDailyReminders(
      hour: time.hour,
      minute: time.minute,
      displayName: displayName,
      l: l,
    );
  }

  void _refreshNotificationsIfEnabled() {
    if (!mounted) return;
    if (!ref.read(notificationsEnabledProvider)) return;
    final notif = ref.read(notificationServiceProvider);
    final time = ref.read(notificationTimeProvider);
    final username = ref.read(usernameProvider);
    final l = AppLocalizations.of(context);
    final displayName =
        (username != null && username.isNotEmpty) ? username : l.notifFallbackName;
    // ignore: discarded_futures
    notif.scheduleDailyReminders(
      hour: time.hour,
      minute: time.minute,
      displayName: displayName,
      l: l,
    );
    final lastPlayed = ref.read(lastPlayedAtProvider);
    if (lastPlayed != null) {
      // ignore: discarded_futures
      notif.rescheduleStreakBreak(
        lastPlayedAt: lastPlayed,
        displayName: displayName,
        l: l,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    // Settings değişimine reaktif: soundEnabled veya musicVolume → 0 olunca
    // müzik durur, tekrar > 0 olunca başlar. Volume değişimi de canlı uygulanır.
    ref.listen(settingsViewModelProvider, (prev, next) {
      final audio = ref.read(audioServiceProvider);
      final wasPlaying = prev != null && _shouldPlayMusic(prev);
      final shouldPlay = _shouldPlayMusic(next);
      if (!wasPlaying && shouldPlay) {
        // ignore: discarded_futures
        audio.startMenuMusic(volume: next.musicVolume);
      } else if (wasPlaying && !shouldPlay) {
        // ignore: discarded_futures
        audio.stopMenuMusic();
      } else if (shouldPlay && prev?.musicVolume != next.musicVolume) {
        // ignore: discarded_futures
        audio.setMusicVolume(next.musicVolume);
      }
    });

    final currentIndex = ref.watch(mainMenuViewModelProvider);
    final highScore = ref.watch(highScoreProvider);
    final l = AppLocalizations.of(context);

    final collectionLocked = highScore < UnlockThresholds.collection;
    final leaderboardLocked = highScore < UnlockThresholds.leaderboard;

    final navItems = [
      SketchNavItem(icon: 'home', label: l.navMenu),
      SketchNavItem(
        icon: 'collection',
        label: l.navCollection,
        locked: collectionLocked,
        lockHintLabel: collectionLocked ? '${UnlockThresholds.collection} ★' : null,
      ),
      SketchNavItem(
        icon: 'trophy',
        label: l.navLeaderboard,
        locked: leaderboardLocked,
        lockHintLabel: leaderboardLocked ? '${UnlockThresholds.leaderboard} ★' : null,
      ),
      SketchNavItem(icon: 'settings', label: l.navSettings),
    ];

    return BackToExitScope(
      message: l.pressBackAgainToExit,
      child: PaperPage(
        withMargin: true,
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: currentIndex,
                children: const [
                  MenuTab(),
                  CollectionScreen(),
                  LeaderboardScreen(),
                  SettingsScreen(),
                ],
              ),
            ),
            SketchBottomNav(
              currentIndex: currentIndex,
              onTap: (i) {
                ref.read(settingsViewModelProvider).selection();
                ref.read(mainMenuViewModelProvider.notifier).setTab(i);
              },
              items: navItems,
            ),
          ],
        ),
      ),
    );
  }
}
