import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `/game` rotası mounted iken `true` — `GameScreen.initState` set eder,
/// `dispose` false'a indirir.
///
/// **Amaç**: `_AppOpenLifecycle` (main.dart) background→foreground geçişinde
/// AppOpenAd'i göstermeden önce bu provider'ı kontrol eder. `true` ise
/// GameScreen kendi lifecycle observer'ı üzerinden timer pause/resume + ad
/// show işini yapıyor → main level lifecycle'a iş kalmaz (race condition önle).
///
/// Riverpod 3.x: basit `Notifier<bool>` kullanıyoruz, persistent değil (process
/// içi state).
class GameActiveNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool active) => state = active;
}

final gameActiveProvider =
    NotifierProvider<GameActiveNotifier, bool>(GameActiveNotifier.new);
