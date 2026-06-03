import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kLastGameResultKey = 'last_game_result_v1';

/// Bir oyun bittiğinde (veya çıkışta) yazılır; ResultScreen ve menüdeki
/// "son oyunun" kartı okur. **Persistent**: app kapanıp açılsa da son oyun
/// görünür kalır.
class GameResult {
  final bool won;
  final int score;
  final int correctCount;
  final int wrongCount;
  final int bestStreak;

  const GameResult({
    required this.won,
    required this.score,
    required this.correctCount,
    required this.wrongCount,
    required this.bestStreak,
  });

  Map<String, dynamic> toJson() => {
        'won': won,
        'score': score,
        'correctCount': correctCount,
        'wrongCount': wrongCount,
        'bestStreak': bestStreak,
      };

  factory GameResult.fromJson(Map<String, dynamic> json) => GameResult(
        won: json['won'] as bool? ?? false,
        score: json['score'] as int? ?? 0,
        correctCount: json['correctCount'] as int? ?? 0,
        wrongCount: json['wrongCount'] as int? ?? 0,
        bestStreak: json['bestStreak'] as int? ?? 0,
      );
}

class LastGameResultNotifier extends Notifier<GameResult?> {
  @override
  GameResult? build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_kLastGameResultKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return GameResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> set(GameResult? value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    if (value == null) {
      await prefs.remove(_kLastGameResultKey);
    } else {
      await prefs.setString(_kLastGameResultKey, jsonEncode(value.toJson()));
    }
  }

  Future<void> clear() => set(null);
}

final lastGameResultProvider =
    NotifierProvider<LastGameResultNotifier, GameResult?>(
        LastGameResultNotifier.new);
