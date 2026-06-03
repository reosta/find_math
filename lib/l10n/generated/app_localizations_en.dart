// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'head math game';

  @override
  String get navMenu => 'menu';

  @override
  String get navCollection => 'collection';

  @override
  String get navLeaderboard => 'leaderboard';

  @override
  String get navSettings => 'settings';

  @override
  String get playButton => 'play';

  @override
  String get playAgainButton => 'play again';

  @override
  String get menuButton => 'menu';

  @override
  String get splashLoading => 'sharpening the pencil...';

  @override
  String get lastGameLabel => 'your last game';

  @override
  String bestScoreLabel(String score) {
    return 'best: $score ★';
  }

  @override
  String get scoreLabel => 'score';

  @override
  String get streakLabel => 'streak';

  @override
  String get answerPlaceholder => 'answer';

  @override
  String get gameTargetLabel => 'target';

  @override
  String get gameExpressionPlaceholder => 'build your expression';

  @override
  String get gameSubmitButton => 'ok';

  @override
  String get gameHintLabel => 'hint';

  @override
  String get gameSkipLabel => 'skip';

  @override
  String get gameUseAllFour => 'use all four numbers';

  @override
  String gameHintReveal(String fragment) {
    return 'hint: $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => 'exit game?';

  @override
  String get exitGameMessage =>
      'your current run will end and your score will be saved.';

  @override
  String get exitGameConfirm => 'exit';

  @override
  String get exitGameCancel => 'keep playing';

  @override
  String get gameTimeUpDrain => 'time\'s up! losing lives...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'try again';

  @override
  String get reviewModeHint => 'no timer · no lives lost';

  @override
  String get reviewModeSolved => 'solved!';

  @override
  String get reviewModeSolvedHint => 'nice — you got it.';

  @override
  String get reviewModeBackToMenu => 'back to menu';

  @override
  String get resultSolveThisPuzzle => 'solve your last puzzle';

  @override
  String get musicVolumeLabel => 'menu music';

  @override
  String get menuWelcomeGreeting => 'hi, welcome';

  @override
  String get menuWonBadge => 'won';

  @override
  String get menuRecordLabel => 'your record';

  @override
  String get menuNoRecordYet => 'no record yet';

  @override
  String get premiumActiveLabel => 'premium active';

  @override
  String get premiumActiveHint => 'all ads removed, thank you!';

  @override
  String premiumBuyButton(String price) {
    return 'remove ads $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'remove ads';

  @override
  String get premiumPurchaseSuccess => 'ads removed — thank you!';

  @override
  String premiumPurchaseError(String message) {
    return 'purchase failed: $message';
  }

  @override
  String get premiumRestoreEmpty => 'no purchases to restore.';

  @override
  String get premiumStoreUnavailable => 'store currently unavailable.';

  @override
  String get notifFallbackName => 'buddy';

  @override
  String get notifPromptTitle => 'enable notifications?';

  @override
  String get notifPromptBody =>
      'a small daily reminder at your chosen time. you can change it any time in settings.';

  @override
  String get notifPromptYes => 'enable';

  @override
  String get notifPromptNo => 'not now';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, your brain wants a workout';
  }

  @override
  String notifDaily1(String name) {
    return '5 minutes, one puzzle — $name?';
  }

  @override
  String notifDaily2(String name) {
    return '$name, your record is calling';
  }

  @override
  String notifDaily3(String name) {
    return 'a coffee and a puzzle — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, the numbers miss you';
  }

  @override
  String notifDaily5(String name) {
    return 'the grid paper waits, $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, sharp mind, sharp puzzles';
  }

  @override
  String notifDaily7(String name) {
    return '$name, today\'s challenge is ready';
  }

  @override
  String notifStreak0(String name) {
    return '$name, the numbers miss you — it\'s been 3 days';
  }

  @override
  String notifStreak1(String name) {
    return '$name, don\'t let your record gather dust';
  }

  @override
  String notifStreak2(String name) {
    return '$name, come back — let\'s solve a few';
  }

  @override
  String notifStreak3(String name) {
    return '$name, keep that brain sharp';
  }

  @override
  String get settingsNotificationsLabel => 'notifications';

  @override
  String get settingsNotificationsTime => 'time';

  @override
  String get commonDone => 'done';

  @override
  String get leaderboardOfflineTitle => 'you\'re offline';

  @override
  String get leaderboardOfflineHint =>
      'connect to the internet to see the leaderboard. you can still keep playing.';

  @override
  String get tutorialIntroTitle => 'welcome!';

  @override
  String get tutorialIntroBody =>
      'welcome to find math. you\'ll use 4 numbers to reach a target. let\'s solve one together and learn the system.';

  @override
  String get tutorialIntroStart => 'let\'s start';

  @override
  String tutorialStepTap(String token) {
    return 'now tap $token';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'you need to tap $token now';
  }

  @override
  String get tutorialSuccessTitle => 'well done!';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. multiplication runs before addition, parentheses group operations. you\'re ready!';

  @override
  String get tutorialSuccessGo => 'go to menu';

  @override
  String get comboRunTitle => 'combo run';

  @override
  String get comboRunHint => '1 wrong = game over';

  @override
  String get practiceTitle => 'practice';

  @override
  String get practiceHint => 'no pressure training';

  @override
  String get gameMilestone3 => 'nice!';

  @override
  String get gameMilestone5 => 'great!';

  @override
  String get gameMilestone10 => 'awesome!';

  @override
  String get gameMilestone15 => 'legendary!';

  @override
  String get gameMilestone20 => 'master!';

  @override
  String get gameHintDialogWatchAd => 'watch ad';

  @override
  String get gameHintDialogSpendPoints => 'spend 50 points';

  @override
  String resultNearMiss(String points) {
    return '$points points away from your record — one more?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'hi, $name';
  }

  @override
  String get dailyChallengeTitle => 'today\'s challenge';

  @override
  String get dailyChallengeAlreadyDone => 'already solved today!';

  @override
  String dailyChallengeNextIn(String time) {
    return 'in $time';
  }

  @override
  String highScoreLabel(String score) {
    return 'best: $score ★';
  }

  @override
  String get noScoreYet => 'no game yet';

  @override
  String get tutorialTitle => 'how to play';

  @override
  String get tutorialStep1 => 'Reach the target number.';

  @override
  String get tutorialStep2 =>
      'Combine the 4 given numbers with +, −, ×, ÷ and parentheses.';

  @override
  String get tutorialStep3 =>
      'Each number can be used only once — and all four must be used.';

  @override
  String get tutorialStep4 =>
      'Correct → +score, +time, next puzzle. Wrong → −1 life.';

  @override
  String get tutorialStep5 =>
      'Tap the hint button to reveal a piece of the solution (−50 points).';

  @override
  String get tutorialGotIt => 'got it';

  @override
  String get collectionEmptyTitle => 'your collection is empty';

  @override
  String get collectionEmptyHint =>
      'solve your first puzzle and start your collection!';

  @override
  String collectionTotalSolved(int count) {
    return '$count solved';
  }

  @override
  String get collectionFilterAll => 'all';

  @override
  String get rarityCommon => 'common';

  @override
  String get rarityUncommon => 'uncommon';

  @override
  String get rarityRare => 'rare';

  @override
  String get rarityEpic => 'epic';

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
    return 'solved on $date';
  }

  @override
  String get collectionDetailExample => 'example';

  @override
  String get collectionClose => 'close';

  @override
  String get usernameTitle => 'choose your username';

  @override
  String get usernameHint => 'this name will appear on the leaderboard';

  @override
  String get usernameRules => '3–16 characters, letters/numbers/underscore';

  @override
  String get usernameInvalid => 'invalid username';

  @override
  String get usernameContinue => 'continue';

  @override
  String get usernameLabel => 'username';

  @override
  String get usernameEdit => 'edit';

  @override
  String settingsAccountSignedInAs(String provider) {
    return 'signed in as $provider';
  }

  @override
  String get settingsAccountSignOut => 'sign out';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError => 'couldn\'t sign in. try again later.';

  @override
  String get signInConflictTitle => 'switch accounts?';

  @override
  String signInConflictBody(String provider) {
    return 'this $provider account is already linked to other game progress. if you continue, your CURRENT progress (score, streak, collection) on this device will be lost and you\'ll switch to the other account.';
  }

  @override
  String get signInConflictKeep => 'keep current';

  @override
  String get signInConflictReplace => 'switch & lose progress';

  @override
  String get leaderboardLinkBannerTitle => 'save your progress';

  @override
  String get leaderboardLinkBannerBody =>
      'your score lives only on this device. link Google or Apple so you don\'t lose it.';

  @override
  String get leaderboardLinkBannerCta => 'link';

  @override
  String get leaderboardLinkBannerDismiss => 'later';

  @override
  String get highScoreLinkPromptTitle => 'nice — new record!';

  @override
  String get highScoreLinkPromptBody =>
      'your score is now on the leaderboard. link your account so it stays with you even if you change phones.';

  @override
  String get highScoreLinkPromptCta => 'link account';

  @override
  String get highScoreLinkPromptDismiss => 'not now';

  @override
  String get deleteAccountLabel => 'delete account';

  @override
  String get deleteAccountConfirmTitle => 'delete your account?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'this device\'s score, streak, collection and username will be permanently erased. this can\'t be undone.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return 'your account on $provider, all scores, streak, collection and username will be permanently erased from this device and the leaderboard. this can\'t be undone.';
  }

  @override
  String get deleteAccountConfirmCancel => 'keep';

  @override
  String get deleteAccountConfirmDelete => 'delete forever';

  @override
  String get deleteAccountReauthTitle => 'verify it\'s you';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'for your safety, sign in with $provider once more before deleting.';
  }

  @override
  String get deleteAccountReauthContinue => 'continue';

  @override
  String get deleteAccountError =>
      'couldn\'t delete. check your connection and try again.';

  @override
  String get deleteAccountSuccess => 'your account has been deleted.';

  @override
  String get cloudRestoredSnack => 'previous progress restored from the cloud.';

  @override
  String signInSuccessSnack(String provider) {
    return 'signed in with $provider.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return 'signed in with $provider — previous progress restored.';
  }

  @override
  String get connectingLoader => 'connecting';

  @override
  String get usernameChangeUsedHint =>
      'you\'ve already changed your username once.';

  @override
  String get premiumPurchasingLoader => 'processing payment';

  @override
  String get premiumRestoringLoader => 'restoring purchases';

  @override
  String get premiumPendingSnack =>
      'your purchase is awaiting approval. you\'ll be notified when it\'s ready.';

  @override
  String get premiumErrNetwork =>
      'no connection. check your internet and try again.';

  @override
  String get premiumErrPayment =>
      'payment couldn\'t be completed. check your card or billing settings.';

  @override
  String get premiumErrProductNotFound =>
      'this purchase is temporarily unavailable. please try again later.';

  @override
  String get premiumErrNotAllowed =>
      'in-app purchases are disabled for this account.';

  @override
  String get premiumErrUnknown =>
      'something went wrong. please try again later.';

  @override
  String get flashTitle => 'flash math';

  @override
  String get flashShortHint => 'speed game';

  @override
  String get flashHintChipLabel => 'hint';

  @override
  String get flashHintAdChipLabel => 'watch ad';

  @override
  String flashStageLabel(int stage) {
    return 'stage $stage';
  }

  @override
  String get flashStageBannerHint => 'new difficulty!';

  @override
  String get leaderboardModeClassic => 'classic';

  @override
  String get leaderboardModeFlash => 'flash';

  @override
  String get menuRecordClassicLabel => 'classic';

  @override
  String get menuRecordFlashLabel => 'flash';

  @override
  String flashComboLabel(int count) {
    return '$count× COMBO!';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points fast!';
  }

  @override
  String get flashGetReady => 'get ready';

  @override
  String flashRoundLabel(int round) {
    return 'round $round';
  }

  @override
  String get flashScoreLabel => 'score';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'game over';

  @override
  String get flashYourScore => 'your score';

  @override
  String get flashBestScore => 'best';

  @override
  String get flashPlayAgain => 'play again';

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
  String get leaderboardEmptyTitle => 'no scores yet';

  @override
  String get leaderboardEmptyHint => 'be the first to score!';

  @override
  String unlockAtScore(int score) {
    return 'unlocks at $score ★';
  }

  @override
  String get sectionDifficulty => 'difficulty';

  @override
  String get difficultyEasy => 'easy';

  @override
  String get difficultyMedium => 'medium';

  @override
  String get difficultyHard => 'hard';

  @override
  String get difficultyMaster => 'master';

  @override
  String get pressBackAgainToExit => 'press back again to exit';

  @override
  String get resultWonTitle => 'well done!';

  @override
  String get resultLostTitle => 'round over';

  @override
  String get correctLabel => 'correct';

  @override
  String get wrongLabel => 'wrong';

  @override
  String get bestStreakLabel => 'longest streak';

  @override
  String get youSuffix => '  (you)';

  @override
  String get comingSoon => '— coming soon —';

  @override
  String get settingsTitle => 'settings';

  @override
  String get sectionLanguage => 'language';

  @override
  String get sectionAppearance => 'appearance';

  @override
  String get sectionSoundHaptic => 'sound and haptics';

  @override
  String get sectionAccount => 'account';

  @override
  String get sectionPremium => 'premium';

  @override
  String get sectionAbout => 'about';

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
  String get darkModeLabel => 'dark mode';

  @override
  String get soundLabel => 'sound';

  @override
  String get hapticLabel => 'haptic';

  @override
  String get onLabel => 'on';

  @override
  String get offLabel => 'off';

  @override
  String get signInWithGoogle => 'sign in with Google';

  @override
  String get signInWithApple => 'sign in with Apple';

  @override
  String get accountDescription =>
      'sign in to sync your scores and unlock cloud features';

  @override
  String get comingSoonBadge => 'soon';

  @override
  String get premiumRemoveAds => 'remove ads';

  @override
  String get premiumDescription => 'support the developer and remove all ads';

  @override
  String get buyButton => 'buy';

  @override
  String get restorePurchasesButton => 'restore purchases';

  @override
  String get privacyPolicyLabel => 'privacy policy';

  @override
  String get termsOfServiceLabel => 'terms of service';

  @override
  String get rateUsLabel => 'rate us';

  @override
  String versionLabel(String version) {
    return 'version $version';
  }

  @override
  String get aboutLabel => 'about';

  @override
  String get backLabel => 'back';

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
