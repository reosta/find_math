import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/features/game/model/difficulty.dart';
import 'package:find_math/features/settings/model/settings_state.dart';

const _kSoundKey = 'settings_sound_v1';
const _kHapticKey = 'settings_haptic_v1';
const _kMusicVolumeKey = 'settings_music_volume_v1';
const _kBaseDifficultyKey = 'settings_base_difficulty_v1';

/// Ayarlar ViewModel — persistent shared_preferences üzerinde.
class SettingsViewModel extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return SettingsState(
      soundEnabled: prefs.getBool(_kSoundKey) ?? true,
      hapticEnabled: prefs.getBool(_kHapticKey) ?? true,
      musicVolume: (prefs.getDouble(_kMusicVolumeKey) ?? 0.5).clamp(0.0, 1.0),
      baseDifficulty: _readDifficulty(prefs),
    );
  }

  static Difficulty _readDifficulty(SharedPreferences prefs) {
    final raw = prefs.getString(_kBaseDifficultyKey);
    if (raw == null) return Difficulty.kolay;
    return Difficulty.values.firstWhere(
      (d) => d.name == raw,
      orElse: () => Difficulty.kolay,
    );
  }

  Future<void> setSound(bool enabled) async {
    state = state.copyWith(soundEnabled: enabled);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kSoundKey, enabled);
  }

  Future<void> setHaptic(bool enabled) async {
    state = state.copyWith(hapticEnabled: enabled);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kHapticKey, enabled);
  }

  Future<void> setBaseDifficulty(Difficulty d) async {
    state = state.copyWith(baseDifficulty: d);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kBaseDifficultyKey, d.name);
  }

  Future<void> setMusicVolume(double v) async {
    final clamped = v.clamp(0.0, 1.0);
    state = state.copyWith(musicVolume: clamped);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble(_kMusicVolumeKey, clamped);
  }

  void toggleSound() => setSound(!state.soundEnabled);
  void toggleHaptic() => setHaptic(!state.hapticEnabled);
}

final settingsViewModelProvider =
    NotifierProvider<SettingsViewModel, SettingsState>(SettingsViewModel.new);
