import 'dart:convert';

import 'package:find_math/features/game/model/puzzle.dart';

/// Çözülmüş bir puzzle'ın koleksiyon kaydı.
class CollectionEntry {
  final List<int> numbers; // 4 sayı (orijinal sıra)
  final int target;
  final String exampleSolution;
  final int solutionCount;
  final DateTime solvedAt;

  const CollectionEntry({
    required this.numbers,
    required this.target,
    required this.exampleSolution,
    required this.solutionCount,
    required this.solvedAt,
  });

  /// Aynı puzzle'ın iki kez kayıt edilmemesi için key. Sıralı sayılar + hedef.
  String get key {
    final sorted = [...numbers]..sort();
    return '${sorted.join(",")}|$target';
  }

  /// Puzzle'ın nadirliği — solutionCount'a göre. (Puzzle.rarity ile aynı mantık.)
  PuzzleRarity get rarity {
    if (solutionCount == 1) return PuzzleRarity.epic;
    if (solutionCount <= 3) return PuzzleRarity.rare;
    if (solutionCount <= 8) return PuzzleRarity.uncommon;
    return PuzzleRarity.common;
  }

  Map<String, dynamic> toJson() => {
        'numbers': numbers,
        'target': target,
        'exampleSolution': exampleSolution,
        'solutionCount': solutionCount,
        'solvedAt': solvedAt.toIso8601String(),
      };

  factory CollectionEntry.fromJson(Map<String, dynamic> json) =>
      CollectionEntry(
        numbers: (json['numbers'] as List).cast<int>(),
        target: json['target'] as int,
        exampleSolution: json['exampleSolution'] as String? ?? '',
        solutionCount: json['solutionCount'] as int? ?? 0,
        solvedAt: DateTime.parse(json['solvedAt'] as String),
      );

  static String encodeAll(List<CollectionEntry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());

  static List<CollectionEntry> decodeAll(String raw) {
    if (raw.isEmpty) return const [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => CollectionEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
