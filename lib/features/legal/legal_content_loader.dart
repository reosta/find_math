import 'package:flutter/services.dart' show rootBundle;

/// Privacy / Terms gibi uzun hukuki metinleri asset'ten okuyup mevcut
/// dile göre seçer. Dosya formatı:
///
/// ```
/// <<<LANG:EN>>>
/// [English content]
///
/// <<<LANG:TR>>>
/// [Turkish content]
/// ```
///
/// Marker satırları parse sırasında düşer; sadece bölüm içeriği döner.
/// TR locale → TR bölümü, diğer tüm diller → EN bölümü (Privacy/Terms
/// yalnızca TR + EN'de yazılı; CLAUDE.md §7.5).
class LegalContentLoader {
  static const _markerPattern = r'^<<<LANG:(\w+)>>>\s*$';

  /// `assetPath` örn. `assets/legal/privacy.txt`. `languageCode` örn. `tr`.
  static Future<String> load(String assetPath, String languageCode) async {
    final raw = await rootBundle.loadString(assetPath);
    final sections = _parse(raw);
    final wantTr = languageCode.toLowerCase() == 'tr';
    final key = wantTr ? 'TR' : 'EN';
    return sections[key] ?? sections['EN'] ?? raw.trim();
  }

  static Map<String, String> _parse(String raw) {
    final regex = RegExp(_markerPattern, multiLine: true);
    final matches = regex.allMatches(raw).toList();
    if (matches.isEmpty) {
      // Marker yoksa tüm içeriği EN say (geriye dönük güvenli).
      return {'EN': raw.trim()};
    }
    final sections = <String, String>{};
    for (var i = 0; i < matches.length; i++) {
      final lang = matches[i].group(1)!.toUpperCase();
      final start = matches[i].end;
      final end =
          i + 1 < matches.length ? matches[i + 1].start : raw.length;
      sections[lang] = raw.substring(start, end).trim();
    }
    return sections;
  }
}