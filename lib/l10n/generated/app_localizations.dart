import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// Application name (do not translate)
  ///
  /// In en, this message translates to:
  /// **'FindMath'**
  String get appName;

  /// Subtitle shown under the logo
  ///
  /// In en, this message translates to:
  /// **'head math game'**
  String get appTagline;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'menu'**
  String get navMenu;

  /// No description provided for @navCollection.
  ///
  /// In en, this message translates to:
  /// **'collection'**
  String get navCollection;

  /// No description provided for @navLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'leaderboard'**
  String get navLeaderboard;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'settings'**
  String get navSettings;

  /// No description provided for @playButton.
  ///
  /// In en, this message translates to:
  /// **'play'**
  String get playButton;

  /// No description provided for @playAgainButton.
  ///
  /// In en, this message translates to:
  /// **'play again'**
  String get playAgainButton;

  /// No description provided for @menuButton.
  ///
  /// In en, this message translates to:
  /// **'menu'**
  String get menuButton;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'sharpening the pencil...'**
  String get splashLoading;

  /// No description provided for @lastGameLabel.
  ///
  /// In en, this message translates to:
  /// **'your last game'**
  String get lastGameLabel;

  /// Best score with star
  ///
  /// In en, this message translates to:
  /// **'best: {score} ★'**
  String bestScoreLabel(String score);

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'score'**
  String get scoreLabel;

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'streak'**
  String get streakLabel;

  /// No description provided for @answerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'answer'**
  String get answerPlaceholder;

  /// No description provided for @gameTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'target'**
  String get gameTargetLabel;

  /// No description provided for @gameExpressionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'build your expression'**
  String get gameExpressionPlaceholder;

  /// No description provided for @gameSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'ok'**
  String get gameSubmitButton;

  /// No description provided for @gameHintLabel.
  ///
  /// In en, this message translates to:
  /// **'hint'**
  String get gameHintLabel;

  /// No description provided for @gameSkipLabel.
  ///
  /// In en, this message translates to:
  /// **'skip'**
  String get gameSkipLabel;

  /// No description provided for @gameUseAllFour.
  ///
  /// In en, this message translates to:
  /// **'use all four numbers'**
  String get gameUseAllFour;

  /// No description provided for @gameHintReveal.
  ///
  /// In en, this message translates to:
  /// **'hint: {fragment}...'**
  String gameHintReveal(String fragment);

  /// No description provided for @gameLivePreview.
  ///
  /// In en, this message translates to:
  /// **'= {value}'**
  String gameLivePreview(String value);

  /// No description provided for @exitGameTitle.
  ///
  /// In en, this message translates to:
  /// **'exit game?'**
  String get exitGameTitle;

  /// No description provided for @exitGameMessage.
  ///
  /// In en, this message translates to:
  /// **'your current run will end and your score will be saved.'**
  String get exitGameMessage;

  /// No description provided for @exitGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'exit'**
  String get exitGameConfirm;

  /// No description provided for @exitGameCancel.
  ///
  /// In en, this message translates to:
  /// **'keep playing'**
  String get exitGameCancel;

  /// No description provided for @gameTimeUpDrain.
  ///
  /// In en, this message translates to:
  /// **'time\'s up! losing lives...'**
  String get gameTimeUpDrain;

  /// No description provided for @gameLiveResultLabel.
  ///
  /// In en, this message translates to:
  /// **'= {value}'**
  String gameLiveResultLabel(String value);

  /// No description provided for @reviewModeTitle.
  ///
  /// In en, this message translates to:
  /// **'try again'**
  String get reviewModeTitle;

  /// No description provided for @reviewModeHint.
  ///
  /// In en, this message translates to:
  /// **'no timer · no lives lost'**
  String get reviewModeHint;

  /// No description provided for @reviewModeSolved.
  ///
  /// In en, this message translates to:
  /// **'solved!'**
  String get reviewModeSolved;

  /// No description provided for @reviewModeSolvedHint.
  ///
  /// In en, this message translates to:
  /// **'nice — you got it.'**
  String get reviewModeSolvedHint;

  /// No description provided for @reviewModeBackToMenu.
  ///
  /// In en, this message translates to:
  /// **'back to menu'**
  String get reviewModeBackToMenu;

  /// No description provided for @resultSolveThisPuzzle.
  ///
  /// In en, this message translates to:
  /// **'solve your last puzzle'**
  String get resultSolveThisPuzzle;

  /// No description provided for @musicVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'menu music'**
  String get musicVolumeLabel;

  /// No description provided for @menuWelcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'hi, welcome'**
  String get menuWelcomeGreeting;

  /// No description provided for @menuWonBadge.
  ///
  /// In en, this message translates to:
  /// **'won'**
  String get menuWonBadge;

  /// No description provided for @menuRecordLabel.
  ///
  /// In en, this message translates to:
  /// **'your record'**
  String get menuRecordLabel;

  /// No description provided for @menuNoRecordYet.
  ///
  /// In en, this message translates to:
  /// **'no record yet'**
  String get menuNoRecordYet;

  /// No description provided for @premiumActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'premium active'**
  String get premiumActiveLabel;

  /// No description provided for @premiumActiveHint.
  ///
  /// In en, this message translates to:
  /// **'all ads removed, thank you!'**
  String get premiumActiveHint;

  /// No description provided for @premiumBuyButton.
  ///
  /// In en, this message translates to:
  /// **'remove ads {price}'**
  String premiumBuyButton(String price);

  /// No description provided for @premiumBuyButtonNoPrice.
  ///
  /// In en, this message translates to:
  /// **'remove ads'**
  String get premiumBuyButtonNoPrice;

  /// No description provided for @premiumPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'ads removed — thank you!'**
  String get premiumPurchaseSuccess;

  /// No description provided for @premiumPurchaseError.
  ///
  /// In en, this message translates to:
  /// **'purchase failed: {message}'**
  String premiumPurchaseError(String message);

  /// No description provided for @premiumRestoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'no purchases to restore.'**
  String get premiumRestoreEmpty;

  /// No description provided for @premiumStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'store currently unavailable.'**
  String get premiumStoreUnavailable;

  /// No description provided for @notifFallbackName.
  ///
  /// In en, this message translates to:
  /// **'buddy'**
  String get notifFallbackName;

  /// No description provided for @notifPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'enable notifications?'**
  String get notifPromptTitle;

  /// No description provided for @notifPromptBody.
  ///
  /// In en, this message translates to:
  /// **'a small daily reminder at your chosen time. you can change it any time in settings.'**
  String get notifPromptBody;

  /// No description provided for @notifPromptYes.
  ///
  /// In en, this message translates to:
  /// **'enable'**
  String get notifPromptYes;

  /// No description provided for @notifPromptNo.
  ///
  /// In en, this message translates to:
  /// **'not now'**
  String get notifPromptNo;

  /// No description provided for @notifAppTitle.
  ///
  /// In en, this message translates to:
  /// **'find math'**
  String get notifAppTitle;

  /// No description provided for @notifDaily0.
  ///
  /// In en, this message translates to:
  /// **'{name}, your brain wants a workout'**
  String notifDaily0(String name);

  /// No description provided for @notifDaily1.
  ///
  /// In en, this message translates to:
  /// **'5 minutes, one puzzle — {name}?'**
  String notifDaily1(String name);

  /// No description provided for @notifDaily2.
  ///
  /// In en, this message translates to:
  /// **'{name}, your record is calling'**
  String notifDaily2(String name);

  /// No description provided for @notifDaily3.
  ///
  /// In en, this message translates to:
  /// **'a coffee and a puzzle — {name}'**
  String notifDaily3(String name);

  /// No description provided for @notifDaily4.
  ///
  /// In en, this message translates to:
  /// **'{name}, the numbers miss you'**
  String notifDaily4(String name);

  /// No description provided for @notifDaily5.
  ///
  /// In en, this message translates to:
  /// **'the grid paper waits, {name}'**
  String notifDaily5(String name);

  /// No description provided for @notifDaily6.
  ///
  /// In en, this message translates to:
  /// **'{name}, sharp mind, sharp puzzles'**
  String notifDaily6(String name);

  /// No description provided for @notifDaily7.
  ///
  /// In en, this message translates to:
  /// **'{name}, today\'s challenge is ready'**
  String notifDaily7(String name);

  /// No description provided for @notifStreak0.
  ///
  /// In en, this message translates to:
  /// **'{name}, the numbers miss you — it\'s been 3 days'**
  String notifStreak0(String name);

  /// No description provided for @notifStreak1.
  ///
  /// In en, this message translates to:
  /// **'{name}, don\'t let your record gather dust'**
  String notifStreak1(String name);

  /// No description provided for @notifStreak2.
  ///
  /// In en, this message translates to:
  /// **'{name}, come back — let\'s solve a few'**
  String notifStreak2(String name);

  /// No description provided for @notifStreak3.
  ///
  /// In en, this message translates to:
  /// **'{name}, keep that brain sharp'**
  String notifStreak3(String name);

  /// No description provided for @settingsNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'notifications'**
  String get settingsNotificationsLabel;

  /// No description provided for @settingsNotificationsTime.
  ///
  /// In en, this message translates to:
  /// **'time'**
  String get settingsNotificationsTime;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get commonDone;

  /// No description provided for @leaderboardOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'you\'re offline'**
  String get leaderboardOfflineTitle;

  /// No description provided for @leaderboardOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'connect to the internet to see the leaderboard. you can still keep playing.'**
  String get leaderboardOfflineHint;

  /// No description provided for @tutorialIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'welcome!'**
  String get tutorialIntroTitle;

  /// No description provided for @tutorialIntroBody.
  ///
  /// In en, this message translates to:
  /// **'welcome to find math. you\'ll use 4 numbers to reach a target. let\'s solve one together and learn the system.'**
  String get tutorialIntroBody;

  /// No description provided for @tutorialIntroStart.
  ///
  /// In en, this message translates to:
  /// **'let\'s start'**
  String get tutorialIntroStart;

  /// No description provided for @tutorialStepTap.
  ///
  /// In en, this message translates to:
  /// **'now tap {token}'**
  String tutorialStepTap(String token);

  /// No description provided for @tutorialStepWrong.
  ///
  /// In en, this message translates to:
  /// **'you need to tap {token} now'**
  String tutorialStepWrong(String token);

  /// No description provided for @tutorialSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'well done!'**
  String get tutorialSuccessTitle;

  /// No description provided for @tutorialSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'(1×2) + (4×3) = 14. multiplication runs before addition, parentheses group operations. you\'re ready!'**
  String get tutorialSuccessBody;

  /// No description provided for @tutorialSuccessGo.
  ///
  /// In en, this message translates to:
  /// **'go to menu'**
  String get tutorialSuccessGo;

  /// No description provided for @comboRunTitle.
  ///
  /// In en, this message translates to:
  /// **'combo run'**
  String get comboRunTitle;

  /// No description provided for @comboRunHint.
  ///
  /// In en, this message translates to:
  /// **'1 wrong = game over'**
  String get comboRunHint;

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'practice'**
  String get practiceTitle;

  /// No description provided for @practiceHint.
  ///
  /// In en, this message translates to:
  /// **'no pressure training'**
  String get practiceHint;

  /// No description provided for @gameMilestone3.
  ///
  /// In en, this message translates to:
  /// **'nice!'**
  String get gameMilestone3;

  /// No description provided for @gameMilestone5.
  ///
  /// In en, this message translates to:
  /// **'great!'**
  String get gameMilestone5;

  /// No description provided for @gameMilestone10.
  ///
  /// In en, this message translates to:
  /// **'awesome!'**
  String get gameMilestone10;

  /// No description provided for @gameMilestone15.
  ///
  /// In en, this message translates to:
  /// **'legendary!'**
  String get gameMilestone15;

  /// No description provided for @gameMilestone20.
  ///
  /// In en, this message translates to:
  /// **'master!'**
  String get gameMilestone20;

  /// No description provided for @gameHintDialogWatchAd.
  ///
  /// In en, this message translates to:
  /// **'watch ad'**
  String get gameHintDialogWatchAd;

  /// No description provided for @gameHintDialogSpendPoints.
  ///
  /// In en, this message translates to:
  /// **'spend 50 points'**
  String get gameHintDialogSpendPoints;

  /// No description provided for @resultNearMiss.
  ///
  /// In en, this message translates to:
  /// **'{points} points away from your record — one more?'**
  String resultNearMiss(String points);

  /// No description provided for @menuWelcomeGreetingNamed.
  ///
  /// In en, this message translates to:
  /// **'hi, {name}'**
  String menuWelcomeGreetingNamed(String name);

  /// No description provided for @dailyChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'today\'s challenge'**
  String get dailyChallengeTitle;

  /// No description provided for @dailyChallengeAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'already solved today!'**
  String get dailyChallengeAlreadyDone;

  /// No description provided for @dailyChallengeNextIn.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String dailyChallengeNextIn(String time);

  /// No description provided for @highScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'best: {score} ★'**
  String highScoreLabel(String score);

  /// No description provided for @noScoreYet.
  ///
  /// In en, this message translates to:
  /// **'no game yet'**
  String get noScoreYet;

  /// No description provided for @tutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'how to play'**
  String get tutorialTitle;

  /// No description provided for @tutorialStep1.
  ///
  /// In en, this message translates to:
  /// **'Reach the target number.'**
  String get tutorialStep1;

  /// No description provided for @tutorialStep2.
  ///
  /// In en, this message translates to:
  /// **'Combine the 4 given numbers with +, −, ×, ÷ and parentheses.'**
  String get tutorialStep2;

  /// No description provided for @tutorialStep3.
  ///
  /// In en, this message translates to:
  /// **'Each number can be used only once — and all four must be used.'**
  String get tutorialStep3;

  /// No description provided for @tutorialStep4.
  ///
  /// In en, this message translates to:
  /// **'Correct → +score, +time, next puzzle. Wrong → −1 life.'**
  String get tutorialStep4;

  /// No description provided for @tutorialStep5.
  ///
  /// In en, this message translates to:
  /// **'Tap the hint button to reveal a piece of the solution (−50 points).'**
  String get tutorialStep5;

  /// No description provided for @tutorialGotIt.
  ///
  /// In en, this message translates to:
  /// **'got it'**
  String get tutorialGotIt;

  /// No description provided for @collectionEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'your collection is empty'**
  String get collectionEmptyTitle;

  /// No description provided for @collectionEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'solve your first puzzle and start your collection!'**
  String get collectionEmptyHint;

  /// No description provided for @collectionTotalSolved.
  ///
  /// In en, this message translates to:
  /// **'{count} solved'**
  String collectionTotalSolved(int count);

  /// No description provided for @collectionFilterAll.
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get collectionFilterAll;

  /// No description provided for @rarityCommon.
  ///
  /// In en, this message translates to:
  /// **'common'**
  String get rarityCommon;

  /// No description provided for @rarityUncommon.
  ///
  /// In en, this message translates to:
  /// **'uncommon'**
  String get rarityUncommon;

  /// No description provided for @rarityRare.
  ///
  /// In en, this message translates to:
  /// **'rare'**
  String get rarityRare;

  /// No description provided for @rarityEpic.
  ///
  /// In en, this message translates to:
  /// **'epic'**
  String get rarityEpic;

  /// No description provided for @collectionDetailSolutions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 solution} other{{count} solutions}}'**
  String collectionDetailSolutions(int count);

  /// No description provided for @collectionDetailSolvedAt.
  ///
  /// In en, this message translates to:
  /// **'solved on {date}'**
  String collectionDetailSolvedAt(String date);

  /// No description provided for @collectionDetailExample.
  ///
  /// In en, this message translates to:
  /// **'example'**
  String get collectionDetailExample;

  /// No description provided for @collectionClose.
  ///
  /// In en, this message translates to:
  /// **'close'**
  String get collectionClose;

  /// No description provided for @usernameTitle.
  ///
  /// In en, this message translates to:
  /// **'choose your username'**
  String get usernameTitle;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'this name will appear on the leaderboard'**
  String get usernameHint;

  /// No description provided for @usernameRules.
  ///
  /// In en, this message translates to:
  /// **'3–16 characters, letters/numbers/underscore'**
  String get usernameRules;

  /// No description provided for @usernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'invalid username'**
  String get usernameInvalid;

  /// No description provided for @usernameContinue.
  ///
  /// In en, this message translates to:
  /// **'continue'**
  String get usernameContinue;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'username'**
  String get usernameLabel;

  /// No description provided for @usernameEdit.
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get usernameEdit;

  /// No description provided for @settingsAccountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'signed in as {provider}'**
  String settingsAccountSignedInAs(String provider);

  /// No description provided for @settingsAccountSignOut.
  ///
  /// In en, this message translates to:
  /// **'sign out'**
  String get settingsAccountSignOut;

  /// No description provided for @providerGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get providerGoogle;

  /// No description provided for @providerApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get providerApple;

  /// No description provided for @signInError.
  ///
  /// In en, this message translates to:
  /// **'couldn\'t sign in. try again later.'**
  String get signInError;

  /// No description provided for @signInConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'switch accounts?'**
  String get signInConflictTitle;

  /// No description provided for @signInConflictBody.
  ///
  /// In en, this message translates to:
  /// **'this {provider} account is already linked to other game progress. if you continue, your CURRENT progress (score, streak, collection) on this device will be lost and you\'ll switch to the other account.'**
  String signInConflictBody(String provider);

  /// No description provided for @signInConflictKeep.
  ///
  /// In en, this message translates to:
  /// **'keep current'**
  String get signInConflictKeep;

  /// No description provided for @signInConflictReplace.
  ///
  /// In en, this message translates to:
  /// **'switch & lose progress'**
  String get signInConflictReplace;

  /// No description provided for @leaderboardLinkBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'save your progress'**
  String get leaderboardLinkBannerTitle;

  /// No description provided for @leaderboardLinkBannerBody.
  ///
  /// In en, this message translates to:
  /// **'your score lives only on this device. link Google or Apple so you don\'t lose it.'**
  String get leaderboardLinkBannerBody;

  /// No description provided for @leaderboardLinkBannerCta.
  ///
  /// In en, this message translates to:
  /// **'link'**
  String get leaderboardLinkBannerCta;

  /// No description provided for @leaderboardLinkBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'later'**
  String get leaderboardLinkBannerDismiss;

  /// No description provided for @highScoreLinkPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'nice — new record!'**
  String get highScoreLinkPromptTitle;

  /// No description provided for @highScoreLinkPromptBody.
  ///
  /// In en, this message translates to:
  /// **'your score is now on the leaderboard. link your account so it stays with you even if you change phones.'**
  String get highScoreLinkPromptBody;

  /// No description provided for @highScoreLinkPromptCta.
  ///
  /// In en, this message translates to:
  /// **'link account'**
  String get highScoreLinkPromptCta;

  /// No description provided for @highScoreLinkPromptDismiss.
  ///
  /// In en, this message translates to:
  /// **'not now'**
  String get highScoreLinkPromptDismiss;

  /// No description provided for @deleteAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'delete account'**
  String get deleteAccountLabel;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBodyAnon.
  ///
  /// In en, this message translates to:
  /// **'this device\'s score, streak, collection and username will be permanently erased. this can\'t be undone.'**
  String get deleteAccountConfirmBodyAnon;

  /// No description provided for @deleteAccountConfirmBodyLinked.
  ///
  /// In en, this message translates to:
  /// **'your account on {provider}, all scores, streak, collection and username will be permanently erased from this device and the leaderboard. this can\'t be undone.'**
  String deleteAccountConfirmBodyLinked(String provider);

  /// No description provided for @deleteAccountConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'keep'**
  String get deleteAccountConfirmCancel;

  /// No description provided for @deleteAccountConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'delete forever'**
  String get deleteAccountConfirmDelete;

  /// No description provided for @deleteAccountReauthTitle.
  ///
  /// In en, this message translates to:
  /// **'verify it\'s you'**
  String get deleteAccountReauthTitle;

  /// No description provided for @deleteAccountReauthBody.
  ///
  /// In en, this message translates to:
  /// **'for your safety, sign in with {provider} once more before deleting.'**
  String deleteAccountReauthBody(String provider);

  /// No description provided for @deleteAccountReauthContinue.
  ///
  /// In en, this message translates to:
  /// **'continue'**
  String get deleteAccountReauthContinue;

  /// No description provided for @deleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'couldn\'t delete. check your connection and try again.'**
  String get deleteAccountError;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'your account has been deleted.'**
  String get deleteAccountSuccess;

  /// No description provided for @cloudRestoredSnack.
  ///
  /// In en, this message translates to:
  /// **'previous progress restored from the cloud.'**
  String get cloudRestoredSnack;

  /// No description provided for @signInSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'signed in with {provider}.'**
  String signInSuccessSnack(String provider);

  /// No description provided for @signInSuccessWithRestoreSnack.
  ///
  /// In en, this message translates to:
  /// **'signed in with {provider} — previous progress restored.'**
  String signInSuccessWithRestoreSnack(String provider);

  /// No description provided for @connectingLoader.
  ///
  /// In en, this message translates to:
  /// **'connecting'**
  String get connectingLoader;

  /// No description provided for @usernameChangeUsedHint.
  ///
  /// In en, this message translates to:
  /// **'you\'ve already changed your username once.'**
  String get usernameChangeUsedHint;

  /// No description provided for @premiumPurchasingLoader.
  ///
  /// In en, this message translates to:
  /// **'processing payment'**
  String get premiumPurchasingLoader;

  /// No description provided for @premiumRestoringLoader.
  ///
  /// In en, this message translates to:
  /// **'restoring purchases'**
  String get premiumRestoringLoader;

  /// No description provided for @premiumPendingSnack.
  ///
  /// In en, this message translates to:
  /// **'your purchase is awaiting approval. you\'ll be notified when it\'s ready.'**
  String get premiumPendingSnack;

  /// No description provided for @premiumErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'no connection. check your internet and try again.'**
  String get premiumErrNetwork;

  /// No description provided for @premiumErrPayment.
  ///
  /// In en, this message translates to:
  /// **'payment couldn\'t be completed. check your card or billing settings.'**
  String get premiumErrPayment;

  /// No description provided for @premiumErrProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'this purchase is temporarily unavailable. please try again later.'**
  String get premiumErrProductNotFound;

  /// No description provided for @premiumErrNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'in-app purchases are disabled for this account.'**
  String get premiumErrNotAllowed;

  /// No description provided for @premiumErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'something went wrong. please try again later.'**
  String get premiumErrUnknown;

  /// No description provided for @flashTitle.
  ///
  /// In en, this message translates to:
  /// **'flash math'**
  String get flashTitle;

  /// No description provided for @flashShortHint.
  ///
  /// In en, this message translates to:
  /// **'speed game'**
  String get flashShortHint;

  /// No description provided for @flashHintChipLabel.
  ///
  /// In en, this message translates to:
  /// **'hint'**
  String get flashHintChipLabel;

  /// No description provided for @flashHintAdChipLabel.
  ///
  /// In en, this message translates to:
  /// **'watch ad'**
  String get flashHintAdChipLabel;

  /// No description provided for @flashStageLabel.
  ///
  /// In en, this message translates to:
  /// **'stage {stage}'**
  String flashStageLabel(int stage);

  /// No description provided for @flashStageBannerHint.
  ///
  /// In en, this message translates to:
  /// **'new difficulty!'**
  String get flashStageBannerHint;

  /// No description provided for @leaderboardModeClassic.
  ///
  /// In en, this message translates to:
  /// **'classic'**
  String get leaderboardModeClassic;

  /// No description provided for @leaderboardModeFlash.
  ///
  /// In en, this message translates to:
  /// **'flash'**
  String get leaderboardModeFlash;

  /// No description provided for @menuRecordClassicLabel.
  ///
  /// In en, this message translates to:
  /// **'classic'**
  String get menuRecordClassicLabel;

  /// No description provided for @menuRecordFlashLabel.
  ///
  /// In en, this message translates to:
  /// **'flash'**
  String get menuRecordFlashLabel;

  /// No description provided for @flashComboLabel.
  ///
  /// In en, this message translates to:
  /// **'{count}× COMBO!'**
  String flashComboLabel(int count);

  /// No description provided for @flashSpeedBonusLabel.
  ///
  /// In en, this message translates to:
  /// **'+{points} fast!'**
  String flashSpeedBonusLabel(int points);

  /// No description provided for @flashGetReady.
  ///
  /// In en, this message translates to:
  /// **'get ready'**
  String get flashGetReady;

  /// No description provided for @flashRoundLabel.
  ///
  /// In en, this message translates to:
  /// **'round {round}'**
  String flashRoundLabel(int round);

  /// No description provided for @flashScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'score'**
  String get flashScoreLabel;

  /// No description provided for @flashEqualsPrompt.
  ///
  /// In en, this message translates to:
  /// **'= ?'**
  String get flashEqualsPrompt;

  /// No description provided for @flashGameOver.
  ///
  /// In en, this message translates to:
  /// **'game over'**
  String get flashGameOver;

  /// No description provided for @flashYourScore.
  ///
  /// In en, this message translates to:
  /// **'your score'**
  String get flashYourScore;

  /// No description provided for @flashBestScore.
  ///
  /// In en, this message translates to:
  /// **'best'**
  String get flashBestScore;

  /// No description provided for @flashPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'play again'**
  String get flashPlayAgain;

  /// No description provided for @flashBackToMenu.
  ///
  /// In en, this message translates to:
  /// **'menu'**
  String get flashBackToMenu;

  /// No description provided for @flashNewBestBanner.
  ///
  /// In en, this message translates to:
  /// **'new record!'**
  String get flashNewBestBanner;

  /// No description provided for @flashStatStage.
  ///
  /// In en, this message translates to:
  /// **'stage'**
  String get flashStatStage;

  /// No description provided for @flashStatRound.
  ///
  /// In en, this message translates to:
  /// **'rounds'**
  String get flashStatRound;

  /// No description provided for @flashStatStreak.
  ///
  /// In en, this message translates to:
  /// **'best streak'**
  String get flashStatStreak;

  /// No description provided for @flashStatCorrect.
  ///
  /// In en, this message translates to:
  /// **'correct'**
  String get flashStatCorrect;

  /// No description provided for @flashStatWrong.
  ///
  /// In en, this message translates to:
  /// **'wrong'**
  String get flashStatWrong;

  /// No description provided for @leaderboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'no scores yet'**
  String get leaderboardEmptyTitle;

  /// No description provided for @leaderboardEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'be the first to score!'**
  String get leaderboardEmptyHint;

  /// No description provided for @unlockAtScore.
  ///
  /// In en, this message translates to:
  /// **'unlocks at {score} ★'**
  String unlockAtScore(int score);

  /// No description provided for @sectionDifficulty.
  ///
  /// In en, this message translates to:
  /// **'difficulty'**
  String get sectionDifficulty;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'hard'**
  String get difficultyHard;

  /// No description provided for @difficultyMaster.
  ///
  /// In en, this message translates to:
  /// **'master'**
  String get difficultyMaster;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @resultWonTitle.
  ///
  /// In en, this message translates to:
  /// **'well done!'**
  String get resultWonTitle;

  /// No description provided for @resultLostTitle.
  ///
  /// In en, this message translates to:
  /// **'round over'**
  String get resultLostTitle;

  /// No description provided for @correctLabel.
  ///
  /// In en, this message translates to:
  /// **'correct'**
  String get correctLabel;

  /// No description provided for @wrongLabel.
  ///
  /// In en, this message translates to:
  /// **'wrong'**
  String get wrongLabel;

  /// No description provided for @bestStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'longest streak'**
  String get bestStreakLabel;

  /// No description provided for @youSuffix.
  ///
  /// In en, this message translates to:
  /// **'  (you)'**
  String get youSuffix;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'— coming soon —'**
  String get comingSoon;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'settings'**
  String get settingsTitle;

  /// No description provided for @sectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'language'**
  String get sectionLanguage;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionSoundHaptic.
  ///
  /// In en, this message translates to:
  /// **'sound and haptics'**
  String get sectionSoundHaptic;

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get sectionAccount;

  /// No description provided for @sectionPremium.
  ///
  /// In en, this message translates to:
  /// **'premium'**
  String get sectionPremium;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'about'**
  String get sectionAbout;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @darkModeLabel.
  ///
  /// In en, this message translates to:
  /// **'dark mode'**
  String get darkModeLabel;

  /// No description provided for @soundLabel.
  ///
  /// In en, this message translates to:
  /// **'sound'**
  String get soundLabel;

  /// No description provided for @hapticLabel.
  ///
  /// In en, this message translates to:
  /// **'haptic'**
  String get hapticLabel;

  /// No description provided for @onLabel.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get onLabel;

  /// No description provided for @offLabel.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get offLabel;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @accountDescription.
  ///
  /// In en, this message translates to:
  /// **'sign in to sync your scores and unlock cloud features'**
  String get accountDescription;

  /// No description provided for @comingSoonBadge.
  ///
  /// In en, this message translates to:
  /// **'soon'**
  String get comingSoonBadge;

  /// No description provided for @premiumRemoveAds.
  ///
  /// In en, this message translates to:
  /// **'remove ads'**
  String get premiumRemoveAds;

  /// No description provided for @premiumDescription.
  ///
  /// In en, this message translates to:
  /// **'support the developer and remove all ads'**
  String get premiumDescription;

  /// No description provided for @buyButton.
  ///
  /// In en, this message translates to:
  /// **'buy'**
  String get buyButton;

  /// No description provided for @restorePurchasesButton.
  ///
  /// In en, this message translates to:
  /// **'restore purchases'**
  String get restorePurchasesButton;

  /// No description provided for @privacyPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get privacyPolicyLabel;

  /// No description provided for @termsOfServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'terms of service'**
  String get termsOfServiceLabel;

  /// No description provided for @rateUsLabel.
  ///
  /// In en, this message translates to:
  /// **'rate us'**
  String get rateUsLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'version {version}'**
  String versionLabel(String version);

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'about'**
  String get aboutLabel;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'back'**
  String get backLabel;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutContent.
  ///
  /// In en, this message translates to:
  /// **'FindMath is a head-math game with a hand-drawn, paper-and-pencil aesthetic.\n\nIt is designed to be fun, fast, and approachable for all ages — from kids practicing arithmetic to adults sharpening their mental math.\n\nDeveloped with care. Thanks for playing.'**
  String get aboutContent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'pt',
    'ru',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
