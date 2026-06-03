import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kNotifEnabledKey = 'notifications_enabled_v1';
const _kNotifHourKey = 'notification_hour_v1';
const _kNotifMinuteKey = 'notification_minute_v1';
const _kLastPlayedAtKey = 'last_played_at_v1'; // ISO 8601

/// Bildirim aktif mi? Default false (kullanıcı settings'ten açar — opt-in).
class NotificationsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kNotifEnabledKey) ?? false;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kNotifEnabledKey, value);
  }
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsEnabledNotifier, bool>(
        NotificationsEnabledNotifier.new);

/// Bildirim saati. Default 19:00 — Türkiye'de yemek sonrası en yüksek
/// engagement saati (genelde mobil oyun istatistikleri).
class NotificationTimeState {
  final int hour;
  final int minute;
  const NotificationTimeState({required this.hour, required this.minute});
}

class NotificationTimeNotifier extends Notifier<NotificationTimeState> {
  @override
  NotificationTimeState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return NotificationTimeState(
      hour: prefs.getInt(_kNotifHourKey) ?? 19,
      minute: prefs.getInt(_kNotifMinuteKey) ?? 0,
    );
  }

  Future<void> set({required int hour, required int minute}) async {
    state = NotificationTimeState(hour: hour, minute: minute);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kNotifHourKey, hour);
    await prefs.setInt(_kNotifMinuteKey, minute);
  }
}

final notificationTimeProvider =
    NotifierProvider<NotificationTimeNotifier, NotificationTimeState>(
        NotificationTimeNotifier.new);

/// Kullanıcının son oyun bitirme zamanı (DateTime, persistent).
/// Streak break notification'ı bu değer + 2 gün ile schedule edilir.
class LastPlayedAtNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_kLastPlayedAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// Her oyun bittiğinde çağrılır.
  Future<void> markNow() async {
    final now = DateTime.now();
    state = now;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kLastPlayedAtKey, now.toIso8601String());
  }
}

final lastPlayedAtProvider =
    NotifierProvider<LastPlayedAtNotifier, DateTime?>(
        LastPlayedAtNotifier.new);
