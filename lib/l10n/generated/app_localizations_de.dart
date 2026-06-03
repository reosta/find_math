// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'Kopfrechen-Spiel';

  @override
  String get navMenu => 'Menü';

  @override
  String get navCollection => 'Sammlung';

  @override
  String get navLeaderboard => 'Bestenliste';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get playButton => 'spielen';

  @override
  String get playAgainButton => 'nochmal spielen';

  @override
  String get menuButton => 'Menü';

  @override
  String get splashLoading => 'Bleistift wird gespitzt...';

  @override
  String get lastGameLabel => 'dein letztes Spiel';

  @override
  String bestScoreLabel(String score) {
    return 'beste: $score ★';
  }

  @override
  String get scoreLabel => 'Punkte';

  @override
  String get streakLabel => 'Serie';

  @override
  String get answerPlaceholder => 'Antwort';

  @override
  String get gameTargetLabel => 'Ziel';

  @override
  String get gameExpressionPlaceholder => 'baue deine Rechnung';

  @override
  String get gameSubmitButton => 'ok';

  @override
  String get gameHintLabel => 'Tipp';

  @override
  String get gameSkipLabel => 'überspringen';

  @override
  String get gameUseAllFour => 'benutze alle vier Zahlen';

  @override
  String gameHintReveal(String fragment) {
    return 'Tipp: $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => 'Spiel beenden?';

  @override
  String get exitGameMessage =>
      'deine aktuelle Runde endet und der Punktestand wird gespeichert.';

  @override
  String get exitGameConfirm => 'beenden';

  @override
  String get exitGameCancel => 'weiterspielen';

  @override
  String get gameTimeUpDrain => 'Zeit abgelaufen! Leben verloren...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'nochmal versuchen';

  @override
  String get reviewModeHint => 'kein Timer · kein Leben verloren';

  @override
  String get reviewModeSolved => 'gelöst!';

  @override
  String get reviewModeSolvedHint => 'super, du hast es geschafft.';

  @override
  String get reviewModeBackToMenu => 'zurück zum Menü';

  @override
  String get resultSolveThisPuzzle => 'letztes Rätsel lösen';

  @override
  String get musicVolumeLabel => 'Menü-Musik';

  @override
  String get menuWelcomeGreeting => 'hallo, willkommen';

  @override
  String get menuWonBadge => 'gewonnen';

  @override
  String get menuRecordLabel => 'dein Rekord';

  @override
  String get menuNoRecordYet => 'noch kein Rekord';

  @override
  String get premiumActiveLabel => 'Premium aktiv';

  @override
  String get premiumActiveHint => 'Werbung entfernt, danke!';

  @override
  String premiumBuyButton(String price) {
    return 'Werbung entfernen $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'Werbung entfernen';

  @override
  String get premiumPurchaseSuccess => 'Werbung entfernt — danke!';

  @override
  String premiumPurchaseError(String message) {
    return 'Kauf fehlgeschlagen: $message';
  }

  @override
  String get premiumRestoreEmpty => 'Keine Käufe zum Wiederherstellen.';

  @override
  String get premiumStoreUnavailable => 'Store derzeit nicht verfügbar.';

  @override
  String get notifFallbackName => 'Kumpel';

  @override
  String get notifPromptTitle => 'Benachrichtigungen aktivieren?';

  @override
  String get notifPromptBody =>
      'eine kleine tägliche Erinnerung zur gewählten Zeit. Du kannst es jederzeit in den Einstellungen ändern.';

  @override
  String get notifPromptYes => 'aktivieren';

  @override
  String get notifPromptNo => 'jetzt nicht';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, trainier dein Gehirn — 1 Rätsel wartet';
  }

  @override
  String notifDaily1(String name) {
    return 'hallo $name, 5 Minuten für dein Gehirn';
  }

  @override
  String notifDaily2(String name) {
    return '$name, dein Rekord vermisst dich';
  }

  @override
  String notifDaily3(String name) {
    return 'ein Kaffee und ein Rätsel — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, die Zahlen wollen reden';
  }

  @override
  String notifDaily5(String name) {
    return 'das Karopapier wartet, $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, scharfer Kopf, scharfe Rätsel';
  }

  @override
  String notifDaily7(String name) {
    return '$name, die heutige Aufgabe ist bereit';
  }

  @override
  String notifStreak0(String name) {
    return '$name, die Zahlen vermissen dich — schon 3 Tage';
  }

  @override
  String notifStreak1(String name) {
    return '$name, lass deinen Rekord nicht verstauben';
  }

  @override
  String notifStreak2(String name) {
    return '$name, komm zurück — lösen wir ein paar';
  }

  @override
  String notifStreak3(String name) {
    return '$name, halt deinen Kopf scharf';
  }

  @override
  String get settingsNotificationsLabel => 'Benachrichtigungen';

  @override
  String get settingsNotificationsTime => 'Uhrzeit';

  @override
  String get commonDone => 'fertig';

  @override
  String get leaderboardOfflineTitle => 'du bist offline';

  @override
  String get leaderboardOfflineHint =>
      'verbinde dich mit dem Internet, um die Rangliste zu sehen. du kannst weiterspielen.';

  @override
  String get tutorialIntroTitle => 'Willkommen!';

  @override
  String get tutorialIntroBody =>
      'Willkommen bei Find Math. Du verwendest 4 Zahlen, um das Ziel zu erreichen. Lass uns eine zusammen lösen und das System lernen.';

  @override
  String get tutorialIntroStart => 'los geht\'s';

  @override
  String tutorialStepTap(String token) {
    return 'tippe jetzt $token';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'du musst jetzt $token tippen';
  }

  @override
  String get tutorialSuccessTitle => 'super gemacht!';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. Multiplikation kommt vor Addition, Klammern gruppieren. Du bist bereit!';

  @override
  String get tutorialSuccessGo => 'zum Menü';

  @override
  String get comboRunTitle => 'Kombo-Modus';

  @override
  String get comboRunHint => '1 Fehler = Spiel vorbei';

  @override
  String get practiceTitle => 'Übung';

  @override
  String get practiceHint => 'Training ohne Druck';

  @override
  String get gameMilestone3 => 'gut!';

  @override
  String get gameMilestone5 => 'super!';

  @override
  String get gameMilestone10 => 'großartig!';

  @override
  String get gameMilestone15 => 'legendär!';

  @override
  String get gameMilestone20 => 'meister!';

  @override
  String get gameHintDialogWatchAd => 'Werbung ansehen';

  @override
  String get gameHintDialogSpendPoints => '50 Punkte ausgeben';

  @override
  String resultNearMiss(String points) {
    return '$points Punkte fehlten zum Rekord — noch eine?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'hallo, $name';
  }

  @override
  String get dailyChallengeTitle => 'Tagesaufgabe';

  @override
  String get dailyChallengeAlreadyDone => 'heute schon gelöst!';

  @override
  String dailyChallengeNextIn(String time) {
    return 'in $time';
  }

  @override
  String highScoreLabel(String score) {
    return 'beste: $score ★';
  }

  @override
  String get noScoreYet => 'noch kein Spiel';

  @override
  String get tutorialTitle => 'so wird gespielt';

  @override
  String get tutorialStep1 => 'Erreiche die Zielzahl.';

  @override
  String get tutorialStep2 =>
      'Kombiniere die 4 Zahlen mit +, −, ×, ÷ und Klammern.';

  @override
  String get tutorialStep3 =>
      'Jede Zahl wird nur einmal benutzt — alle vier müssen verwendet werden.';

  @override
  String get tutorialStep4 =>
      'Richtig → +Punkte, +Zeit, nächste. Falsch → −1 Leben.';

  @override
  String get tutorialStep5 =>
      'Der Tipp-Knopf zeigt einen Teil der Lösung (−50 Punkte).';

  @override
  String get tutorialGotIt => 'verstanden';

  @override
  String get collectionEmptyTitle => 'deine Sammlung ist leer';

  @override
  String get collectionEmptyHint =>
      'löse dein erstes Rätsel und beginne deine Sammlung!';

  @override
  String collectionTotalSolved(int count) {
    return '$count gelöst';
  }

  @override
  String get collectionFilterAll => 'alle';

  @override
  String get rarityCommon => 'gewöhnlich';

  @override
  String get rarityUncommon => 'selten';

  @override
  String get rarityRare => 'rar';

  @override
  String get rarityEpic => 'episch';

  @override
  String collectionDetailSolutions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lösungen',
      one: '1 Lösung',
    );
    return '$_temp0';
  }

  @override
  String collectionDetailSolvedAt(String date) {
    return 'gelöst am $date';
  }

  @override
  String get collectionDetailExample => 'Beispiel';

  @override
  String get collectionClose => 'schließen';

  @override
  String get usernameTitle => 'wähle deinen Namen';

  @override
  String get usernameHint => 'dieser Name erscheint in der Bestenliste';

  @override
  String get usernameRules => '3–16 Zeichen, Buchstaben/Zahlen/Unterstrich';

  @override
  String get usernameInvalid => 'ungültiger Name';

  @override
  String get usernameContinue => 'weiter';

  @override
  String get usernameLabel => 'Benutzername';

  @override
  String get usernameEdit => 'bearbeiten';

  @override
  String settingsAccountSignedInAs(String provider) {
    return 'angemeldet mit $provider';
  }

  @override
  String get settingsAccountSignOut => 'abmelden';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError =>
      'Anmeldung fehlgeschlagen. Bitte später erneut versuchen.';

  @override
  String get signInConflictTitle => 'Konto wechseln?';

  @override
  String signInConflictBody(String provider) {
    return 'Dieses $provider-Konto ist bereits mit anderem Spielfortschritt verknüpft. Wenn du fortfährst, geht dein AKTUELLER Fortschritt auf diesem Gerät (Punkte, Streak, Sammlung) verloren.';
  }

  @override
  String get signInConflictKeep => 'hier bleiben';

  @override
  String get signInConflictReplace => 'wechseln, Fortschritt verlieren';

  @override
  String get leaderboardLinkBannerTitle => 'Fortschritt sichern';

  @override
  String get leaderboardLinkBannerBody =>
      'Dein Punktestand existiert nur auf diesem Gerät. Verknüpfe Google oder Apple, um ihn nicht zu verlieren.';

  @override
  String get leaderboardLinkBannerCta => 'verknüpfen';

  @override
  String get leaderboardLinkBannerDismiss => 'später';

  @override
  String get highScoreLinkPromptTitle => 'stark — neuer Rekord!';

  @override
  String get highScoreLinkPromptBody =>
      'Dein Punktestand ist jetzt in der Bestenliste. Verknüpfe dein Konto, damit er beim Gerätewechsel erhalten bleibt.';

  @override
  String get highScoreLinkPromptCta => 'Konto verknüpfen';

  @override
  String get highScoreLinkPromptDismiss => 'nicht jetzt';

  @override
  String get deleteAccountLabel => 'Konto löschen';

  @override
  String get deleteAccountConfirmTitle => 'Konto wirklich löschen?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'Punktestand, Streak, Sammlung und Benutzername dieses Geräts werden dauerhaft gelöscht. Nicht rückgängig zu machen.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return 'Dein $provider-Konto, alle Punkte, Streaks, die Sammlung und der Benutzername werden dauerhaft von diesem Gerät und der Bestenliste entfernt. Nicht rückgängig zu machen.';
  }

  @override
  String get deleteAccountConfirmCancel => 'behalten';

  @override
  String get deleteAccountConfirmDelete => 'endgültig löschen';

  @override
  String get deleteAccountReauthTitle => 'Identität bestätigen';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'Zu deiner Sicherheit: melde dich vor dem Löschen erneut mit $provider an.';
  }

  @override
  String get deleteAccountReauthContinue => 'weiter';

  @override
  String get deleteAccountError =>
      'Löschen fehlgeschlagen. Verbindung prüfen und erneut versuchen.';

  @override
  String get deleteAccountSuccess => 'Dein Konto wurde gelöscht.';

  @override
  String get cloudRestoredSnack =>
      'Bisheriger Fortschritt aus der Cloud wiederhergestellt.';

  @override
  String signInSuccessSnack(String provider) {
    return 'mit $provider angemeldet.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return 'mit $provider angemeldet — Fortschritt wiederhergestellt.';
  }

  @override
  String get connectingLoader => 'verbinde';

  @override
  String get usernameChangeUsedHint =>
      'Du hast deinen Benutzernamen bereits einmal geändert.';

  @override
  String get premiumPurchasingLoader => 'Zahlung wird verarbeitet';

  @override
  String get premiumRestoringLoader => 'Käufe werden wiederhergestellt';

  @override
  String get premiumPendingSnack =>
      'Dein Kauf wartet auf Bestätigung. Du wirst benachrichtigt, sobald er bereit ist.';

  @override
  String get premiumErrNetwork =>
      'Keine Verbindung. Bitte Internet prüfen und erneut versuchen.';

  @override
  String get premiumErrPayment =>
      'Zahlung konnte nicht abgeschlossen werden. Bitte Karte oder Abrechnung prüfen.';

  @override
  String get premiumErrProductNotFound =>
      'Dieser Kauf ist derzeit nicht verfügbar. Bitte später erneut versuchen.';

  @override
  String get premiumErrNotAllowed =>
      'In-App-Käufe sind für dieses Konto deaktiviert.';

  @override
  String get premiumErrUnknown =>
      'Etwas ist schiefgelaufen. Bitte später erneut versuchen.';

  @override
  String get flashTitle => 'Flash Math';

  @override
  String get flashShortHint => 'Schnellspiel';

  @override
  String get flashHintChipLabel => 'Hinweis';

  @override
  String get flashHintAdChipLabel => 'Anzeige sehen';

  @override
  String flashStageLabel(int stage) {
    return 'Stufe $stage';
  }

  @override
  String get flashStageBannerHint => 'neue Schwierigkeit!';

  @override
  String get leaderboardModeClassic => 'Klassisch';

  @override
  String get leaderboardModeFlash => 'Flash';

  @override
  String get menuRecordClassicLabel => 'Klassisch';

  @override
  String get menuRecordFlashLabel => 'Flash';

  @override
  String flashComboLabel(int count) {
    return '$count× COMBO!';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points schnell!';
  }

  @override
  String get flashGetReady => 'Mach dich bereit';

  @override
  String flashRoundLabel(int round) {
    return 'Runde $round';
  }

  @override
  String get flashScoreLabel => 'Punkte';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'Game Over';

  @override
  String get flashYourScore => 'Dein Score';

  @override
  String get flashBestScore => 'Bestleistung';

  @override
  String get flashPlayAgain => 'Nochmal';

  @override
  String get flashBackToMenu => 'Menü';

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
  String get leaderboardEmptyTitle => 'noch keine Punkte';

  @override
  String get leaderboardEmptyHint => 'sei der Erste!';

  @override
  String unlockAtScore(int score) {
    return 'frei ab $score ★';
  }

  @override
  String get sectionDifficulty => 'Schwierigkeit';

  @override
  String get difficultyEasy => 'leicht';

  @override
  String get difficultyMedium => 'mittel';

  @override
  String get difficultyHard => 'schwer';

  @override
  String get difficultyMaster => 'Meister';

  @override
  String get pressBackAgainToExit => 'zum Beenden erneut zurück drücken';

  @override
  String get resultWonTitle => 'gut gemacht!';

  @override
  String get resultLostTitle => 'Runde vorbei';

  @override
  String get correctLabel => 'richtig';

  @override
  String get wrongLabel => 'falsch';

  @override
  String get bestStreakLabel => 'längste Serie';

  @override
  String get youSuffix => '  (du)';

  @override
  String get comingSoon => '— bald verfügbar —';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionLanguage => 'Sprache';

  @override
  String get sectionAppearance => 'Darstellung';

  @override
  String get sectionSoundHaptic => 'Sound und Vibration';

  @override
  String get sectionAccount => 'Konto';

  @override
  String get sectionPremium => 'Premium';

  @override
  String get sectionAbout => 'über die App';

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
  String get darkModeLabel => 'dunkler Modus';

  @override
  String get soundLabel => 'Ton';

  @override
  String get hapticLabel => 'Vibration';

  @override
  String get onLabel => 'an';

  @override
  String get offLabel => 'aus';

  @override
  String get signInWithGoogle => 'mit Google anmelden';

  @override
  String get signInWithApple => 'mit Apple anmelden';

  @override
  String get accountDescription =>
      'melde dich an, um deine Punkte zu synchronisieren und Cloud-Funktionen freizuschalten';

  @override
  String get comingSoonBadge => 'bald';

  @override
  String get premiumRemoveAds => 'Werbung entfernen';

  @override
  String get premiumDescription =>
      'unterstütze die Entwicklung und entferne alle Werbung';

  @override
  String get buyButton => 'kaufen';

  @override
  String get restorePurchasesButton => 'Käufe wiederherstellen';

  @override
  String get privacyPolicyLabel => 'Datenschutzerklärung';

  @override
  String get termsOfServiceLabel => 'Nutzungsbedingungen';

  @override
  String get rateUsLabel => 'bewerten';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLabel => 'über die App';

  @override
  String get backLabel => 'zurück';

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
