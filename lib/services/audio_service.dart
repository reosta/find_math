import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ses sisteminin altyapısı — **sadece menü müziği**.
/// SFX (button click / correct / wrong) çalmıyoruz; iOS/Android default audio
/// session davranışı SFX-music çakışmasına neden oluyor ve akıcı bir çözüm
/// yok (context değişiklikleri başka cihazlarda her şeyi kırıyor).
///
/// Müzik volume `settings.musicVolume`'dan beslenir; lifecycle MainMenuScreen
/// tarafından yönetilir (initState start, dispose stop, settings değişimine
/// `ref.listen` ile reaktif).
class AudioService {
  AudioPlayer? _musicPlayer;
  bool _menuMusicPlaying = false;

  Future<void> init() async {
    try {
      _musicPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
    } catch (_) {
      // Init hatası → tüm startMenuMusic no-op olur.
    }
  }

  /// Menü müziğini başlat (idempotent — zaten çalıyorsa sadece volume günceller).
  Future<void> startMenuMusic({required double volume}) async {
    final player = _musicPlayer;
    if (player == null) return;
    try {
      await player.setVolume(volume.clamp(0.0, 1.0));
      if (_menuMusicPlaying) return;
      await player.play(AssetSource('sounds/menu_music.wav'));
      _menuMusicPlaying = true;
    } catch (_) {}
  }

  Future<void> stopMenuMusic() async {
    final player = _musicPlayer;
    if (player == null) return;
    try {
      await player.stop();
      _menuMusicPlaying = false;
    } catch (_) {}
  }

  Future<void> setMusicVolume(double v) async {
    final player = _musicPlayer;
    if (player == null) return;
    try {
      await player.setVolume(v.clamp(0.0, 1.0));
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _musicPlayer?.dispose();
    } catch (_) {}
  }
}

/// AudioService instance — main.dart'ta override edilir.
final audioServiceProvider = Provider<AudioService>((ref) {
  throw UnimplementedError('audioServiceProvider must be overridden in main.dart');
});
