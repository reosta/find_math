import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/features/game/model/game_mode.dart';

/// /game rotasını açmadan önce hangi modda gireceğimizi tutar.
/// GameViewModel build'de bunu okur ve config'i ona göre kurar.
class ActiveGameModeNotifier extends Notifier<GameMode> {
  @override
  GameMode build() => GameMode.classic;

  void set(GameMode mode) => state = mode;
}

final activeGameModeProvider =
    NotifierProvider<ActiveGameModeNotifier, GameMode>(
  ActiveGameModeNotifier.new,
);
