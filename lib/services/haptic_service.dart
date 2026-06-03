import 'package:flutter/services.dart';

import 'package:find_math/features/settings/model/settings_state.dart';

/// SettingsState extension: kullanıcı titreşimi açık ise uygun seviye
/// HapticFeedback'i tetikler, kapalı ise no-op. CLAUDE.md §4.4 madde 18'deki
/// 5 seviyeye 1:1 karşılık gelir.
///
/// Kullanım (ConsumerWidget veya Notifier farketmez):
/// ```dart
/// ref.read(settingsViewModelProvider).selection();  // sekme/seçim
/// ref.read(settingsViewModelProvider).light();      // buton press
/// ref.read(settingsViewModelProvider).medium();     // doğru cevap, başarı
/// ref.read(settingsViewModelProvider).heavy();      // yanlış cevap, hata
/// ref.read(settingsViewModelProvider).vibrate();    // kritik (süre bitti)
/// ```
extension SettingsHaptics on SettingsState {
  /// Sekme değişimi, küçük seçimler, klavye tuşu.
  void selection() {
    if (hapticEnabled) HapticFeedback.selectionClick();
  }

  /// Buton press, menü, normal aksiyon.
  void light() {
    if (hapticEnabled) HapticFeedback.lightImpact();
  }

  /// Doğru cevap, başarı, kazanma.
  void medium() {
    if (hapticEnabled) HapticFeedback.mediumImpact();
  }

  /// Yanlış cevap, can kaybı, kaybetme.
  void heavy() {
    if (hapticEnabled) HapticFeedback.heavyImpact();
  }

  /// Kritik bildirim (süre bitti gibi). Aşırı kullanma.
  void vibrate() {
    if (hapticEnabled) HapticFeedback.vibrate();
  }
}
