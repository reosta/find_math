import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:find_math/l10n/generated/app_localizations.dart';

/// Lokal bildirim sistemi — günlük hatırlatma + streak break uyarısı.
///
/// **Tip 1 (günlük)**: Kullanıcının seçtiği saatte (default 19:00) sonraki
/// 7 gün için ayrı schedule. Her gün için mesaj rotasyonu (`dayOfYear % N`)
/// ile belirlenir — kullanıcılar arasında deterministik (aynı günde herkes
/// aynı mesajı alır) ama günden güne değişir.
///
/// **Tip 2 (streak break)**: Son oyundan 2 gün sonrası için ayrı schedule.
/// Her oyun bittiğinde `rescheduleStreakBreak` çağrılır — kullanıcı oynadıkça
/// schedule ileri ötelenir; kullanıcı 2 gün gelmez ise tetiklenir.
///
/// Init: `tz_data.initializeTimeZones()` + Android/iOS init settings.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Schedule ID aralıkları:
  /// - 1000-1006: günlük (sonraki 7 gün)
  /// - 2000: streak break
  static const _dailyIdBase = 1000;
  static const _streakBreakId = 2000;
  static const _channelId = 'find_math_daily';
  static const _channelName = 'Daily Reminders';
  static const _channelDesc = 'Daily play reminders + streak break warnings';

  /// Mesaj havuz boyutları (ARB'deki notifDaily0..7 ve notifStreak0..3)
  static const _dailyMessageCount = 8;
  static const _streakMessageCount = 4;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: false, // permission'ı kullanıcı isteyince alırız
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
      );
      // Notification channel'ı açıkça oluştur — bazı ROM'lar (MIUI, EMUI)
      // implicit channel oluşmadığı sürece bildirimi yutuyor.
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        await androidImpl.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.defaultImportance,
          ),
        );
      }
      _initialized = true;
    } catch (_) {
      // Init fail olursa tüm metodlar no-op çalışır
    }
  }

  /// Permission iste — settings toggle açıldığında çağrılır.
  /// Reddedilirse [false] döner, caller toggle'ı kapalı tutmalı.
  Future<bool> requestPermission() async {
    if (!_initialized) return false;
    try {
      // iOS
      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl != null) {
        final granted = await iosImpl.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        if (granted == false) return false;
      }
      // Android 13+
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        final granted = await androidImpl.requestNotificationsPermission();
        if (granted == false) return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Tüm schedule'ları temizle.
  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Sonraki 7 gün için günlük hatırlatma schedule et.
  /// Her gün için ayrı mesaj (rotasyon: `dayOfYear % 8`).
  Future<void> scheduleDailyReminders({
    required int hour,
    required int minute,
    required String displayName,
    required AppLocalizations l,
  }) async {
    if (!_initialized) return;
    try {
      // Önce eski daily schedule'ları temizle (streak break dokunulmaz)
      for (var i = 0; i < 7; i++) {
        await _plugin.cancel(_dailyIdBase + i);
      }

      final now = tz.TZDateTime.now(tz.local);
      for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
        var scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        ).add(Duration(days: dayOffset));
        // Bugünün saati zaten geçmişse yarına atla (offset 0 için)
        if (scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
        // Her güne ayrı bir mesaj
        final messageIdx = scheduled.day % _dailyMessageCount;
        final body = _dailyMessage(messageIdx, displayName, l);
        await _schedule(
          id: _dailyIdBase + dayOffset,
          title: l.notifAppTitle,
          body: body,
          scheduled: scheduled,
        );
      }
    } catch (_) {}
  }

  /// Streak break uyarısı — son oyundan 2 gün sonra tetiklenir.
  /// Her oyun bittiğinde caller `lastPlayedAt` ile re-schedule eder; kullanıcı
  /// oynadıkça hedef tarih ileri öteler. Kullanıcı 2 gün gelmezse fire eder.
  Future<void> rescheduleStreakBreak({
    required DateTime lastPlayedAt,
    required String displayName,
    required AppLocalizations l,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(_streakBreakId);
      final target = tz.TZDateTime.from(
          lastPlayedAt.add(const Duration(days: 2)), tz.local);
      // Geçmiş tarih → schedule etme
      if (target.isBefore(tz.TZDateTime.now(tz.local))) return;
      // 4 mesajdan rastgele biri (gün bazlı deterministik)
      final messageIdx = target.day % _streakMessageCount;
      final body = _streakMessage(messageIdx, displayName, l);
      await _schedule(
        id: _streakBreakId,
        title: l.notifAppTitle,
        body: body,
        scheduled: target,
      );
    } catch (_) {}
  }

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduled,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // exactAllowWhileIdle — Doze mode'da bile fire eder (MIUI/EMUI gibi
      // agresif battery yönetimi olan ROM'larda kritik). SCHEDULE_EXACT_ALARM
      // permission'ı manifest'te zaten var; Android 13+'da runtime onay
      // istenir ama 12 ve altında otomatik granted.
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  String _dailyMessage(int idx, String name, AppLocalizations l) {
    switch (idx) {
      case 0: return l.notifDaily0(name);
      case 1: return l.notifDaily1(name);
      case 2: return l.notifDaily2(name);
      case 3: return l.notifDaily3(name);
      case 4: return l.notifDaily4(name);
      case 5: return l.notifDaily5(name);
      case 6: return l.notifDaily6(name);
      default: return l.notifDaily7(name);
    }
  }

  String _streakMessage(int idx, String name, AppLocalizations l) {
    switch (idx) {
      case 0: return l.notifStreak0(name);
      case 1: return l.notifStreak1(name);
      case 2: return l.notifStreak2(name);
      default: return l.notifStreak3(name);
    }
  }
}

/// NotificationService instance — main.dart'ta override edilir.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError(
      'notificationServiceProvider must be overridden in main.dart');
});
