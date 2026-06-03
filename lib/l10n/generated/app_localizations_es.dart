// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'juego de cálculo mental';

  @override
  String get navMenu => 'menú';

  @override
  String get navCollection => 'colección';

  @override
  String get navLeaderboard => 'clasificación';

  @override
  String get navSettings => 'ajustes';

  @override
  String get playButton => 'jugar';

  @override
  String get playAgainButton => 'jugar de nuevo';

  @override
  String get menuButton => 'menú';

  @override
  String get splashLoading => 'afilando el lápiz...';

  @override
  String get lastGameLabel => 'tu última partida';

  @override
  String bestScoreLabel(String score) {
    return 'mejor: $score ★';
  }

  @override
  String get scoreLabel => 'puntos';

  @override
  String get streakLabel => 'racha';

  @override
  String get answerPlaceholder => 'respuesta';

  @override
  String get gameTargetLabel => 'objetivo';

  @override
  String get gameExpressionPlaceholder => 'construye tu expresión';

  @override
  String get gameSubmitButton => 'ok';

  @override
  String get gameHintLabel => 'pista';

  @override
  String get gameSkipLabel => 'saltar';

  @override
  String get gameUseAllFour => 'usa los cuatro números';

  @override
  String gameHintReveal(String fragment) {
    return 'pista: $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => '¿salir del juego?';

  @override
  String get exitGameMessage =>
      'tu partida actual terminará y tu puntuación se guardará.';

  @override
  String get exitGameConfirm => 'salir';

  @override
  String get exitGameCancel => 'seguir jugando';

  @override
  String get gameTimeUpDrain => '¡tiempo agotado! perdiendo vidas...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'intentar de nuevo';

  @override
  String get reviewModeHint => 'sin tiempo · sin vidas';

  @override
  String get reviewModeSolved => '¡resuelto!';

  @override
  String get reviewModeSolvedHint => 'muy bien, lo lograste.';

  @override
  String get reviewModeBackToMenu => 'volver al menú';

  @override
  String get resultSolveThisPuzzle => 'resolver tu último puzzle';

  @override
  String get musicVolumeLabel => 'música del menú';

  @override
  String get menuWelcomeGreeting => 'hola, bienvenido';

  @override
  String get menuWonBadge => 'ganado';

  @override
  String get menuRecordLabel => 'tu récord';

  @override
  String get menuNoRecordYet => 'sin récord aún';

  @override
  String get premiumActiveLabel => 'premium activo';

  @override
  String get premiumActiveHint => 'anuncios eliminados, ¡gracias!';

  @override
  String premiumBuyButton(String price) {
    return 'quitar anuncios $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'quitar anuncios';

  @override
  String get premiumPurchaseSuccess => 'anuncios eliminados — ¡gracias!';

  @override
  String premiumPurchaseError(String message) {
    return 'compra fallida: $message';
  }

  @override
  String get premiumRestoreEmpty => 'no hay compras para restaurar.';

  @override
  String get premiumStoreUnavailable => 'tienda no disponible.';

  @override
  String get notifFallbackName => 'amigo';

  @override
  String get notifPromptTitle => '¿activar notificaciones?';

  @override
  String get notifPromptBody =>
      'un pequeño recordatorio diario a la hora que elijas. puedes cambiarlo en ajustes en cualquier momento.';

  @override
  String get notifPromptYes => 'activar';

  @override
  String get notifPromptNo => 'ahora no';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, ejercita tu mente — 1 puzzle te espera';
  }

  @override
  String notifDaily1(String name) {
    return 'hola $name, 5 minutos para tu cerebro';
  }

  @override
  String notifDaily2(String name) {
    return '$name, tu récord te extraña';
  }

  @override
  String notifDaily3(String name) {
    return 'un café y un puzzle — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, los números quieren hablar';
  }

  @override
  String notifDaily5(String name) {
    return 'el papel cuadriculado te espera $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, mente afilada, puzzles afilados';
  }

  @override
  String notifDaily7(String name) {
    return '$name, el reto de hoy te espera';
  }

  @override
  String notifStreak0(String name) {
    return '$name, los números te extrañan — han pasado 3 días';
  }

  @override
  String notifStreak1(String name) {
    return '$name, que tu récord no acumule polvo';
  }

  @override
  String notifStreak2(String name) {
    return '$name, vuelve — resolvamos unos cuantos';
  }

  @override
  String notifStreak3(String name) {
    return '$name, mantén tu mente despierta';
  }

  @override
  String get settingsNotificationsLabel => 'notificaciones';

  @override
  String get settingsNotificationsTime => 'hora';

  @override
  String get commonDone => 'listo';

  @override
  String get leaderboardOfflineTitle => 'estás sin conexión';

  @override
  String get leaderboardOfflineHint =>
      'conéctate a internet para ver la clasificación. puedes seguir jugando.';

  @override
  String get tutorialIntroTitle => '¡bienvenido!';

  @override
  String get tutorialIntroBody =>
      'bienvenido a find math. usarás 4 números para llegar al objetivo. resolvamos uno juntos y aprende el sistema.';

  @override
  String get tutorialIntroStart => 'empecemos';

  @override
  String tutorialStepTap(String token) {
    return 'ahora toca $token';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'necesitas tocar $token';
  }

  @override
  String get tutorialSuccessTitle => '¡bien hecho!';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. la multiplicación va antes que la suma, los paréntesis agrupan. ¡ya estás listo!';

  @override
  String get tutorialSuccessGo => 'ir al menú';

  @override
  String get comboRunTitle => 'modo cadena';

  @override
  String get comboRunHint => '1 error = fin del juego';

  @override
  String get practiceTitle => 'práctica';

  @override
  String get practiceHint => 'entrenamiento sin presión';

  @override
  String get gameMilestone3 => '¡bien!';

  @override
  String get gameMilestone5 => '¡genial!';

  @override
  String get gameMilestone10 => '¡increíble!';

  @override
  String get gameMilestone15 => '¡legendario!';

  @override
  String get gameMilestone20 => '¡maestro!';

  @override
  String get gameHintDialogWatchAd => 'ver anuncio';

  @override
  String get gameHintDialogSpendPoints => 'gastar 50 puntos';

  @override
  String resultNearMiss(String points) {
    return 'te quedaste a $points puntos de tu récord — ¿una más?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'hola, $name';
  }

  @override
  String get dailyChallengeTitle => 'reto del día';

  @override
  String get dailyChallengeAlreadyDone => '¡ya resuelto hoy!';

  @override
  String dailyChallengeNextIn(String time) {
    return 'en $time';
  }

  @override
  String highScoreLabel(String score) {
    return 'mejor: $score ★';
  }

  @override
  String get noScoreYet => 'aún sin partidas';

  @override
  String get tutorialTitle => 'cómo jugar';

  @override
  String get tutorialStep1 => 'Alcanza el número objetivo.';

  @override
  String get tutorialStep2 =>
      'Combina los 4 números con +, −, ×, ÷ y paréntesis.';

  @override
  String get tutorialStep3 =>
      'Cada número se usa una vez — los cuatro deben usarse.';

  @override
  String get tutorialStep4 =>
      'Correcto → +puntos, +tiempo, siguiente. Incorrecto → −1 vida.';

  @override
  String get tutorialStep5 =>
      'El botón de pista revela parte de la solución (−50 puntos).';

  @override
  String get tutorialGotIt => 'entendido';

  @override
  String get collectionEmptyTitle => 'tu colección está vacía';

  @override
  String get collectionEmptyHint =>
      '¡resuelve tu primer puzzle y empieza tu colección!';

  @override
  String collectionTotalSolved(int count) {
    return '$count resueltos';
  }

  @override
  String get collectionFilterAll => 'todos';

  @override
  String get rarityCommon => 'común';

  @override
  String get rarityUncommon => 'poco común';

  @override
  String get rarityRare => 'raro';

  @override
  String get rarityEpic => 'épico';

  @override
  String collectionDetailSolutions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soluciones',
      one: '1 solución',
    );
    return '$_temp0';
  }

  @override
  String collectionDetailSolvedAt(String date) {
    return 'resuelto el $date';
  }

  @override
  String get collectionDetailExample => 'ejemplo';

  @override
  String get collectionClose => 'cerrar';

  @override
  String get usernameTitle => 'elige tu nombre';

  @override
  String get usernameHint => 'este nombre aparecerá en la clasificación';

  @override
  String get usernameRules => '3–16 caracteres, letras/números/guión bajo';

  @override
  String get usernameInvalid => 'nombre no válido';

  @override
  String get usernameContinue => 'continuar';

  @override
  String get usernameLabel => 'nombre de usuario';

  @override
  String get usernameEdit => 'editar';

  @override
  String settingsAccountSignedInAs(String provider) {
    return 'conectado con $provider';
  }

  @override
  String get settingsAccountSignOut => 'cerrar sesión';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError => 'no se pudo iniciar sesión. inténtalo de nuevo.';

  @override
  String get signInConflictTitle => '¿cambiar de cuenta?';

  @override
  String signInConflictBody(String provider) {
    return 'esta cuenta de $provider ya está vinculada a otro progreso. si continúas, perderás el progreso ACTUAL de este dispositivo (puntuación, racha, colección).';
  }

  @override
  String get signInConflictKeep => 'mantener este';

  @override
  String get signInConflictReplace => 'cambiar y perder';

  @override
  String get leaderboardLinkBannerTitle => 'guarda tu progreso';

  @override
  String get leaderboardLinkBannerBody =>
      'tu puntuación solo está en este dispositivo. vincula Google o Apple para no perderla.';

  @override
  String get leaderboardLinkBannerCta => 'vincular';

  @override
  String get leaderboardLinkBannerDismiss => 'luego';

  @override
  String get highScoreLinkPromptTitle => '¡bien — nuevo récord!';

  @override
  String get highScoreLinkPromptBody =>
      'tu puntuación ya está en la clasificación. vincula tu cuenta para no perderla si cambias de móvil.';

  @override
  String get highScoreLinkPromptCta => 'vincular cuenta';

  @override
  String get highScoreLinkPromptDismiss => 'ahora no';

  @override
  String get deleteAccountLabel => 'eliminar cuenta';

  @override
  String get deleteAccountConfirmTitle => '¿eliminar tu cuenta?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'la puntuación, racha, colección y nombre de usuario de este dispositivo se borrarán permanentemente. esto no se puede deshacer.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return 'tu cuenta de $provider, todas tus puntuaciones, racha, colección y nombre de usuario se borrarán permanentemente del dispositivo y de la clasificación. no se puede deshacer.';
  }

  @override
  String get deleteAccountConfirmCancel => 'mantener';

  @override
  String get deleteAccountConfirmDelete => 'borrar para siempre';

  @override
  String get deleteAccountReauthTitle => 'verifica que eres tú';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'por seguridad, inicia sesión con $provider una vez más antes de borrar.';
  }

  @override
  String get deleteAccountReauthContinue => 'continuar';

  @override
  String get deleteAccountError =>
      'no se pudo eliminar. revisa tu conexión e inténtalo de nuevo.';

  @override
  String get deleteAccountSuccess => 'tu cuenta ha sido eliminada.';

  @override
  String get cloudRestoredSnack =>
      'se restauró el progreso anterior desde la nube.';

  @override
  String signInSuccessSnack(String provider) {
    return 'sesión iniciada con $provider.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return 'sesión iniciada con $provider — progreso anterior restaurado.';
  }

  @override
  String get connectingLoader => 'conectando';

  @override
  String get usernameChangeUsedHint =>
      'ya cambiaste tu nombre de usuario una vez.';

  @override
  String get premiumPurchasingLoader => 'procesando pago';

  @override
  String get premiumRestoringLoader => 'restaurando compras';

  @override
  String get premiumPendingSnack =>
      'tu compra está pendiente de aprobación. te avisaremos cuando esté lista.';

  @override
  String get premiumErrNetwork =>
      'sin conexión. revisa tu internet e inténtalo de nuevo.';

  @override
  String get premiumErrPayment =>
      'no se pudo completar el pago. revisa tu tarjeta o tu facturación.';

  @override
  String get premiumErrProductNotFound =>
      'esta compra no está disponible temporalmente. inténtalo más tarde.';

  @override
  String get premiumErrNotAllowed =>
      'las compras dentro de la app están deshabilitadas para esta cuenta.';

  @override
  String get premiumErrUnknown => 'algo salió mal. inténtalo más tarde.';

  @override
  String get flashTitle => 'flash math';

  @override
  String get flashShortHint => 'juego rápido';

  @override
  String get flashHintChipLabel => 'pista';

  @override
  String get flashHintAdChipLabel => 'ver anuncio';

  @override
  String flashStageLabel(int stage) {
    return 'etapa $stage';
  }

  @override
  String get flashStageBannerHint => '¡nueva dificultad!';

  @override
  String get leaderboardModeClassic => 'clásico';

  @override
  String get leaderboardModeFlash => 'flash';

  @override
  String get menuRecordClassicLabel => 'clásico';

  @override
  String get menuRecordFlashLabel => 'flash';

  @override
  String flashComboLabel(int count) {
    return '$count× COMBO!';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points ¡rápido!';
  }

  @override
  String get flashGetReady => 'prepárate';

  @override
  String flashRoundLabel(int round) {
    return 'ronda $round';
  }

  @override
  String get flashScoreLabel => 'puntos';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'fin del juego';

  @override
  String get flashYourScore => 'tu puntuación';

  @override
  String get flashBestScore => 'mejor';

  @override
  String get flashPlayAgain => 'otra vez';

  @override
  String get flashBackToMenu => 'menú';

  @override
  String get flashNewBestBanner => 'new record!';

  @override
  String get flashStatStage => 'stage';

  @override
  String get flashStatRound => 'rounds';

  @override
  String get flashStatStreak => 'best streak';

  @override
  String get flashStatCorrect => 'correct';

  @override
  String get flashStatWrong => 'wrong';

  @override
  String get leaderboardEmptyTitle => 'aún sin puntuaciones';

  @override
  String get leaderboardEmptyHint => '¡sé el primero en puntuar!';

  @override
  String unlockAtScore(int score) {
    return 'se desbloquea con $score ★';
  }

  @override
  String get sectionDifficulty => 'dificultad';

  @override
  String get difficultyEasy => 'fácil';

  @override
  String get difficultyMedium => 'medio';

  @override
  String get difficultyHard => 'difícil';

  @override
  String get difficultyMaster => 'maestro';

  @override
  String get pressBackAgainToExit => 'presiona atrás otra vez para salir';

  @override
  String get resultWonTitle => '¡bien hecho!';

  @override
  String get resultLostTitle => 'fin de ronda';

  @override
  String get correctLabel => 'correcto';

  @override
  String get wrongLabel => 'incorrecto';

  @override
  String get bestStreakLabel => 'racha más larga';

  @override
  String get youSuffix => '  (tú)';

  @override
  String get comingSoon => '— próximamente —';

  @override
  String get settingsTitle => 'ajustes';

  @override
  String get sectionLanguage => 'idioma';

  @override
  String get sectionAppearance => 'apariencia';

  @override
  String get sectionSoundHaptic => 'sonido y vibración';

  @override
  String get sectionAccount => 'cuenta';

  @override
  String get sectionPremium => 'premium';

  @override
  String get sectionAbout => 'acerca de';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageFrench => 'Français';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageRussian => 'Русский';

  @override
  String get darkModeLabel => 'modo oscuro';

  @override
  String get soundLabel => 'sonido';

  @override
  String get hapticLabel => 'vibración';

  @override
  String get onLabel => 'activado';

  @override
  String get offLabel => 'desactivado';

  @override
  String get signInWithGoogle => 'iniciar sesión con Google';

  @override
  String get signInWithApple => 'iniciar sesión con Apple';

  @override
  String get accountDescription =>
      'inicia sesión para sincronizar tus puntos y desbloquear funciones en la nube';

  @override
  String get comingSoonBadge => 'pronto';

  @override
  String get premiumRemoveAds => 'quitar anuncios';

  @override
  String get premiumDescription =>
      'apoya el desarrollo y elimina todos los anuncios';

  @override
  String get buyButton => 'comprar';

  @override
  String get restorePurchasesButton => 'restaurar compras';

  @override
  String get privacyPolicyLabel => 'política de privacidad';

  @override
  String get termsOfServiceLabel => 'términos de servicio';

  @override
  String get rateUsLabel => 'valóranos';

  @override
  String versionLabel(String version) {
    return 'versión $version';
  }

  @override
  String get aboutLabel => 'acerca de';

  @override
  String get backLabel => 'atrás';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get termsOfServiceTitle => 'Terms of Service';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutContent =>
      'FindMath is a head-math game with a hand-drawn, paper-and-pencil aesthetic.\n\nIt is designed to be fun, fast, and approachable for all ages — from kids practicing arithmetic to adults sharpening their mental math.\n\nDeveloped with care. Thanks for playing.';
}
