import 'package:flutter/material.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/features/game/model/puzzle.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// Nadirliğe göre renk eşlemesi (tasarım sistemi paletinden).
Color rarityColor(AppColorsPalette palette, PuzzleRarity r) {
  switch (r) {
    case PuzzleRarity.common:
      return palette.pencilFaded;
    case PuzzleRarity.uncommon:
      return palette.inkBlue;
    case PuzzleRarity.rare:
      return palette.inkGreen;
    case PuzzleRarity.epic:
      return palette.inkAmber;
  }
}

/// Lokalize edilmiş nadirlik etiketi.
String rarityLabel(AppLocalizations l, PuzzleRarity r) {
  switch (r) {
    case PuzzleRarity.common:
      return l.rarityCommon;
    case PuzzleRarity.uncommon:
      return l.rarityUncommon;
    case PuzzleRarity.rare:
      return l.rarityRare;
    case PuzzleRarity.epic:
      return l.rarityEpic;
  }
}

/// Kart üzerindeki yıldız sayısı (görsel rank).
int rarityStarCount(PuzzleRarity r) {
  switch (r) {
    case PuzzleRarity.common:
      return 1;
    case PuzzleRarity.uncommon:
      return 2;
    case PuzzleRarity.rare:
      return 3;
    case PuzzleRarity.epic:
      return 4;
  }
}
