// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'игра в устный счёт';

  @override
  String get navMenu => 'меню';

  @override
  String get navCollection => 'коллекция';

  @override
  String get navLeaderboard => 'рейтинг';

  @override
  String get navSettings => 'настройки';

  @override
  String get playButton => 'играть';

  @override
  String get playAgainButton => 'играть снова';

  @override
  String get menuButton => 'меню';

  @override
  String get splashLoading => 'точим карандаш...';

  @override
  String get lastGameLabel => 'твоя последняя игра';

  @override
  String bestScoreLabel(String score) {
    return 'лучший: $score ★';
  }

  @override
  String get scoreLabel => 'очки';

  @override
  String get streakLabel => 'серия';

  @override
  String get answerPlaceholder => 'ответ';

  @override
  String get gameTargetLabel => 'цель';

  @override
  String get gameExpressionPlaceholder => 'составь выражение';

  @override
  String get gameSubmitButton => 'ок';

  @override
  String get gameHintLabel => 'подсказка';

  @override
  String get gameSkipLabel => 'пропустить';

  @override
  String get gameUseAllFour => 'используй все четыре числа';

  @override
  String gameHintReveal(String fragment) {
    return 'подсказка: $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => 'выйти из игры?';

  @override
  String get exitGameMessage => 'текущая игра завершится и счёт сохранится.';

  @override
  String get exitGameConfirm => 'выйти';

  @override
  String get exitGameCancel => 'продолжить';

  @override
  String get gameTimeUpDrain => 'время вышло! теряете жизни...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'попробовать снова';

  @override
  String get reviewModeHint => 'без таймера · без потери жизней';

  @override
  String get reviewModeSolved => 'решено!';

  @override
  String get reviewModeSolvedHint => 'отлично, у тебя получилось.';

  @override
  String get reviewModeBackToMenu => 'в меню';

  @override
  String get resultSolveThisPuzzle => 'решить последнюю задачу';

  @override
  String get musicVolumeLabel => 'музыка меню';

  @override
  String get menuWelcomeGreeting => 'привет, добро пожаловать';

  @override
  String get menuWonBadge => 'победа';

  @override
  String get menuRecordLabel => 'твой рекорд';

  @override
  String get menuNoRecordYet => 'пока нет';

  @override
  String get premiumActiveLabel => 'premium активен';

  @override
  String get premiumActiveHint => 'реклама отключена, спасибо!';

  @override
  String premiumBuyButton(String price) {
    return 'убрать рекламу $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'убрать рекламу';

  @override
  String get premiumPurchaseSuccess => 'реклама убрана — спасибо!';

  @override
  String premiumPurchaseError(String message) {
    return 'покупка не удалась: $message';
  }

  @override
  String get premiumRestoreEmpty => 'нет покупок для восстановления.';

  @override
  String get premiumStoreUnavailable => 'магазин недоступен.';

  @override
  String get notifFallbackName => 'друг';

  @override
  String get notifPromptTitle => 'включить уведомления?';

  @override
  String get notifPromptBody =>
      'небольшое ежедневное напоминание в выбранное тобой время. в настройках можно поменять в любой момент.';

  @override
  String get notifPromptYes => 'включить';

  @override
  String get notifPromptNo => 'не сейчас';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, разомни мозг — 1 пазл ждёт';
  }

  @override
  String notifDaily1(String name) {
    return 'привет $name, 5 минут для мозга';
  }

  @override
  String notifDaily2(String name) {
    return '$name, твой рекорд скучает';
  }

  @override
  String notifDaily3(String name) {
    return 'кофе и пазл — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, числа хотят поговорить';
  }

  @override
  String notifDaily5(String name) {
    return 'клетчатая бумага ждёт, $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, острый ум — острые пазлы';
  }

  @override
  String notifDaily7(String name) {
    return '$name, задача дня готова';
  }

  @override
  String notifStreak0(String name) {
    return '$name, числа скучают — уже 3 дня';
  }

  @override
  String notifStreak1(String name) {
    return '$name, пусть рекорд не пылится';
  }

  @override
  String notifStreak2(String name) {
    return '$name, возвращайся — решим парочку';
  }

  @override
  String notifStreak3(String name) {
    return '$name, держи ум острым';
  }

  @override
  String get settingsNotificationsLabel => 'уведомления';

  @override
  String get settingsNotificationsTime => 'время';

  @override
  String get commonDone => 'готово';

  @override
  String get leaderboardOfflineTitle => 'ты офлайн';

  @override
  String get leaderboardOfflineHint =>
      'подключись к интернету, чтобы увидеть таблицу. играть можно и без сети.';

  @override
  String get tutorialIntroTitle => 'добро пожаловать!';

  @override
  String get tutorialIntroBody =>
      'добро пожаловать в find math. ты будешь использовать 4 числа, чтобы достичь цели. давай решим одну вместе и изучим систему.';

  @override
  String get tutorialIntroStart => 'начнём';

  @override
  String tutorialStepTap(String token) {
    return 'теперь нажми $token';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'нужно нажать $token';
  }

  @override
  String get tutorialSuccessTitle => 'отлично!';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. умножение перед сложением, скобки группируют. ты готов!';

  @override
  String get tutorialSuccessGo => 'в меню';

  @override
  String get comboRunTitle => 'режим цепочки';

  @override
  String get comboRunHint => '1 ошибка = конец';

  @override
  String get practiceTitle => 'тренировка';

  @override
  String get practiceHint => 'без давления';

  @override
  String get gameMilestone3 => 'отлично!';

  @override
  String get gameMilestone5 => 'супер!';

  @override
  String get gameMilestone10 => 'невероятно!';

  @override
  String get gameMilestone15 => 'легенда!';

  @override
  String get gameMilestone20 => 'мастер!';

  @override
  String get gameHintDialogWatchAd => 'посмотреть рекламу';

  @override
  String get gameHintDialogSpendPoints => 'потратить 50 очков';

  @override
  String resultNearMiss(String points) {
    return 'до рекорда не хватило $points очков — ещё разок?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'привет, $name';
  }

  @override
  String get dailyChallengeTitle => 'задача дня';

  @override
  String get dailyChallengeAlreadyDone => 'сегодня уже решено!';

  @override
  String dailyChallengeNextIn(String time) {
    return 'через $time';
  }

  @override
  String highScoreLabel(String score) {
    return 'лучший: $score ★';
  }

  @override
  String get noScoreYet => 'пока нет игр';

  @override
  String get tutorialTitle => 'как играть';

  @override
  String get tutorialStep1 => 'Достигни целевого числа.';

  @override
  String get tutorialStep2 => 'Комбинируй 4 числа с +, −, ×, ÷ и скобками.';

  @override
  String get tutorialStep3 =>
      'Каждое число можно использовать только раз — нужно использовать все четыре.';

  @override
  String get tutorialStep4 =>
      'Верно → +очки, +время, следующее. Неверно → −1 жизнь.';

  @override
  String get tutorialStep5 =>
      'Кнопка подсказки откроет часть решения (−50 очков).';

  @override
  String get tutorialGotIt => 'понятно';

  @override
  String get collectionEmptyTitle => 'коллекция пуста';

  @override
  String get collectionEmptyHint =>
      'реши первую задачу и начни свою коллекцию!';

  @override
  String collectionTotalSolved(int count) {
    return '$count решено';
  }

  @override
  String get collectionFilterAll => 'все';

  @override
  String get rarityCommon => 'обычная';

  @override
  String get rarityUncommon => 'необычная';

  @override
  String get rarityRare => 'редкая';

  @override
  String get rarityEpic => 'эпическая';

  @override
  String collectionDetailSolutions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count решений',
      one: '1 решение',
    );
    return '$_temp0';
  }

  @override
  String collectionDetailSolvedAt(String date) {
    return 'решено: $date';
  }

  @override
  String get collectionDetailExample => 'пример';

  @override
  String get collectionClose => 'закрыть';

  @override
  String get usernameTitle => 'выбери имя';

  @override
  String get usernameHint => 'это имя появится в рейтинге';

  @override
  String get usernameRules => '3–16 символов, буквы/цифры/подчёркивание';

  @override
  String get usernameInvalid => 'недопустимое имя';

  @override
  String get usernameContinue => 'продолжить';

  @override
  String get usernameLabel => 'имя пользователя';

  @override
  String get usernameEdit => 'изменить';

  @override
  String settingsAccountSignedInAs(String provider) {
    return 'вход через $provider';
  }

  @override
  String get settingsAccountSignOut => 'выйти';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError => 'не удалось войти. попробуйте позже.';

  @override
  String get signInConflictTitle => 'сменить аккаунт?';

  @override
  String signInConflictBody(String provider) {
    return 'этот аккаунт $provider уже привязан к другому прогрессу. если продолжишь, ТЕКУЩИЙ прогресс на этом устройстве (очки, серия, коллекция) будет потерян.';
  }

  @override
  String get signInConflictKeep => 'остаться';

  @override
  String get signInConflictReplace => 'сменить и потерять';

  @override
  String get leaderboardLinkBannerTitle => 'сохрани прогресс';

  @override
  String get leaderboardLinkBannerBody =>
      'твой счёт только на этом устройстве. привяжи Google или Apple, чтобы не потерять.';

  @override
  String get leaderboardLinkBannerCta => 'привязать';

  @override
  String get leaderboardLinkBannerDismiss => 'позже';

  @override
  String get highScoreLinkPromptTitle => 'класс — новый рекорд!';

  @override
  String get highScoreLinkPromptBody =>
      'твой счёт в таблице лидеров. привяжи аккаунт, чтобы он остался при смене телефона.';

  @override
  String get highScoreLinkPromptCta => 'привязать аккаунт';

  @override
  String get highScoreLinkPromptDismiss => 'не сейчас';

  @override
  String get deleteAccountLabel => 'удалить аккаунт';

  @override
  String get deleteAccountConfirmTitle => 'удалить аккаунт?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'счёт, серия, коллекция и имя на этом устройстве будут удалены навсегда. отменить нельзя.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return 'твой аккаунт $provider, все счёты, серии, коллекция и имя будут удалены навсегда с устройства и из таблицы. отменить нельзя.';
  }

  @override
  String get deleteAccountConfirmCancel => 'оставить';

  @override
  String get deleteAccountConfirmDelete => 'удалить навсегда';

  @override
  String get deleteAccountReauthTitle => 'подтверди личность';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'для безопасности войди ещё раз через $provider перед удалением.';
  }

  @override
  String get deleteAccountReauthContinue => 'продолжить';

  @override
  String get deleteAccountError =>
      'не удалось удалить. проверь соединение и попробуй ещё раз.';

  @override
  String get deleteAccountSuccess => 'твой аккаунт удалён.';

  @override
  String get cloudRestoredSnack =>
      'предыдущий прогресс восстановлен из облака.';

  @override
  String signInSuccessSnack(String provider) {
    return 'вошёл через $provider.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return 'вошёл через $provider — прогресс восстановлен.';
  }

  @override
  String get connectingLoader => 'подключаюсь';

  @override
  String get usernameChangeUsedHint => 'ты уже менял имя один раз.';

  @override
  String get premiumPurchasingLoader => 'обработка платежа';

  @override
  String get premiumRestoringLoader => 'восстановление покупок';

  @override
  String get premiumPendingSnack =>
      'твоя покупка ожидает одобрения. мы сообщим, когда будет готова.';

  @override
  String get premiumErrNetwork =>
      'нет соединения. проверь интернет и попробуй ещё раз.';

  @override
  String get premiumErrPayment =>
      'не удалось завершить платёж. проверь карту или биллинг.';

  @override
  String get premiumErrProductNotFound =>
      'эта покупка временно недоступна. попробуй позже.';

  @override
  String get premiumErrNotAllowed =>
      'встроенные покупки отключены для этого аккаунта.';

  @override
  String get premiumErrUnknown => 'что-то пошло не так. попробуй позже.';

  @override
  String get flashTitle => 'флеш-математика';

  @override
  String get flashShortHint => 'быстрая игра';

  @override
  String get flashHintChipLabel => 'подсказка';

  @override
  String get flashHintAdChipLabel => 'смотреть рекламу';

  @override
  String flashStageLabel(int stage) {
    return 'этап $stage';
  }

  @override
  String get flashStageBannerHint => 'новая сложность!';

  @override
  String get leaderboardModeClassic => 'классика';

  @override
  String get leaderboardModeFlash => 'флеш';

  @override
  String get menuRecordClassicLabel => 'классика';

  @override
  String get menuRecordFlashLabel => 'флеш';

  @override
  String flashComboLabel(int count) {
    return '$count× КОМБО!';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points быстро!';
  }

  @override
  String get flashGetReady => 'приготовься';

  @override
  String flashRoundLabel(int round) {
    return 'раунд $round';
  }

  @override
  String get flashScoreLabel => 'очки';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'игра окончена';

  @override
  String get flashYourScore => 'твой счёт';

  @override
  String get flashBestScore => 'лучший';

  @override
  String get flashPlayAgain => 'ещё раз';

  @override
  String get flashBackToMenu => 'меню';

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
  String get leaderboardEmptyTitle => 'пока нет очков';

  @override
  String get leaderboardEmptyHint => 'стань первым!';

  @override
  String unlockAtScore(int score) {
    return 'откроется при $score ★';
  }

  @override
  String get sectionDifficulty => 'сложность';

  @override
  String get difficultyEasy => 'лёгкая';

  @override
  String get difficultyMedium => 'средняя';

  @override
  String get difficultyHard => 'сложная';

  @override
  String get difficultyMaster => 'мастер';

  @override
  String get pressBackAgainToExit => 'нажмите назад ещё раз для выхода';

  @override
  String get resultWonTitle => 'молодец!';

  @override
  String get resultLostTitle => 'конец раунда';

  @override
  String get correctLabel => 'верно';

  @override
  String get wrongLabel => 'неверно';

  @override
  String get bestStreakLabel => 'самая длинная серия';

  @override
  String get youSuffix => '  (ты)';

  @override
  String get comingSoon => '— скоро —';

  @override
  String get settingsTitle => 'настройки';

  @override
  String get sectionLanguage => 'язык';

  @override
  String get sectionAppearance => 'внешний вид';

  @override
  String get sectionSoundHaptic => 'звук и вибрация';

  @override
  String get sectionAccount => 'аккаунт';

  @override
  String get sectionPremium => 'премиум';

  @override
  String get sectionAbout => 'о приложении';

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
  String get darkModeLabel => 'тёмная тема';

  @override
  String get soundLabel => 'звук';

  @override
  String get hapticLabel => 'вибрация';

  @override
  String get onLabel => 'вкл';

  @override
  String get offLabel => 'выкл';

  @override
  String get signInWithGoogle => 'войти через Google';

  @override
  String get signInWithApple => 'войти через Apple';

  @override
  String get accountDescription =>
      'войди, чтобы синхронизировать очки и открыть облачные функции';

  @override
  String get comingSoonBadge => 'скоро';

  @override
  String get premiumRemoveAds => 'убрать рекламу';

  @override
  String get premiumDescription => 'поддержи разработку и убери всю рекламу';

  @override
  String get buyButton => 'купить';

  @override
  String get restorePurchasesButton => 'восстановить покупки';

  @override
  String get privacyPolicyLabel => 'политика конфиденциальности';

  @override
  String get termsOfServiceLabel => 'условия использования';

  @override
  String get rateUsLabel => 'оцените нас';

  @override
  String versionLabel(String version) {
    return 'версия $version';
  }

  @override
  String get aboutLabel => 'о приложении';

  @override
  String get backLabel => 'назад';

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
