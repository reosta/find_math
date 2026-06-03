import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kDailyLastSolvedAtKey = 'daily_last_solved_at_v2'; // ISO 8601
const _kDailyLastAttemptedDateKey = 'daily_last_attempted_date'; // YYYYMMDD (analytics)

/// Daily challenge state.
///
/// **Cooldown mantığı**: kullanıcı puzzle'ı çözdüğü andan itibaren 24 saat
/// geçtikten sonra yeni puzzle'a erişebilir (UTC takvim günü değil — gerçek
/// 24 saatlik geri sayım). Çözmediyse: puzzle her zaman açık.
///
/// **Puzzle seed**: deterministik, UTC takvim günü bazlı (herkes aynı puzzle'ı
/// görür → adil leaderboard). Cooldown sadece tek bir kullanıcının yeniden
/// çözmesini engeller; puzzle kendisi gün başında değişir.
class DailyChallengeState {
  /// En son ne zaman çözüldü (UTC). null = hiç çözülmemiş.
  final DateTime? lastSolvedAt;
  /// En son hangi tarihte denedi (analytics için). YYYYMMDD UTC.
  final int? lastAttemptedCode;

  const DailyChallengeState({
    this.lastSolvedAt,
    this.lastAttemptedCode,
  });

  /// Deterministik puzzle seed — bugünün UTC tarih kodu.
  /// Hem solver hem dailyChallenge attempt analytics için kullanılır.
  int get seed {
    final now = DateTime.now().toUtc();
    return now.year * 10000 + now.month * 100 + now.day;
  }

  /// Cooldown aktif mi? Son çözümden 24 saat geçmedi.
  bool get isOnCooldown {
    if (lastSolvedAt == null) return false;
    final elapsed = DateTime.now().difference(lastSolvedAt!);
    return elapsed.inSeconds < 24 * 3600;
  }

  /// Yeni puzzle'a kalan süre. null = cooldown'da değil (puzzle hazır).
  Duration? get timeUntilNext {
    if (lastSolvedAt == null) return null;
    final next = lastSolvedAt!.add(const Duration(hours: 24));
    final remaining = next.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }

  /// Bugün denendi mi (analytics).
  bool get isAttemptedToday => lastAttemptedCode == seed;
}

class DailyChallengeNotifier extends Notifier<DailyChallengeState> {
  @override
  DailyChallengeState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_kDailyLastSolvedAtKey);
    DateTime? parsed;
    if (raw != null && raw.isNotEmpty) {
      parsed = DateTime.tryParse(raw);
    }
    return DailyChallengeState(
      lastSolvedAt: parsed,
      lastAttemptedCode: prefs.getInt(_kDailyLastAttemptedDateKey),
    );
  }

  Future<void> markAttempted() async {
    final code = _todayCode();
    state = DailyChallengeState(
      lastSolvedAt: state.lastSolvedAt,
      lastAttemptedCode: code,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kDailyLastAttemptedDateKey, code);
  }

  Future<void> markSolved() async {
    final now = DateTime.now();
    final code = _todayCode();
    state = DailyChallengeState(
      lastSolvedAt: now,
      lastAttemptedCode: code,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kDailyLastSolvedAtKey, now.toIso8601String());
    await prefs.setInt(_kDailyLastAttemptedDateKey, code);
  }

  /// Bugünün YYYYMMDD kodu (UTC) — analytics için.
  static int _todayCode() {
    final now = DateTime.now().toUtc();
    return now.year * 10000 + now.month * 100 + now.day;
  }
}

final dailyChallengeProvider =
    NotifierProvider<DailyChallengeNotifier, DailyChallengeState>(
  DailyChallengeNotifier.new,
);
