import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/has_played_provider.dart';
import 'package:find_math/core/providers/locale_provider.dart';
import 'package:find_math/core/providers/premium_provider.dart';
import 'package:find_math/features/settings/model/settings_state.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';

/// Firebase Analytics instance.
final analyticsProvider = Provider<FirebaseAnalytics>(
  (ref) => FirebaseAnalytics.instance,
);

/// Tek-satır event log helper'ı (CLAUDE.md §7.7 sonrası).
/// Tüm fonksiyonlar **fire-and-forget** — Future dönmez; analytics fail olursa
/// (network, init hatası) sessizce yutulur.
///
/// Event şemaları:
/// - `game_started` { mode, base_difficulty }
/// - `game_ended` { mode, won, score, correct_count, wrong_count, best_streak,
///                  duration_sec, final_difficulty }
/// - `puzzle_solved` { difficulty, solution_count, hint_used, attempt_count,
///                     elapsed_sec }
/// - `puzzle_failed` { difficulty, solution_count, attempt_count, elapsed_sec,
///                     reason, too_hard }   // K2: too_hard = elapsed >= 60s
/// - `hint_used` { source, score_at_use, difficulty }
/// - `skip_used` { source, skips_remaining, difficulty }
/// - `daily_challenge` { action }   // started | solved
class Analytics {
  Analytics._();

  /// User property'leri set eder. Game başında bir kez çağrılır.
  /// Analytics dashboard'da segmentasyon için kullanılır.
  ///
  /// Not: `dynamic ref` parametresi — aynı API hem Riverpod `Ref` (Notifier'lar)
  /// hem `WidgetRef` (UI) ile çalışsın diye. İkisinin de `read(provider)`
  /// imzası aynı, runtime'da resolve olur.
  static void syncUserProps(dynamic ref) {
    final fa = ref.read(analyticsProvider);
    // Cast: `dynamic ref` üzerinden gelen değerlerin tipi belirsiz olur,
    // enum extension getter'ları (`.name`) dynamic'te resolve olamaz. Burada
    // her değeri typed cast ediyoruz ki extension'lar düzgün çağrılsın.
    final settings = ref.read(settingsViewModelProvider) as SettingsState;
    final locale = ref.read(localeProvider) as Locale;
    final hasPlayed = ref.read(hasPlayedProvider) as bool;
    final premium = ref.read(premiumProvider) as bool;
    // Firebase uid (anon ya da bağlı). null ise sessizce atla — bir sonraki
    // gameStarted'da auth gelmiş olur.
    final uid = ref.read(uidProvider) as String?;
    _safe(() async {
      // user_id: Analytics event'lerini Firestore uid'siyle ilişkilendir
      // (cross-session funnel, retention segmentasyonu için).
      if (uid != null && uid.isNotEmpty) {
        await fa.setUserId(id: uid);
      }
      await fa.setUserProperty(
          name: 'base_difficulty', value: settings.baseDifficulty.name);
      await fa.setUserProperty(name: 'locale', value: locale.languageCode);
      await fa.setUserProperty(
          name: 'has_played', value: hasPlayed ? 'true' : 'false');
      await fa.setUserProperty(
          name: 'is_premium', value: premium ? 'true' : 'false');
    });
  }

  static void gameStarted(
    dynamic ref, {
    required String mode,
    required String baseDifficulty,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'game_started',
          parameters: {
            'mode': mode,
            'base_difficulty': baseDifficulty,
          },
        ));
  }

  static void gameEnded(
    dynamic ref, {
    required String mode,
    required bool won,
    required int score,
    required int correctCount,
    required int wrongCount,
    required int bestStreak,
    required int durationSec,
    required String finalDifficulty,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'game_ended',
          parameters: {
            'mode': mode,
            'won': won ? 1 : 0,
            'score': score,
            'correct_count': correctCount,
            'wrong_count': wrongCount,
            'best_streak': bestStreak,
            'duration_sec': durationSec,
            'final_difficulty': finalDifficulty,
          },
        ));
  }

  static void puzzleSolved(
    dynamic ref, {
    required String difficulty,
    required int solutionCount,
    required bool hintUsed,
    required int attemptCount,
    required int elapsedSec,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'puzzle_solved',
          parameters: {
            'difficulty': difficulty,
            'solution_count': solutionCount,
            'hint_used': hintUsed ? 1 : 0,
            'attempt_count': attemptCount,
            'elapsed_sec': elapsedSec,
          },
        ));
  }

  /// K2: kullanıcı 60 saniye boyunca puzzle'ı bitiremediyse `too_hard=true`.
  /// `reason`: 'skip' (kullanıcı atladı) veya 'lives_exhausted' (oyun bitti).
  static void puzzleFailed(
    dynamic ref, {
    required String difficulty,
    required int solutionCount,
    required int attemptCount,
    required int elapsedSec,
    required String reason,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'puzzle_failed',
          parameters: {
            'difficulty': difficulty,
            'solution_count': solutionCount,
            'attempt_count': attemptCount,
            'elapsed_sec': elapsedSec,
            'reason': reason,
            'too_hard': elapsedSec >= 60 ? 1 : 0,
          },
        ));
  }

  static void hintUsed(
    dynamic ref, {
    required String source, // 'ad' | 'points'
    required int scoreAtUse,
    required String difficulty,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'hint_used',
          parameters: {
            'source': source,
            'score_at_use': scoreAtUse,
            'difficulty': difficulty,
          },
        ));
  }

  static void skipUsed(
    dynamic ref, {
    required String source, // 'normal' | 'ad'
    required int skipsRemaining,
    required String difficulty,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'skip_used',
          parameters: {
            'source': source,
            'skips_remaining': skipsRemaining,
            'difficulty': difficulty,
          },
        ));
  }

  static void dailyChallenge(
    dynamic ref, {
    required String action, // 'started' | 'solved'
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'daily_challenge',
          parameters: {'action': action},
        ));
  }

  /// Restore akışı tamamlandı (Firebase `purchase` event'inden ayrı bir
  /// engagement metric — kaç kullanıcı eski purchase'ını geri yüklüyor?).
  /// `succeeded`: restore sonrası premium aktif oldu mu.
  static void restore(
    dynamic ref, {
    required bool succeeded,
  }) {
    _safe(() => ref.read(analyticsProvider).logEvent(
          name: 'restore_purchase',
          parameters: {
            'succeeded': succeeded ? 1 : 0,
          },
        ));
  }

  static void _safe(Future<void> Function() task) {
    try {
      // ignore: discarded_futures
      task();
    } catch (_) {}
  }
}
