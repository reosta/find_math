import 'package:find_math/features/game/model/difficulty.dart';

/// Ayarların tek seferde okunan/yazılan state'i. Persistent (shared_preferences).
class SettingsState {
  final bool soundEnabled;
  final bool hapticEnabled;

  /// Menü müziği için volume (0.0 - 1.0). 0 = tamamen sessiz.
  /// `soundEnabled=true` olsa bile bu 0 ise menü müziği susar.
  final double musicVolume;

  /// Klasik mod için temel zorluk. GameViewModel bunun üstüne streak bonusu
  /// ekleyerek her puzzle'ın efektif zorluğunu hesaplar.
  final Difficulty baseDifficulty;

  const SettingsState({
    this.soundEnabled = true,
    this.hapticEnabled = true,
    this.musicVolume = 0.5,
    this.baseDifficulty = Difficulty.kolay,
  });

  SettingsState copyWith({
    bool? soundEnabled,
    bool? hapticEnabled,
    double? musicVolume,
    Difficulty? baseDifficulty,
  }) =>
      SettingsState(
        soundEnabled: soundEnabled ?? this.soundEnabled,
        hapticEnabled: hapticEnabled ?? this.hapticEnabled,
        musicVolume: musicVolume ?? this.musicVolume,
        baseDifficulty: baseDifficulty ?? this.baseDifficulty,
      );
}
