// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'jeu de calcul mental';

  @override
  String get navMenu => 'menu';

  @override
  String get navCollection => 'collection';

  @override
  String get navLeaderboard => 'classement';

  @override
  String get navSettings => 'paramètres';

  @override
  String get playButton => 'jouer';

  @override
  String get playAgainButton => 'rejouer';

  @override
  String get menuButton => 'menu';

  @override
  String get splashLoading => 'on taille le crayon...';

  @override
  String get lastGameLabel => 'ta dernière partie';

  @override
  String bestScoreLabel(String score) {
    return 'meilleur : $score ★';
  }

  @override
  String get scoreLabel => 'score';

  @override
  String get streakLabel => 'série';

  @override
  String get answerPlaceholder => 'réponse';

  @override
  String get gameTargetLabel => 'cible';

  @override
  String get gameExpressionPlaceholder => 'compose ton expression';

  @override
  String get gameSubmitButton => 'ok';

  @override
  String get gameHintLabel => 'indice';

  @override
  String get gameSkipLabel => 'passer';

  @override
  String get gameUseAllFour => 'utilise les quatre nombres';

  @override
  String gameHintReveal(String fragment) {
    return 'indice : $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => 'quitter la partie ?';

  @override
  String get exitGameMessage =>
      'ta partie actuelle se terminera et ton score sera enregistré.';

  @override
  String get exitGameConfirm => 'quitter';

  @override
  String get exitGameCancel => 'continuer';

  @override
  String get gameTimeUpDrain => 'temps écoulé ! perte de vies...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'réessayer';

  @override
  String get reviewModeHint => 'sans minuteur · sans perte de vie';

  @override
  String get reviewModeSolved => 'résolu !';

  @override
  String get reviewModeSolvedHint => 'bravo, tu as réussi.';

  @override
  String get reviewModeBackToMenu => 'retour au menu';

  @override
  String get resultSolveThisPuzzle => 'résoudre ton dernier puzzle';

  @override
  String get musicVolumeLabel => 'musique du menu';

  @override
  String get menuWelcomeGreeting => 'salut, bienvenue';

  @override
  String get menuWonBadge => 'gagné';

  @override
  String get menuRecordLabel => 'ton record';

  @override
  String get menuNoRecordYet => 'pas encore de record';

  @override
  String get premiumActiveLabel => 'premium actif';

  @override
  String get premiumActiveHint => 'publicités supprimées, merci !';

  @override
  String premiumBuyButton(String price) {
    return 'supprimer les pubs $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'supprimer les pubs';

  @override
  String get premiumPurchaseSuccess => 'publicités supprimées — merci !';

  @override
  String premiumPurchaseError(String message) {
    return 'achat échoué : $message';
  }

  @override
  String get premiumRestoreEmpty => 'aucun achat à restaurer.';

  @override
  String get premiumStoreUnavailable => 'boutique indisponible.';

  @override
  String get notifFallbackName => 'ami';

  @override
  String get notifPromptTitle => 'activer les notifications ?';

  @override
  String get notifPromptBody =>
      'un petit rappel quotidien à l\'heure que tu choisis. tu peux le changer à tout moment dans les paramètres.';

  @override
  String get notifPromptYes => 'activer';

  @override
  String get notifPromptNo => 'plus tard';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, fais travailler ton cerveau — 1 puzzle t\'attend';
  }

  @override
  String notifDaily1(String name) {
    return 'salut $name, 5 minutes pour ton cerveau';
  }

  @override
  String notifDaily2(String name) {
    return '$name, ton record te manque';
  }

  @override
  String notifDaily3(String name) {
    return 'un café et un puzzle — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, les chiffres veulent te parler';
  }

  @override
  String notifDaily5(String name) {
    return 'le papier quadrillé t\'attend, $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, esprit vif, puzzles vifs';
  }

  @override
  String notifDaily7(String name) {
    return '$name, le défi du jour est prêt';
  }

  @override
  String notifStreak0(String name) {
    return '$name, les chiffres te manquent — 3 jours déjà';
  }

  @override
  String notifStreak1(String name) {
    return '$name, ne laisse pas ton record prendre la poussière';
  }

  @override
  String notifStreak2(String name) {
    return '$name, reviens — résolvons-en quelques-uns';
  }

  @override
  String notifStreak3(String name) {
    return '$name, garde l\'esprit vif';
  }

  @override
  String get settingsNotificationsLabel => 'notifications';

  @override
  String get settingsNotificationsTime => 'heure';

  @override
  String get commonDone => 'terminé';

  @override
  String get leaderboardOfflineTitle => 'tu es hors ligne';

  @override
  String get leaderboardOfflineHint =>
      'connecte-toi à internet pour voir le classement. tu peux continuer à jouer.';

  @override
  String get tutorialIntroTitle => 'bienvenue !';

  @override
  String get tutorialIntroBody =>
      'bienvenue dans find math. tu vas utiliser 4 chiffres pour atteindre la cible. résolvons-en un ensemble pour apprendre.';

  @override
  String get tutorialIntroStart => 'c\'est parti';

  @override
  String tutorialStepTap(String token) {
    return 'appuie sur $token';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'tu dois appuyer sur $token';
  }

  @override
  String get tutorialSuccessTitle => 'bien joué !';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. la multiplication passe avant l\'addition, les parenthèses groupent. tu es prêt !';

  @override
  String get tutorialSuccessGo => 'aller au menu';

  @override
  String get comboRunTitle => 'mode combo';

  @override
  String get comboRunHint => '1 erreur = fin de partie';

  @override
  String get practiceTitle => 'entraînement';

  @override
  String get practiceHint => 'sans pression';

  @override
  String get gameMilestone3 => 'bien !';

  @override
  String get gameMilestone5 => 'super !';

  @override
  String get gameMilestone10 => 'incroyable !';

  @override
  String get gameMilestone15 => 'légendaire !';

  @override
  String get gameMilestone20 => 'maître !';

  @override
  String get gameHintDialogWatchAd => 'voir la pub';

  @override
  String get gameHintDialogSpendPoints => 'dépenser 50 points';

  @override
  String resultNearMiss(String points) {
    return '$points points du record — encore une ?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'salut, $name';
  }

  @override
  String get dailyChallengeTitle => 'défi du jour';

  @override
  String get dailyChallengeAlreadyDone => 'déjà résolu aujourd\'hui !';

  @override
  String dailyChallengeNextIn(String time) {
    return 'dans $time';
  }

  @override
  String highScoreLabel(String score) {
    return 'meilleur : $score ★';
  }

  @override
  String get noScoreYet => 'aucune partie';

  @override
  String get tutorialTitle => 'comment jouer';

  @override
  String get tutorialStep1 => 'Atteins le nombre cible.';

  @override
  String get tutorialStep2 =>
      'Combine les 4 nombres avec +, −, ×, ÷ et des parenthèses.';

  @override
  String get tutorialStep3 =>
      'Chaque nombre est utilisé une seule fois — les quatre doivent être utilisés.';

  @override
  String get tutorialStep4 =>
      'Correct → +score, +temps, suivant. Faux → −1 vie.';

  @override
  String get tutorialStep5 =>
      'Le bouton indice révèle une partie de la solution (−50 points).';

  @override
  String get tutorialGotIt => 'compris';

  @override
  String get collectionEmptyTitle => 'ta collection est vide';

  @override
  String get collectionEmptyHint =>
      'résous ton premier puzzle et commence ta collection !';

  @override
  String collectionTotalSolved(int count) {
    return '$count résolus';
  }

  @override
  String get collectionFilterAll => 'tous';

  @override
  String get rarityCommon => 'commun';

  @override
  String get rarityUncommon => 'peu commun';

  @override
  String get rarityRare => 'rare';

  @override
  String get rarityEpic => 'épique';

  @override
  String collectionDetailSolutions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solutions',
      one: '1 solution',
    );
    return '$_temp0';
  }

  @override
  String collectionDetailSolvedAt(String date) {
    return 'résolu le $date';
  }

  @override
  String get collectionDetailExample => 'exemple';

  @override
  String get collectionClose => 'fermer';

  @override
  String get usernameTitle => 'choisis ton nom';

  @override
  String get usernameHint => 'ce nom apparaîtra dans le classement';

  @override
  String get usernameRules => '3–16 caractères, lettres/chiffres/trait bas';

  @override
  String get usernameInvalid => 'nom invalide';

  @override
  String get usernameContinue => 'continuer';

  @override
  String get usernameLabel => 'nom d\'utilisateur';

  @override
  String get usernameEdit => 'modifier';

  @override
  String settingsAccountSignedInAs(String provider) {
    return 'connecté avec $provider';
  }

  @override
  String get settingsAccountSignOut => 'se déconnecter';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError => 'connexion impossible. réessaye plus tard.';

  @override
  String get signInConflictTitle => 'changer de compte ?';

  @override
  String signInConflictBody(String provider) {
    return 'ce compte $provider est déjà lié à une autre progression. si tu continues, ta progression ACTUELLE sur cet appareil (score, série, collection) sera perdue.';
  }

  @override
  String get signInConflictKeep => 'rester ici';

  @override
  String get signInConflictReplace => 'changer et perdre';

  @override
  String get leaderboardLinkBannerTitle => 'sauvegarde ta progression';

  @override
  String get leaderboardLinkBannerBody =>
      'ton score n\'existe que sur cet appareil. lie Google ou Apple pour ne pas le perdre.';

  @override
  String get leaderboardLinkBannerCta => 'lier';

  @override
  String get leaderboardLinkBannerDismiss => 'plus tard';

  @override
  String get highScoreLinkPromptTitle => 'super — nouveau record !';

  @override
  String get highScoreLinkPromptBody =>
      'ton score est dans le classement. lie ton compte pour qu\'il te suive même si tu changes de téléphone.';

  @override
  String get highScoreLinkPromptCta => 'lier le compte';

  @override
  String get highScoreLinkPromptDismiss => 'pas maintenant';

  @override
  String get deleteAccountLabel => 'supprimer le compte';

  @override
  String get deleteAccountConfirmTitle => 'supprimer ton compte ?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'le score, la série, la collection et le pseudo de cet appareil seront effacés définitivement. impossible à annuler.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return 'ton compte $provider, tous les scores, la série, la collection et le pseudo seront supprimés définitivement de l\'appareil et du classement. impossible à annuler.';
  }

  @override
  String get deleteAccountConfirmCancel => 'garder';

  @override
  String get deleteAccountConfirmDelete => 'supprimer pour toujours';

  @override
  String get deleteAccountReauthTitle => 'vérifie que c\'est toi';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'pour ta sécurité, connecte-toi à nouveau avec $provider avant la suppression.';
  }

  @override
  String get deleteAccountReauthContinue => 'continuer';

  @override
  String get deleteAccountError =>
      'suppression impossible. vérifie ta connexion et réessaye.';

  @override
  String get deleteAccountSuccess => 'ton compte a été supprimé.';

  @override
  String get cloudRestoredSnack =>
      'progression précédente restaurée depuis le cloud.';

  @override
  String signInSuccessSnack(String provider) {
    return 'connecté avec $provider.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return 'connecté avec $provider — progression restaurée.';
  }

  @override
  String get connectingLoader => 'connexion';

  @override
  String get usernameChangeUsedHint => 'tu as déjà changé ton pseudo une fois.';

  @override
  String get premiumPurchasingLoader => 'paiement en cours';

  @override
  String get premiumRestoringLoader => 'restauration des achats';

  @override
  String get premiumPendingSnack =>
      'ton achat est en attente d\'approbation. tu seras prévenu quand c\'est prêt.';

  @override
  String get premiumErrNetwork =>
      'pas de connexion. vérifie ton internet et réessaie.';

  @override
  String get premiumErrPayment =>
      'le paiement n\'a pas pu aboutir. vérifie ta carte ou ta facturation.';

  @override
  String get premiumErrProductNotFound =>
      'cet achat est temporairement indisponible. réessaie plus tard.';

  @override
  String get premiumErrNotAllowed =>
      'les achats intégrés sont désactivés pour ce compte.';

  @override
  String get premiumErrUnknown =>
      'une erreur est survenue. réessaie plus tard.';

  @override
  String get flashTitle => 'flash math';

  @override
  String get flashShortHint => 'jeu rapide';

  @override
  String get flashHintChipLabel => 'indice';

  @override
  String get flashHintAdChipLabel => 'voir la pub';

  @override
  String flashStageLabel(int stage) {
    return 'étape $stage';
  }

  @override
  String get flashStageBannerHint => 'nouvelle difficulté !';

  @override
  String get leaderboardModeClassic => 'classique';

  @override
  String get leaderboardModeFlash => 'flash';

  @override
  String get menuRecordClassicLabel => 'classique';

  @override
  String get menuRecordFlashLabel => 'flash';

  @override
  String flashComboLabel(int count) {
    return '$count× COMBO !';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points rapide !';
  }

  @override
  String get flashGetReady => 'prépare-toi';

  @override
  String flashRoundLabel(int round) {
    return 'manche $round';
  }

  @override
  String get flashScoreLabel => 'score';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'fin de partie';

  @override
  String get flashYourScore => 'ton score';

  @override
  String get flashBestScore => 'meilleur';

  @override
  String get flashPlayAgain => 'rejouer';

  @override
  String get flashBackToMenu => 'menu';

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
  String get leaderboardEmptyTitle => 'pas encore de scores';

  @override
  String get leaderboardEmptyHint => 'sois le premier !';

  @override
  String unlockAtScore(int score) {
    return 'débloqué à $score ★';
  }

  @override
  String get sectionDifficulty => 'difficulté';

  @override
  String get difficultyEasy => 'facile';

  @override
  String get difficultyMedium => 'moyen';

  @override
  String get difficultyHard => 'difficile';

  @override
  String get difficultyMaster => 'maître';

  @override
  String get pressBackAgainToExit => 'appuie à nouveau pour quitter';

  @override
  String get resultWonTitle => 'bien joué !';

  @override
  String get resultLostTitle => 'fin de manche';

  @override
  String get correctLabel => 'correct';

  @override
  String get wrongLabel => 'incorrect';

  @override
  String get bestStreakLabel => 'plus longue série';

  @override
  String get youSuffix => '  (toi)';

  @override
  String get comingSoon => '— bientôt —';

  @override
  String get settingsTitle => 'paramètres';

  @override
  String get sectionLanguage => 'langue';

  @override
  String get sectionAppearance => 'apparence';

  @override
  String get sectionSoundHaptic => 'son et vibration';

  @override
  String get sectionAccount => 'compte';

  @override
  String get sectionPremium => 'premium';

  @override
  String get sectionAbout => 'à propos';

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
  String get darkModeLabel => 'mode sombre';

  @override
  String get soundLabel => 'son';

  @override
  String get hapticLabel => 'vibration';

  @override
  String get onLabel => 'activé';

  @override
  String get offLabel => 'désactivé';

  @override
  String get signInWithGoogle => 'se connecter avec Google';

  @override
  String get signInWithApple => 'se connecter avec Apple';

  @override
  String get accountDescription =>
      'connecte-toi pour synchroniser tes scores et débloquer les fonctions cloud';

  @override
  String get comingSoonBadge => 'bientôt';

  @override
  String get premiumRemoveAds => 'retirer les pubs';

  @override
  String get premiumDescription =>
      'soutiens le développement et supprime toutes les publicités';

  @override
  String get buyButton => 'acheter';

  @override
  String get restorePurchasesButton => 'restaurer les achats';

  @override
  String get privacyPolicyLabel => 'politique de confidentialité';

  @override
  String get termsOfServiceLabel => 'conditions d\'utilisation';

  @override
  String get rateUsLabel => 'donne ton avis';

  @override
  String versionLabel(String version) {
    return 'version $version';
  }

  @override
  String get aboutLabel => 'à propos';

  @override
  String get backLabel => 'retour';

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
