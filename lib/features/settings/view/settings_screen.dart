import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';

import 'package:find_math/core/providers/locale_provider.dart';
import 'package:find_math/core/providers/social_sign_in_provider.dart';
import 'package:find_math/core/providers/theme_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/core/widgets/sketch_slider.dart';
import 'package:find_math/core/widgets/sketch_time_picker.dart';
import 'package:find_math/core/providers/notification_settings_provider.dart';
import 'package:find_math/core/providers/premium_provider.dart';
import 'package:find_math/core/providers/flash_high_score_provider.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/core/providers/tutorial_done_provider.dart';
import 'package:find_math/core/providers/tutorial_provider.dart';
import 'package:find_math/core/providers/username_change_provider.dart';
import 'package:find_math/core/widgets/sketch_loading.dart';
import 'package:find_math/services/account_service.dart';
import 'package:find_math/services/analytics_service.dart';
import 'package:find_math/services/auth_service.dart';
import 'package:find_math/services/iap_service.dart';
import 'package:find_math/services/notification_service.dart';
import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

const _appVersion = '1.0.0';

/// Ayarlar sekmesi içeriği. Shell `PaperPage` ve bottom nav'ı sağlar;
/// burada arka plan / üst geri butonu yok. Tek scroll'lı tasarım — bölümler
/// sıralı: dil, görünüm, ses ve titreşim, hesap (Faz B), premium (Faz C),
/// hakkında (privacy / terms / rate us / about / sürüm).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(r.marginX + 14, r.scale(16), r.scale(20), r.scale(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            Transform.rotate(
              angle: -0.018,
              child: Text(
                l.settingsTitle,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.value(phone: 52.0, tablet: 72.0),
                  color: t.palette.pencil,
                  height: 1.0,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: r.value(phone: 220.0, tablet: 320.0),
              height: 8,
              child: CustomPaint(
                painter: SketchLinePainter(
                  color: t.palette.pencil, strokeWidth: 2.5, seed: 121),
              ),
            ),
            SizedBox(height: r.scale(16)),
            // İçerik
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(right: r.scale(8)),
                children: const [
                  _LanguageSection(),
                  _AppearanceSection(),
                  _DifficultySection(),
                  _SoundHapticSection(),
                  _NotificationsSection(),
                  _AccountSection(),
                  _PremiumSection(),
                  _AboutSection(),
                  SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────── Section base ─────────

class _Section extends StatelessWidget {
  final String title;
  final int seed;
  final Widget child;
  const _Section({
    required this.title,
    required this.seed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    return Padding(
      // Sections arası 22→30: section başına frame'lerimiz daha belirgin
      // göründüğü için bölüm sınırı netleşsin.
      padding: EdgeInsets.only(bottom: r.scale(30)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Caveat',
              fontWeight: FontWeight.w700,
              fontSize: r.scale(30),
              color: t.palette.pencil,
              height: 1.0,
            ),
          ),
          // Tam genişlik ayraç — eski 120dp kısa kalıyordu, section sınırı
          // belirsizdi. Şimdi başlık altı bölüm boyunca çizgi.
          SizedBox(
            height: 6,
            child: CustomPaint(
              painter: SketchLinePainter(
                color: t.palette.pencil, strokeWidth: 2, seed: seed),
            ),
          ),
          SizedBox(height: r.scale(12)),
          child,
        ],
      ),
    );
  }
}

// ───────── Dil ─────────

const _languageEntries = <_LangEntry>[
  _LangEntry(Locale('tr'), 'languageTurkish'),
  _LangEntry(Locale('en'), 'languageEnglish'),
  _LangEntry(Locale('es'), 'languageSpanish'),
  _LangEntry(Locale('de'), 'languageGerman'),
  _LangEntry(Locale('fr'), 'languageFrench'),
  _LangEntry(Locale('pt'), 'languagePortuguese'),
  _LangEntry(Locale('ru'), 'languageRussian'),
];

class _LangEntry {
  final Locale locale;
  final String labelKey; // ARB key
  const _LangEntry(this.locale, this.labelKey);
}

String _labelForKey(String key, AppLocalizations l) {
  switch (key) {
    case 'languageTurkish': return l.languageTurkish;
    case 'languageEnglish': return l.languageEnglish;
    case 'languageSpanish': return l.languageSpanish;
    case 'languageGerman': return l.languageGerman;
    case 'languageFrench': return l.languageFrench;
    case 'languagePortuguese': return l.languagePortuguese;
    case 'languageRussian': return l.languageRussian;
    default: return key;
  }
}

String _labelForLocale(Locale loc, AppLocalizations l) {
  for (final e in _languageEntries) {
    if (e.locale.languageCode == loc.languageCode) {
      return _labelForKey(e.labelKey, l);
    }
  }
  return loc.languageCode;
}

class _LanguageSection extends ConsumerWidget {
  const _LanguageSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(localeProvider);

    return _Section(
      title: l.sectionLanguage,
      seed: 200,
      child: _TappableRow(
        label: l.sectionLanguage,
        value: _labelForLocale(current, l),
        seed: 201,
        onTap: () async {
          final settings = ref.read(settingsViewModelProvider);
          if (settings.hapticEnabled) HapticFeedback.lightImpact();
          await SketchPopup.show<void>(
            context,
            title: l.sectionLanguage,
            seed: 600,
            builder: (_) => const _LanguagePickerBody(),
          );
        },
      ),
    );
  }
}

class _LanguagePickerBody extends ConsumerWidget {
  const _LanguagePickerBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(localeProvider);
    final entries = _languageEntries;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          _LanguageRow(
            label: _labelForKey(entries[i].labelKey, l),
            active: entries[i].locale.languageCode == current.languageCode,
            seed: 610 + i,
            onTap: () {
              final settings = ref.read(settingsViewModelProvider);
              if (settings.hapticEnabled) HapticFeedback.selectionClick();
              ref.read(localeProvider.notifier).set(entries[i].locale);
              Navigator.of(context).pop();
            },
          ),
          if (i < entries.length - 1) _RowDivider(seed: 630 + i),
        ],
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  final String label;
  final bool active;
  final int seed;
  final VoidCallback onTap;
  const _LanguageRow({
    required this.label,
    required this.active,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = active ? t.palette.inkBlue : t.palette.pencil;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(12)),
        child: Row(
          children: [
            // Aktif gösterge: dolu sketch daire / pasif: ince halka
            SizedBox(
              width: r.scale(20),
              height: r.scale(20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: active
                    ? CustomPaint(
                        key: ValueKey('on-$seed'),
                        painter: SketchCirclePainter(
                          color: t.palette.inkBlue,
                          strokeWidth: 2,
                          seed: seed,
                          fill: t.palette.inkBlue.withOpacity(0.25),
                        ),
                      )
                    : CustomPaint(
                        key: ValueKey('off-$seed'),
                        painter: SketchCirclePainter(
                          color: t.palette.pencilFaded,
                          strokeWidth: 1.5,
                          seed: seed,
                        ),
                      ),
              ),
            ),
            SizedBox(width: r.scale(14)),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Kalam',
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  fontSize: r.scale(20),
                  color: color,
                ),
              ),
            ),
            if (active)
              IconAsset('check', size: r.scale(20), color: t.palette.inkBlue),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  final int seed;
  const _RowDivider({required this.seed});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return SizedBox(
      height: 6,
      child: CustomPaint(
        painter: SketchLinePainter(
          color: t.palette.pencilFaded, strokeWidth: 1, seed: seed),
      ),
    );
  }
}

// ───────── Görünüm ─────────

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isDark = ref.watch(themeIsDarkProvider);
    return _Section(
      title: l.sectionAppearance,
      seed: 260,
      child: _ToggleRow(
        label: l.darkModeLabel,
        value: isDark,
        seed: 261,
        onChanged: (v) {
          final settings = ref.read(settingsViewModelProvider);
          if (settings.hapticEnabled) HapticFeedback.selectionClick();
          ref.read(themeIsDarkProvider.notifier).set(v);
        },
      ),
    );
  }
}

// ───────── Ses ve titreşim ─────────

class _SoundHapticSection extends ConsumerWidget {
  const _SoundHapticSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(settingsViewModelProvider);
    return _Section(
      title: l.sectionSoundHaptic,
      seed: 280,
      child: Column(
        children: [
          _ToggleRow(
            label: l.soundLabel,
            value: state.soundEnabled,
            seed: 281,
            onChanged: (v) {
              if (state.hapticEnabled) HapticFeedback.selectionClick();
              ref.read(settingsViewModelProvider.notifier).setSound(v);
            },
          ),
          _RowDivider(seed: 282),
          _ToggleRow(
            label: l.hapticLabel,
            value: state.hapticEnabled,
            seed: 283,
            onChanged: (v) {
              ref.read(settingsViewModelProvider.notifier).setHaptic(v);
              if (v) HapticFeedback.lightImpact();
            },
          ),
          _RowDivider(seed: 284),
          const _MusicVolumeRow(),
        ],
      ),
    );
  }
}

/// Menü müziği volume slider satırı. Etiket + sketch slider yan yana.
/// Slider sürüklendiğinde state hem persistent kaydedilir hem de
/// AudioService'in canlı volume'u güncellenir (anında duyulur).
class _MusicVolumeRow extends ConsumerWidget {
  const _MusicVolumeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final volume = ref.watch(
      settingsViewModelProvider.select((s) => s.musicVolume));
    final percent = (volume * 100).round();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.scale(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.musicVolumeLabel,
                  style: TextStyle(
                    fontFamily: 'Kalam',
                    fontSize: r.scale(20),
                    color: t.palette.pencil,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontFamily: 'ArchitectsDaughter',
                  fontSize: r.scale(15),
                  color: t.palette.pencil.withOpacity(0.7),
                ),
              ),
            ],
          ),
          SizedBox(height: r.scale(8)),
          SketchSlider(
            value: volume,
            seed: 285,
            color: t.palette.pencil,
            fillColor: t.palette.inkBlue,
            // MainMenuScreen'in ref.listen'ı volume değişimini canlı yansıtır
            // (start/stop/setVolume kararını orada veriyoruz). Buradan sadece
            // settings state'i güncelle.
            onChanged: (v) =>
                ref.read(settingsViewModelProvider.notifier).setMusicVolume(v),
          ),
        ],
      ),
    );
  }
}

/// Bildirim ayarları — opt-in toggle + saat seçici.
/// Toggle açıldığında permission istenir; reddedilirse toggle kapalı kalır.
/// Saat değişiminde tüm schedule'lar yenilenir.
class _NotificationsSection extends ConsumerWidget {
  const _NotificationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final enabled = ref.watch(notificationsEnabledProvider);
    final time = ref.watch(notificationTimeProvider);

    return _Section(
      title: l.settingsNotificationsLabel,
      seed: 286,
      child: Column(
        children: [
          _ToggleRow(
            label: l.settingsNotificationsLabel,
            value: enabled,
            seed: 287,
            onChanged: (v) => _onToggle(context, ref, v),
          ),
          if (enabled) ...[
            SizedBox(height: Responsive.of(context).scale(8)),
            _NotifTimeRow(time: time),
          ],
        ],
      ),
    );
  }

  Future<void> _onToggle(
      BuildContext context, WidgetRef ref, bool value) async {
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.selectionClick();
    final notif = ref.read(notificationServiceProvider);
    if (value) {
      // Permission iste; reddedilirse toggle kapalı kalsın
      final granted = await notif.requestPermission();
      if (!granted) return;
      await ref.read(notificationsEnabledProvider.notifier).set(true);
      if (!context.mounted) return;
      await _rescheduleAll(context, ref);
    } else {
      await ref.read(notificationsEnabledProvider.notifier).set(false);
      await notif.cancelAll();
    }
  }

  static Future<void> _rescheduleAll(
      BuildContext context, WidgetRef ref) async {
    final notif = ref.read(notificationServiceProvider);
    final time = ref.read(notificationTimeProvider);
    final username = ref.read(usernameProvider);
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    final displayName =
        (username != null && username.isNotEmpty) ? username : l.notifFallbackName;
    await notif.scheduleDailyReminders(
      hour: time.hour,
      minute: time.minute,
      displayName: displayName,
      l: l,
    );
    final lastPlayed = ref.read(lastPlayedAtProvider);
    if (lastPlayed != null) {
      await notif.rescheduleStreakBreak(
        lastPlayedAt: lastPlayed,
        displayName: displayName,
        l: l,
      );
    }
  }
}

class _NotifTimeRow extends ConsumerWidget {
  final NotificationTimeState time;
  const _NotifTimeRow({required this.time});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');

    return Padding(
      padding: EdgeInsets.only(top: 0),
      child: _TappableRow(
        label: l.settingsNotificationsTime,
        value: '$hh:$mm',
        seed: 289,
        onTap: () => _pickTime(context, ref),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.lightImpact();
    final picked = await SketchTimePicker.show(
      context,
      initial: TimeOfDay(hour: time.hour, minute: time.minute),
      seed: 800,
    );
    if (picked == null) return;
    await ref.read(notificationTimeProvider.notifier).set(
          hour: picked.hour,
          minute: picked.minute,
        );
    if (context.mounted) {
      await _NotificationsSection._rescheduleAll(context, ref);
    }
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final int seed;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.seed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.scale(10)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(20),
                color: t.palette.pencil,
              ),
            ),
          ),
          Text(
            value ? l.onLabel : l.offLabel,
            style: TextStyle(
              fontFamily: 'ArchitectsDaughter',
              fontSize: r.scale(15),
              color: t.palette.pencil.withOpacity(0.7),
            ),
          ),
          SizedBox(width: r.scale(12)),
          _SketchToggle(value: value, seed: seed, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SketchToggle extends StatelessWidget {
  final bool value;
  final int seed;
  final ValueChanged<bool> onChanged;
  const _SketchToggle({
    required this.value,
    required this.seed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final w = r.scale(58);
    final h = r.scale(30);
    final thumb = r.scale(22);
    final padding = (h - thumb) / 2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          children: [
            CustomPaint(
              size: Size(w, h),
              painter: SketchRectPainter(
                color: t.palette.pencil,
                strokeWidth: 2,
                seed: seed,
                radius: h / 2,
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              top: padding,
              left: value ? w - thumb - padding : padding,
              width: thumb,
              height: thumb,
              child: CustomPaint(
                painter: SketchCirclePainter(
                  color: t.palette.pencil,
                  strokeWidth: 2,
                  seed: value ? seed + 100 : seed + 200,
                  fill: value ? t.palette.inkGreen : t.palette.paperBg2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────── Hesap (auth, hesap silme, link / unlink) ─────────

class _AccountSection extends ConsumerStatefulWidget {
  const _AccountSection();

  @override
  ConsumerState<_AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<_AccountSection> {
  bool _busy = false;

  Future<void> _signInGoogle(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.lightImpact();
    final service = ref.read(socialSignInServiceProvider);
    setState(() => _busy = true);
    try {
      await service.signInWithGoogle();
      if (!context.mounted) return;
      // BAŞARILI link → iki yönlü merge (cloud→lokal max + lokal→cloud max)
      final restored = await _twoWaySyncWithCloud(ref);
      if (!context.mounted) return;
      _showInfo(context,
          _signInSuccessMessage(l, l.providerGoogle, restored: restored));
    } on CredentialConflictException catch (e) {
      if (!context.mounted) return;
      final ok = await _showConflictDialog(context, ref, l.providerGoogle);
      if (ok == true && context.mounted) {
        try {
          // Lokal user-bound datayı sil — eski anon hesaba ait şeylerin
          // yeni hesaba "miras kalmaması" için. (Conflict-replace: kullanıcı
          // başka hesaba GEÇTİĞİNİ kabul etti, anon ilerlemesi gitsin.)
          await ref.read(accountServiceProvider).clearUserBoundLocalData();
          await service.confirmReplaceWithCredential(e.credential);
          if (!context.mounted) return;
          // Conflict-replace sonrası iki yönlü merge anlamsız (lokal temizlendi);
          // sadece cloud → lokal restore.
          final restored = await _twoWaySyncWithCloud(ref);
          if (!context.mounted) return;
          _showInfo(context,
              _signInSuccessMessage(l, l.providerGoogle, restored: restored));
        } catch (_) {
          if (context.mounted) _showError(context, l.signInError);
        }
      }
    } catch (_) {
      if (context.mounted) _showError(context, l.signInError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInApple(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.lightImpact();
    final service = ref.read(socialSignInServiceProvider);
    setState(() => _busy = true);
    try {
      await service.signInWithApple();
      if (!context.mounted) return;
      final restored = await _twoWaySyncWithCloud(ref);
      if (!context.mounted) return;
      _showInfo(context,
          _signInSuccessMessage(l, l.providerApple, restored: restored));
    } on CredentialConflictException catch (e) {
      if (!context.mounted) return;
      final ok = await _showConflictDialog(context, ref, l.providerApple);
      if (ok == true && context.mounted) {
        try {
          await ref.read(accountServiceProvider).clearUserBoundLocalData();
          await service.confirmReplaceWithCredential(e.credential);
          if (!context.mounted) return;
          final restored = await _twoWaySyncWithCloud(ref);
          if (!context.mounted) return;
          _showInfo(context,
              _signInSuccessMessage(l, l.providerApple, restored: restored));
        } catch (_) {
          if (context.mounted) _showError(context, l.signInError);
        }
      }
    } catch (_) {
      if (context.mounted) _showError(context, l.signInError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// İki yönlü max merge — link sonrası cloud ile lokal arasındaki en iyi
  /// skoru her iki tarafta da aynı seviyeye getirir.
  ///
  /// Senaryolar:
  /// - Cloud > Lokal (kullanıcı eski hesaba sahip, yeni cihaz/install): cloud
  ///   değerleri lokale yazılır → user'a "ilerlemen geri yüklendi" snackbar
  /// - Lokal > Cloud (kullanıcı anonimken yükseldi, sonra eski hesaba bağladı):
  ///   lokal değerleri cloud'a push edilir (`syncBestOnly`) → leaderboard
  ///   yeni yüksek skoru gösterir
  /// - Eşit: hiçbir şey değişmez
  ///
  /// Username: cloud'da varsa lokali günceller (yeni hesap kimliği önemlidir).
  ///
  /// Returns: `true` = lokal değişti (highScore/streak/username yeni), `false`
  /// = lokal zaten güncel. Caller bu bilgiyle snackbar mesajını seçer.
  Future<bool> _twoWaySyncWithCloud(WidgetRef ref) async {
    final svc = ref.read(accountServiceProvider);
    final snap = await svc.fetchCloudSnapshot();
    var localChanged = false;

    // ──── 1) CLOUD → LOKAL (cloud > lokal ise yansıt)
    if (snap != null) {
      if (snap.bestScore > 0) {
        final updated = await ref
            .read(highScoreProvider.notifier)
            .recordIfBest(snap.bestScore);
        if (updated) localChanged = true;
      }
      if (snap.bestStreak > 0) {
        final updated = await ref
            .read(bestStreakProvider.notifier)
            .recordIfBest(snap.bestStreak);
        if (updated) localChanged = true;
      }
      // Flash skor — cloud'da varsa lokal max al.
      if (snap.bestFlashScore > 0) {
        final updated = await ref
            .read(flashHighScoreProvider.notifier)
            .recordIfBest(snap.bestFlashScore);
        if (updated) localChanged = true;
      }
      if (snap.username != null && snap.username!.isNotEmpty) {
        final current = ref.read(usernameProvider);
        if (current != snap.username) {
          await ref.read(usernameProvider.notifier).setSilent(snap.username!);
          localChanged = true;
        }
      }
      // Cross-device flag'ler — cloud'da true ise lokali güncelle (setSilent
      // ile cloud round-trip yapma). Cloud'da null/false ise lokali bozma:
      // kullanıcı offline cihazda yapmış olabilir, sonradan online sync edilir.
      if (snap.tutorialDone == true) {
        final current = ref.read(tutorialDoneProvider);
        if (!current) {
          await ref.read(tutorialDoneProvider.notifier).setSilent(true);
          localChanged = true;
        }
      }
      if (snap.gameTutorialShown == true) {
        final current = ref.read(tutorialShownProvider);
        if (!current) {
          await ref.read(tutorialShownProvider.notifier).setSilent(true);
          localChanged = true;
        }
      }
      if (snap.usernameChangedOnce == true) {
        final current = ref.read(usernameChangedOnceProvider);
        if (!current) {
          await ref
              .read(usernameChangedOnceProvider.notifier)
              .setSilent(true);
          localChanged = true;
        }
      }
    }

    // ──── 2) LOKAL → CLOUD (lokal > cloud ise push)
    // syncBestOnly içinde transaction ile karşılaştırma yapılıyor (sadece
    // local > cloud ise yazar). totals'a dokunmuyor → totalGames şişmez.
    final localScore = ref.read(highScoreProvider);
    if (localScore > 0) {
      final localStreak = ref.read(bestStreakProvider);
      // ignore: discarded_futures
      ref.read(scoreSyncControllerProvider).syncBestOnly(
            score: localScore,
            bestStreak: localStreak > 0 ? localStreak : null,
          );
    }
    // Flash skor da lokal > cloud ise push (recordFlashIfPossible transaction
    // ile cloud'da karşılaştırma yapar, sadece local > cloud ise yazar).
    final localFlash = ref.read(flashHighScoreProvider);
    if (localFlash > 0) {
      // ignore: discarded_futures
      ref
          .read(scoreSyncControllerProvider)
          .recordFlashIfPossible(score: localFlash);
    }
    // Cross-device flag'leri lokal → cloud (lokalde true ama cloud'da false
    // ise yansıt — offline'da set edilmiş olabilir).
    if (ref.read(tutorialDoneProvider) && snap?.tutorialDone != true) {
      // ignore: discarded_futures
      ref
          .read(accountServiceProvider)
          .setProfileFlag('tutorialDone', true);
    }
    if (ref.read(tutorialShownProvider) && snap?.gameTutorialShown != true) {
      // ignore: discarded_futures
      ref
          .read(accountServiceProvider)
          .setProfileFlag('gameTutorialShown', true);
    }
    if (ref.read(usernameChangedOnceProvider) &&
        snap?.usernameChangedOnce != true) {
      // ignore: discarded_futures
      ref
          .read(accountServiceProvider)
          .setProfileFlag('usernameChangedOnce', true);
    }

    return localChanged;
  }

  /// Sign-in başarı snackbar mesajı — cloud restore'a göre içerik değişir.
  String _signInSuccessMessage(
    AppLocalizations l,
    String providerLabel, {
    required bool restored,
  }) =>
      restored
          ? l.signInSuccessWithRestoreSnack(providerLabel)
          : l.signInSuccessSnack(providerLabel);

  /// "Mevcut ilerlemen kaybolacak" onay dialog'u — `true` = kullanıcı geçişi
  /// onayladı, `false`/null = iptal.
  Future<bool?> _showConflictDialog(
    BuildContext context,
    WidgetRef ref,
    String providerLabel,
  ) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    return SketchPopup.show<bool>(
      context,
      title: l.signInConflictTitle,
      seed: 310,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.signInConflictBody(providerLabel),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(17),
                color: t.palette.pencil,
                height: 1.4,
              ),
            ),
            SizedBox(height: r.scale(20)),
            // "Burada kal" (primary, recommended) — kullanıcı yanlışlıkla
            // ilerlemesini kaybetmesin diye varsayılan vurgulu.
            SketchButton(
              label: l.signInConflictKeep,
              primary: true,
              width: r.value(phone: 260.0, tablet: 320.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 22.0, tablet: 26.0),
              seed: 311,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () {
                final s = ref.read(settingsViewModelProvider);
                if (s.hapticEnabled) HapticFeedback.lightImpact();
                Navigator.of(ctx).pop(false);
              },
            ),
            SizedBox(height: r.scale(10)),
            // "Geç ve kaybet" (destructive, ikincil)
            SketchButton(
              label: l.signInConflictReplace,
              width: r.value(phone: 260.0, tablet: 320.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 20.0, tablet: 24.0),
              seed: 312,
              tilt: 1,
              color: t.palette.inkRed,
              onTap: () {
                final s = ref.read(settingsViewModelProvider);
                if (s.hapticEnabled) HapticFeedback.mediumImpact();
                Navigator.of(ctx).pop(true);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showError(BuildContext context, String msg) {
    final t = AppTheme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: 'Kalam')),
      backgroundColor: t.palette.inkRed,
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _showInfo(BuildContext context, String msg) {
    final t = AppTheme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: const TextStyle(fontFamily: 'Kalam', fontWeight: FontWeight.w700)),
      backgroundColor: t.palette.inkGreen,
      behavior: SnackBarBehavior.floating,
    ));
  }

  /// Hesap silme akışı tek giriş noktası: onay dialog → silme → reauth gerekirse
  /// kullanıcıya credential yenileme prompt'u → tekrar silme → splash'e dön.
  Future<void> _onDeleteAccount(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final s = ref.read(settingsViewModelProvider);
    if (s.hapticEnabled) HapticFeedback.mediumImpact();
    final providerId = ref.read(linkedProviderIdProvider);
    final providerLabel = providerId == 'google.com'
        ? l.providerGoogle
        : providerId == 'apple.com'
            ? l.providerApple
            : null;
    // 1) Onay dialog
    final confirmed = await _showDeleteConfirmDialog(
      context, providerLabel);
    if (confirmed != true || !context.mounted) return;
    setState(() => _busy = true);
    await _performDelete(context);
    if (mounted) setState(() => _busy = false);
  }

  /// Asıl silme — reauth gerekirse tek seferlik retry yapar.
  Future<void> _performDelete(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final account = ref.read(accountServiceProvider);
    final social = ref.read(socialSignInServiceProvider);
    try {
      await account.deleteAccount();
    } on ReauthRequiredException catch (e) {
      // Linked user → "tekrar Google/Apple ile imzala" prompt → reauth → retry
      if (!context.mounted) return;
      final ok = await _showReauthDialog(context, e.providerId);
      if (ok != true || !context.mounted) return;
      try {
        if (e.providerId == 'apple.com') {
          await social.reauthenticateApple();
        } else {
          await social.reauthenticateGoogle();
        }
        await account.deleteAccount();
      } catch (_) {
        if (context.mounted) _showError(context, l.deleteAccountError);
        return;
      }
    } catch (_) {
      if (context.mounted) _showError(context, l.deleteAccountError);
      return;
    }
    // Başarılı silme — splash'e dön (yeni anon UID + onboarding tekrar)
    if (!context.mounted) return;
    _showInfo(context, l.deleteAccountSuccess);
    // Routing splash → /onboarding/username (yeni anon, username yok)
    context.go('/');
  }

  Future<bool?> _showDeleteConfirmDialog(
      BuildContext context, String? providerLabel) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final body = providerLabel == null
        ? l.deleteAccountConfirmBodyAnon
        : l.deleteAccountConfirmBodyLinked(providerLabel);
    return SketchPopup.show<bool>(
      context,
      title: l.deleteAccountConfirmTitle,
      seed: 360,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              body,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(17),
                color: t.palette.pencil,
                height: 1.4,
              ),
            ),
            SizedBox(height: r.scale(20)),
            // Vazgeç primary, sil kırmızı destructive — yanlış tapı önle
            SketchButton(
              label: l.deleteAccountConfirmCancel,
              primary: true,
              width: r.value(phone: 260.0, tablet: 320.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 22.0, tablet: 26.0),
              seed: 361,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () {
                final s = ref.read(settingsViewModelProvider);
                if (s.hapticEnabled) HapticFeedback.lightImpact();
                Navigator.of(ctx).pop(false);
              },
            ),
            SizedBox(height: r.scale(10)),
            SketchButton(
              label: l.deleteAccountConfirmDelete,
              width: r.value(phone: 260.0, tablet: 320.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 20.0, tablet: 24.0),
              seed: 362,
              tilt: 1,
              color: t.palette.inkRed,
              onTap: () {
                final s = ref.read(settingsViewModelProvider);
                if (s.hapticEnabled) HapticFeedback.heavyImpact();
                Navigator.of(ctx).pop(true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showReauthDialog(BuildContext context, String? providerId) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final providerLabel = providerId == 'apple.com'
        ? l.providerApple
        : l.providerGoogle;
    return SketchPopup.show<bool>(
      context,
      title: l.deleteAccountReauthTitle,
      seed: 365,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.deleteAccountReauthBody(providerLabel),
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
              label: l.deleteAccountReauthContinue,
              primary: true,
              width: r.value(phone: 260.0, tablet: 320.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 22.0, tablet: 26.0),
              seed: 366,
              tilt: -1,
              color: t.palette.inkBlue,
              onTap: () {
                final s = ref.read(settingsViewModelProvider);
                if (s.hapticEnabled) HapticFeedback.lightImpact();
                Navigator.of(ctx).pop(true);
              },
            ),
            SizedBox(height: r.scale(10)),
            SketchButton(
              label: l.deleteAccountConfirmCancel,
              width: r.value(phone: 260.0, tablet: 320.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 20.0, tablet: 24.0),
              seed: 367,
              tilt: 1,
              color: t.palette.pencilFaded,
              onTap: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editUsername(BuildContext context, WidgetRef ref) async {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final current = ref.read(usernameProvider) ?? '';
    final controller = TextEditingController(text: current);
    String? error;

    await SketchPopup.show<void>(
      context,
      title: l.usernameLabel,
      seed: 305,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.symmetric(vertical: r.scale(8)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: r.scale(56),
                child: Stack(children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: SketchRectPainter(
                          color: t.palette.pencil,
                          strokeWidth: 2,
                          seed: 306,
                          radius: 6,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.scale(12)),
                    child: TextField(
                      controller: controller,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(16),
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                      ],
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(28),
                        color: t.palette.inkBlue,
                      ),
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ]),
              ),
              SizedBox(height: r.scale(8)),
              Text(
                error ?? l.usernameRules,
                style: TextStyle(
                  fontFamily: 'Kalam',
                  fontSize: r.scale(15),
                  color: error != null
                      ? t.palette.inkRed
                      : t.palette.pencil.withOpacity(0.7),
                ),
              ),
              SizedBox(height: r.scale(16)),
              SketchButton(
                label: l.usernameContinue,
                primary: true,
                width: r.value(phone: 200.0, tablet: 240.0),
                height: r.value(phone: 52.0, tablet: 60.0),
                fontSize: r.value(phone: 22.0, tablet: 26.0),
                seed: 307,
                tilt: -1,
                color: t.palette.inkGreen,
                onTap: () async {
                  final v = controller.text.trim();
                  if (!UsernameNotifier.isValid(v)) {
                    setState(() => error = l.usernameInvalid);
                    return;
                  }
                  // Aynı değer girildiyse flag set etme — kullanıcı yanlışlıkla
                  // edit aç-kapat yapmış olabilir.
                  final original = ref.read(usernameProvider);
                  await ref.read(usernameProvider.notifier).set(v);
                  if (v != original) {
                    await ref
                        .read(usernameChangedOnceProvider.notifier)
                        .markChanged();
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final username = ref.watch(usernameProvider);
    final providerId = ref.watch(linkedProviderIdProvider);
    final social = ref.read(socialSignInServiceProvider);

    final isLinked = providerId != null;
    final providerLabel = providerId == 'google.com'
        ? l.providerGoogle
        : providerId == 'apple.com'
            ? l.providerApple
            : null;

    // Username bir kez değiştirilebilir — flag true ise edit kilitli.
    // Onboarding'deki ilk set bu flag'i tetiklemez; sadece settings edit
    // tetikler. Bkz. `username_change_provider.dart`.
    final usernameChanged = ref.watch(usernameChangedOnceProvider);

    return _Section(
      title: l.sectionAccount,
      seed: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Username row — frame içinde, sağda pencil veya kilit ikon. Kilitliyse
          // disabled stil (pencilFaded frame + label + ikon) ve tap çalışmaz.
          _TappableRow(
            label: l.usernameLabel,
            value: username ?? '—',
            seed: 303,
            disabled: usernameChanged,
            onTap: usernameChanged ? null : () => _editUsername(context, ref),
            trailing: IconAsset(
              usernameChanged ? 'lock' : 'pencil',
              size: r.scale(22),
              color: usernameChanged
                  ? t.palette.pencilFaded
                  : t.palette.inkBlue,
            ),
          ),
          // Kilitli durumda hint metni
          if (usernameChanged)
            Padding(
              padding: EdgeInsets.only(
                  left: r.scale(2), top: r.scale(6)),
              child: Text(
                l.usernameChangeUsedHint,
                style: TextStyle(
                  fontFamily: 'Kalam',
                  fontSize: r.scale(15),
                  color: t.palette.pencil.withOpacity(0.7),
                ),
              ),
            ),
          if (isLinked) ...[
            SizedBox(height: r.scale(8)),
            // Linked banner
            Padding(
              padding: EdgeInsets.symmetric(vertical: r.scale(6)),
              child: Row(
                children: [
                  IconAsset('check', size: r.scale(20), color: t.palette.inkGreen),
                  SizedBox(width: r.scale(8)),
                  Expanded(
                    child: Text(
                      l.settingsAccountSignedInAs(providerLabel ?? '—'),
                      style: TextStyle(
                        fontFamily: 'Kalam',
                        fontSize: r.scale(16),
                        color: t.palette.pencil,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Sign out yerine "hesabımı sil" — casual oyun akışında sign out
            // belirsiz fayda + lokal data tutarsızlığı çıkartıyordu. Linked
            // user farklı hesaba geçmek isterse zaten link conflict ile
            // başka Google/Apple hesabı seçebilir.
            SizedBox(height: r.scale(12)),
          ] else ...[
            SizedBox(height: r.scale(8)),
            Text(
              l.accountDescription,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(16),
                color: t.palette.pencil.withOpacity(0.7),
              ),
            ),
            SizedBox(height: r.scale(14)),
            // Sign-in busy iken butonlar yerine sketch loading — kullanıcı
            // "bağlanıyor" görmezse UI donmuş gibi hissediyordu (Firebase
            // background'da çalışırken UI feedback sıfırdı).
            if (_busy)
              Padding(
                padding: EdgeInsets.symmetric(vertical: r.scale(20)),
                child: Center(
                  child: SketchLoading(
                    label: l.connectingLoader,
                    color: t.palette.inkBlue,
                    iconSize: r.value(phone: 28.0, tablet: 36.0),
                    fontSize: r.scale(22),
                  ),
                ),
              )
            else ...[
              SketchButton(
                label: l.signInWithGoogle,
                width: r.value(phone: 280.0, tablet: 360.0),
                height: r.value(phone: 56.0, tablet: 64.0),
                fontSize: r.value(phone: 22.0, tablet: 26.0),
                seed: 301,
                tilt: -1,
                color: t.palette.inkBlue,
                onTap: () => _signInGoogle(context),
                leading: IconAsset("google"),
              ),
              if (social.isAppleAvailable) ...[
                SizedBox(height: r.scale(10)),
                SketchButton(
                  label: l.signInWithApple,
                  width: r.value(phone: 280.0, tablet: 360.0),
                  height: r.value(phone: 56.0, tablet: 64.0),
                  fontSize: r.value(phone: 22.0, tablet: 26.0),
                  seed: 302,
                  tilt: 1,
                  color: t.palette.pencil,
                  onTap: () => _signInApple(context),
                  leading: IconAsset("apple"),
                ),
              ],
            ],
            SizedBox(height: r.scale(14)),
          ],
          // Hesap silme — KVKK/GDPR + App Store iOS 5.1.1 zorunluluğu.
          // Her durumda görünür (anon ve linked); küçük destructive buton —
          // Google/Apple butonlarıyla stil tutarlı ama daha küçük + kırmızı
          // çerçeve ile "tehlikeli aksiyon" sinyali. Eski underline text
          // versiyonu UX olarak zayıftı (hyperlink mi buton mu belirsiz).
          SizedBox(height: r.scale(4)),
          SketchButton(
            label: l.deleteAccountLabel,
            width: r.value(phone: 220.0, tablet: 280.0),
            height: r.value(phone: 48.0, tablet: 54.0),
            fontSize: r.value(phone: 18.0, tablet: 22.0),
            seed: 305,
            tilt: 1,
            color: _busy ? t.palette.pencilFaded : t.palette.inkRed,
            onTap: _busy ? null : () => _onDeleteAccount(context),
          ),
        ],
      ),
    );
  }
}

// ───────── Premium (Faz C placeholder) ─────────

/// Aktif busy akışı — UI loader metnini ve haptic'i seçer.
enum _PremiumBusyKind { purchasing, restoring }

/// Premium section — gerçek IAP entegrasyonu.
/// Premium aktifse: yeşil "premium aktif" rozeti + teşekkür mesajı.
/// Aktif değilse: "reklamları kaldır {price}" satın al butonu + "geri yükle" linki.
/// IapService callback'leri snackbar ile UI'a feedback verir.
class _PremiumSection extends ConsumerStatefulWidget {
  const _PremiumSection();

  @override
  ConsumerState<_PremiumSection> createState() => _PremiumSectionState();
}

class _PremiumSectionState extends ConsumerState<_PremiumSection> {
  /// İki ayrı busy hâli — UI'da hangi loader metnini göstereceğimizi seçeriz.
  /// `_busyKind` null = ne purchase ne restore akışı aktif.
  _PremiumBusyKind? _busyKind;
  bool get _busy => _busyKind != null;

  /// Restore başlamadan önce premium durumunu tut — restore tamamlandığında
  /// premium false → true geçişi olduysa "geri yüklendi" snackbar göster.
  /// (Aksi halde: premium yine false → "restore edilecek bir şey yok".)
  bool _premiumAtRestoreStart = false;

  /// IapService referansını state field'ında tut — `dispose()` içinde
  /// `ref.read` Riverpod 3.x'te güvensiz (widget unmounted oluyor). Field ile
  /// callback'leri null'larken provider'a tekrar erişmeden temizleyebiliyoruz.
  IapService? _iap;

  @override
  void initState() {
    super.initState();
    // Settings ekranına girince fiyatı tazele (store'dan canlı)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // ignore: discarded_futures
      ref.read(iapServiceProvider).queryProduct().then((_) {
        if (mounted) setState(() {});
      });
    });
    // IapService callback'lerini bağla. Settings dispose'ta `_iap` field'ı
    // üzerinden null'lanır — memory leak yok, widget unmount olduktan sonra
    // setState çağrısı yapılmaz.
    final iap = ref.read(iapServiceProvider);
    _iap = iap;
    iap.onError = (kind, raw) {
      if (!mounted) return;
      setState(() => _busyKind = null);
      _showSnack(_localizedErrorMessage(kind), isError: true);
    };
    iap.onCanceled = () {
      if (!mounted) return;
      // Kullanıcı store dialog'unu kapattı — sessizce busy'yi sıfırla
      // (snackbar gösterme; cancel kullanıcının iradesi).
      setState(() => _busyKind = null);
    };
    iap.onPending = () {
      if (!mounted) return;
      // iOS Ask to Buy gibi onay bekleyen ödeme. Busy'yi sıfırla, kullanıcıya
      // ne olduğunu söyle (sonsuza kadar bekletme).
      setState(() => _busyKind = null);
      _showSnack(AppLocalizations.of(context).premiumPendingSnack);
    };
    iap.onRestoreFinished = () {
      if (!mounted) return;
      setState(() => _busyKind = null);
      final premiumNow = ref.read(premiumProvider);
      // Premium false→true geçişi: snackbar + analytics. Hiç geçiş olmadıysa
      // "restore edilecek bir şey yok" mesajı.
      if (premiumNow && !_premiumAtRestoreStart) {
        _showSnack(AppLocalizations.of(context).premiumPurchaseSuccess);
        Analytics.restore(ref, succeeded: true);
      } else if (!premiumNow) {
        _showSnack(AppLocalizations.of(context).premiumRestoreEmpty);
        Analytics.restore(ref, succeeded: false);
      }
      // premiumNow && _premiumAtRestoreStart: zaten premium'du, restore
      // idempotent → snackbar gösterme.
    };
  }

  @override
  void dispose() {
    // Callback'leri serbest bırak — bu widget unmount olduktan sonra IapService
    // mevcut callback'leri çağırırsa setState attığı için crash riski.
    // `ref.read` burada güvensiz (Riverpod 3.x), bu yüzden initState'te
    // cache'lediğimiz [_iap] field'ı üzerinden temizliyoruz.
    final iap = _iap;
    if (iap != null) {
      iap.onError = null;
      iap.onCanceled = null;
      iap.onPending = null;
      iap.onRestoreFinished = null;
    }
    super.dispose();
  }

  String _localizedErrorMessage(IapErrorKind kind) {
    final l = AppLocalizations.of(context);
    return switch (kind) {
      IapErrorKind.network => l.premiumErrNetwork,
      IapErrorKind.payment => l.premiumErrPayment,
      IapErrorKind.productNotFound => l.premiumErrProductNotFound,
      IapErrorKind.notAllowed => l.premiumErrNotAllowed,
      IapErrorKind.unknown => l.premiumErrUnknown,
    };
  }

  void _showSnack(String message, {bool isError = false}) {
    final t = AppTheme.of(context);
    // Önceki snackbar varsa kaldır — birikme olmasın (peşi sıra event'ler).
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message,
          style: const TextStyle(fontFamily: 'Kalam', fontWeight: FontWeight.w700)),
      backgroundColor: isError ? t.palette.inkRed : t.palette.inkGreen,
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _onBuy() async {
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.lightImpact();
    final iap = ref.read(iapServiceProvider);
    if (!iap.isAvailable) {
      _showSnack(AppLocalizations.of(context).premiumStoreUnavailable,
          isError: true);
      return;
    }
    setState(() => _busyKind = _PremiumBusyKind.purchasing);
    final dialogShown = await iap.purchase();
    // dialog açılmadıysa (offline, product yok vs.) busy sıfırla. Açıldıysa
    // sonuç stream'e düşer (purchased/error/canceled) → callback'ler busy'yi
    // sıfırlar.
    if (!dialogShown && mounted) {
      setState(() => _busyKind = null);
    }
  }

  Future<void> _onRestore() async {
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.lightImpact();
    _premiumAtRestoreStart = ref.read(premiumProvider);
    setState(() => _busyKind = _PremiumBusyKind.restoring);
    await ref.read(iapServiceProvider).restore();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final premium = ref.watch(premiumProvider);
    final iap = ref.read(iapServiceProvider);
    final priceLabel = iap.product?.price ?? '';

    // Premium false → true geçişi: "tebrik" snackbar + busy temizle. Restore
    // path'i `_premiumAtRestoreStart`'la kendi snackbar'ını yönetir, burası
    // sadece doğrudan purchase için.
    ref.listen<bool>(premiumProvider, (prev, next) {
      if (prev == false && next == true && _busy) {
        // Restore akışı snackbar'ı kendi yönetir (success/empty/idempotent).
        if (_busyKind == _PremiumBusyKind.restoring) return;
        setState(() => _busyKind = null);
        _showSnack(l.premiumPurchaseSuccess);
        final settings = ref.read(settingsViewModelProvider);
        if (settings.hapticEnabled) HapticFeedback.mediumImpact();
      }
    });

    // Premium aktif ekran
    if (premium) {
      return _Section(
        title: l.sectionPremium,
        seed: 320,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: r.scale(8)),
          child: Row(
            children: [
              IconAsset('check', size: r.scale(28), color: t.palette.inkGreen),
              SizedBox(width: r.scale(10)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.premiumActiveLabel,
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(26),
                        color: t.palette.inkGreen,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: r.scale(2)),
                    Text(
                      l.premiumActiveHint,
                      style: TextStyle(
                        fontFamily: 'Kalam',
                        fontSize: r.scale(15),
                        color: t.palette.pencil.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Premium pasif ekran — satın al + geri yükle
    final buyLabel = priceLabel.isEmpty
        ? l.premiumBuyButtonNoPrice
        : l.premiumBuyButton(priceLabel);

    return _Section(
      title: l.sectionPremium,
      seed: 320,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.premiumDescription,
            style: TextStyle(
              fontFamily: 'Kalam',
              fontSize: r.scale(16),
              color: t.palette.pencil.withOpacity(0.7),
            ),
          ),
          SizedBox(height: r.scale(14)),
          // Busy iken butonlar yerine SketchLoading — kullanıcı "tıkladım ama
          // ne oluyor" hissetmesin. purchasing vs restoring metin değişir.
          if (_busy)
            Padding(
              padding: EdgeInsets.symmetric(vertical: r.scale(20)),
              child: Center(
                child: SketchLoading(
                  label: _busyKind == _PremiumBusyKind.restoring
                      ? l.premiumRestoringLoader
                      : l.premiumPurchasingLoader,
                  color: t.palette.inkGreen,
                  iconSize: r.value(phone: 28.0, tablet: 36.0),
                  fontSize: r.scale(22),
                ),
              ),
            )
          else ...[
            SketchButton(
              label: buyLabel,
              primary: true,
              width: r.value(phone: 280.0, tablet: 360.0),
              height: r.value(phone: 60.0, tablet: 70.0),
              fontSize: r.value(phone: 22.0, tablet: 26.0),
              seed: 321,
              tilt: -1,
              color: !iap.isAvailable
                  ? t.palette.pencilFaded
                  : t.palette.inkGreen,
              onTap: !iap.isAvailable ? null : _onBuy,
            ),
            SizedBox(height: r.scale(10)),
            SketchButton(
              label: l.restorePurchasesButton,
              width: r.value(phone: 280.0, tablet: 360.0),
              height: r.value(phone: 52.0, tablet: 60.0),
              fontSize: r.value(phone: 20.0, tablet: 24.0),
              seed: 322,
              tilt: 1,
              color: !iap.isAvailable
                  ? t.palette.pencilFaded
                  : t.palette.pencil,
              onTap: !iap.isAvailable ? null : _onRestore,
            ),
          ],
        ],
      ),
    );
  }
}

// ───────── Hakkında ─────────

class _AboutSection extends ConsumerWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final settings = ref.read(settingsViewModelProvider);

    void haptic() {
      if (settings.hapticEnabled) HapticFeedback.lightImpact();
    }

    // _TappableRow + ufak boşluk — _RowDivider yerine kart aralığı.
    // Frame her satır kendi başına net görünüyor, ayraca gerek kalmıyor.
    final rowGap = SizedBox(height: r.scale(8));

    return _Section(
      title: l.sectionAbout,
      seed: 340,
      child: Column(
        children: [
          _TappableRow(
            label: l.privacyPolicyLabel,
            seed: 341,
            onTap: () { haptic(); context.push('/privacy'); },
          ),
          rowGap,
          _TappableRow(
            label: l.termsOfServiceLabel,
            seed: 343,
            onTap: () { haptic(); context.push('/terms'); },
          ),
          rowGap,
          _TappableRow(
            label: l.rateUsLabel,
            seed: 345,
            onTap: () async {
              haptic();
              final review = InAppReview.instance;
              if (await review.isAvailable()) {
                await review.requestReview();
              }
            },
          ),
          rowGap,
          _TappableRow(
            label: l.aboutLabel,
            seed: 347,
            onTap: () { haptic(); context.push('/about'); },
          ),
          SizedBox(height: r.scale(14)),
          Text(
            l.versionLabel(_appVersion),
            style: TextStyle(
              fontFamily: 'ArchitectsDaughter',
              fontSize: r.scale(14),
              color: t.palette.pencil.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tıklanabilir picker/link satırı — SketchRect çerçeve + pressed scale +
/// label + opsiyonel value + chevron. Dil, bildirim saati, hakkında linkleri
/// ve username satırı bu widget'ı kullanır.
///
/// **Tasarım amacı**: Toggle row'larda toggle UI'ı zaten "tıklanabilir"
/// sinyali veriyor; picker/link row'larda sadece sağda chevron vardı, kullanıcı
/// "bu metin mi yoksa buton mu" diye düşünüyordu. Frame içine alarak "buton"
/// hissi netleştirilir, AnimatedScale ile tap feedback eklenir.
class _TappableRow extends StatefulWidget {
  /// Sol taraftaki ana metin.
  final String label;
  /// Sağda chevron'un solundaki opsiyonel değer (örn. "19:00", "Türkçe").
  /// Value `inkBlue` ve Caveat'le vurgulu yazılır; label gibi pencil değildir.
  final String? value;
  /// Çerçeve seed'i (her satır farklı olmalı).
  final int seed;
  final VoidCallback? onTap;
  /// Devre dışı görünüm (kilitli username gibi) — gri renk + tap yok.
  final bool disabled;
  /// Chevron yerine farklı bir trailing widget (örn. pencil/lock ikon).
  /// null ise default ">" gösterir.
  final Widget? trailing;

  const _TappableRow({
    required this.label,
    required this.seed,
    this.value,
    this.onTap,
    this.disabled = false,
    this.trailing,
  });

  @override
  State<_TappableRow> createState() => _TappableRowState();
}

class _TappableRowState extends State<_TappableRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final labelColor =
        widget.disabled ? t.palette.pencilFaded : t.palette.pencil;
    final frameColor =
        widget.disabled ? t.palette.pencilFaded : t.palette.pencil;
    final canTap = !widget.disabled && widget.onTap != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: canTap ? (_) => setState(() => _pressed = true) : null,
      onTapUp: canTap ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: canTap ? () => setState(() => _pressed = false) : null,
      onTap: canTap ? widget.onTap : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: SizedBox(
          height: r.value(phone: 56.0, tablet: 64.0),
          child: CustomPaint(
            painter: SketchRectPainter(
              color: frameColor,
              strokeWidth: widget.disabled ? 1.5 : 1.8,
              seed: widget.seed,
              radius: 7,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: r.scale(14), vertical: r.scale(8)),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontFamily: 'Kalam',
                        fontSize: r.scale(19),
                        color: labelColor,
                      ),
                    ),
                  ),
                  if (widget.value != null) ...[
                    Text(
                      widget.value!,
                      style: TextStyle(
                        fontFamily: 'Caveat',
                        fontWeight: FontWeight.w700,
                        fontSize: r.scale(24),
                        color: widget.disabled
                            ? t.palette.pencilFaded
                            : t.palette.inkBlue,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(width: r.scale(8)),
                  ],
                  widget.trailing ??
                      Text(
                        '›',
                        style: TextStyle(
                          fontFamily: 'Caveat',
                          fontWeight: FontWeight.w700,
                          fontSize: r.scale(28),
                          color: widget.disabled
                              ? t.palette.pencilFaded
                              : t.palette.inkBlue,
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

// ───────── Zorluk ─────────

class _DifficultySection extends ConsumerWidget {
  const _DifficultySection();

  static String _label(Difficulty d, AppLocalizations l) {
    switch (d) {
      case Difficulty.kolay: return l.difficultyEasy;
      case Difficulty.orta: return l.difficultyMedium;
      case Difficulty.zor: return l.difficultyHard;
      case Difficulty.usta: return l.difficultyMaster;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final selected = ref.watch(settingsViewModelProvider).baseDifficulty;
    final settings = ref.read(settingsViewModelProvider);

    return _Section(
      title: l.sectionDifficulty,
      seed: 270,
      child: Wrap(
        spacing: r.scale(8),
        runSpacing: r.scale(8),
        children: [
          for (var i = 0; i < Difficulty.values.length; i++)
            _DifficultyChip(
              label: _label(Difficulty.values[i], l),
              active: Difficulty.values[i] == selected,
              seed: 271 + i,
              onTap: () {
                if (settings.hapticEnabled) HapticFeedback.selectionClick();
                ref
                    .read(settingsViewModelProvider.notifier)
                    .setBaseDifficulty(Difficulty.values[i]);
              },
            ),
        ],
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  final String label;
  final bool active;
  final int seed;
  final VoidCallback onTap;

  const _DifficultyChip({
    required this.label,
    required this.active,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = active ? t.palette.inkBlue : t.palette.pencilFaded;
    final h = r.value(phone: 38.0, tablet: 46.0);
    final fontSize = r.value(phone: 22.0, tablet: 26.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: h,
        child: CustomPaint(
          painter: SketchRectPainter(
            color: color,
            strokeWidth: active ? 2.6 : 1.6,
            seed: seed,
            doubleStroke: active,
            radius: 6,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: r.scale(14)),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  fontSize: fontSize,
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
