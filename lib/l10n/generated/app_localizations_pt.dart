// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'jogo de cálculo mental';

  @override
  String get navMenu => 'menu';

  @override
  String get navCollection => 'coleção';

  @override
  String get navLeaderboard => 'ranking';

  @override
  String get navSettings => 'ajustes';

  @override
  String get playButton => 'jogar';

  @override
  String get playAgainButton => 'jogar de novo';

  @override
  String get menuButton => 'menu';

  @override
  String get splashLoading => 'afiando o lápis...';

  @override
  String get lastGameLabel => 'seu último jogo';

  @override
  String bestScoreLabel(String score) {
    return 'melhor: $score ★';
  }

  @override
  String get scoreLabel => 'pontos';

  @override
  String get streakLabel => 'sequência';

  @override
  String get answerPlaceholder => 'resposta';

  @override
  String get gameTargetLabel => 'alvo';

  @override
  String get gameExpressionPlaceholder => 'monte sua expressão';

  @override
  String get gameSubmitButton => 'ok';

  @override
  String get gameHintLabel => 'dica';

  @override
  String get gameSkipLabel => 'pular';

  @override
  String get gameUseAllFour => 'use os quatro números';

  @override
  String gameHintReveal(String fragment) {
    return 'dica: $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => 'sair do jogo?';

  @override
  String get exitGameMessage =>
      'sua partida atual terminará e seu placar será salvo.';

  @override
  String get exitGameConfirm => 'sair';

  @override
  String get exitGameCancel => 'continuar';

  @override
  String get gameTimeUpDrain => 'tempo esgotado! perdendo vidas...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'tentar de novo';

  @override
  String get reviewModeHint => 'sem tempo · sem perda de vidas';

  @override
  String get reviewModeSolved => 'resolveu!';

  @override
  String get reviewModeSolvedHint => 'muito bem, conseguiu.';

  @override
  String get reviewModeBackToMenu => 'voltar ao menu';

  @override
  String get resultSolveThisPuzzle => 'resolver o último puzzle';

  @override
  String get musicVolumeLabel => 'música do menu';

  @override
  String get menuWelcomeGreeting => 'olá, bem-vindo';

  @override
  String get menuWonBadge => 'venceu';

  @override
  String get menuRecordLabel => 'seu recorde';

  @override
  String get menuNoRecordYet => 'ainda sem recorde';

  @override
  String get premiumActiveLabel => 'premium ativo';

  @override
  String get premiumActiveHint => 'anúncios removidos, obrigado!';

  @override
  String premiumBuyButton(String price) {
    return 'remover anúncios $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'remover anúncios';

  @override
  String get premiumPurchaseSuccess => 'publicidade removida — obrigado!';

  @override
  String premiumPurchaseError(String message) {
    return 'compra falhou: $message';
  }

  @override
  String get premiumRestoreEmpty => 'nenhuma compra para restaurar.';

  @override
  String get premiumStoreUnavailable => 'loja indisponível.';

  @override
  String get notifFallbackName => 'amigo';

  @override
  String get notifPromptTitle => 'ativar notificações?';

  @override
  String get notifPromptBody =>
      'um pequeno lembrete diário no horário que você escolher. pode mudar nas configurações a qualquer momento.';

  @override
  String get notifPromptYes => 'ativar';

  @override
  String get notifPromptNo => 'agora não';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, exercite o cérebro — 1 puzzle esperando';
  }

  @override
  String notifDaily1(String name) {
    return 'olá $name, 5 minutos para seu cérebro';
  }

  @override
  String notifDaily2(String name) {
    return '$name, seu recorde sente sua falta';
  }

  @override
  String notifDaily3(String name) {
    return 'um café e um puzzle — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, os números querem conversar';
  }

  @override
  String notifDaily5(String name) {
    return 'o papel quadriculado espera, $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, mente afiada, puzzles afiados';
  }

  @override
  String notifDaily7(String name) {
    return '$name, o desafio de hoje está pronto';
  }

  @override
  String notifStreak0(String name) {
    return '$name, os números sentem sua falta — já são 3 dias';
  }

  @override
  String notifStreak1(String name) {
    return '$name, não deixe seu recorde acumular poeira';
  }

  @override
  String notifStreak2(String name) {
    return '$name, volte — vamos resolver alguns';
  }

  @override
  String notifStreak3(String name) {
    return '$name, mantenha a mente afiada';
  }

  @override
  String get settingsNotificationsLabel => 'notificações';

  @override
  String get settingsNotificationsTime => 'hora';

  @override
  String get commonDone => 'pronto';

  @override
  String get leaderboardOfflineTitle => 'você está offline';

  @override
  String get leaderboardOfflineHint =>
      'conecte-se à internet para ver a classificação. pode continuar jogando.';

  @override
  String get tutorialIntroTitle => 'bem-vindo!';

  @override
  String get tutorialIntroBody =>
      'bem-vindo ao find math. você vai usar 4 números para chegar ao alvo. vamos resolver um juntos e aprender o sistema.';

  @override
  String get tutorialIntroStart => 'vamos começar';

  @override
  String tutorialStepTap(String token) {
    return 'agora toque em $token';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'você precisa tocar em $token';
  }

  @override
  String get tutorialSuccessTitle => 'muito bem!';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. multiplicação antes da soma, parênteses agrupam. você está pronto!';

  @override
  String get tutorialSuccessGo => 'ir ao menu';

  @override
  String get comboRunTitle => 'modo cadeia';

  @override
  String get comboRunHint => '1 erro = fim do jogo';

  @override
  String get practiceTitle => 'treino';

  @override
  String get practiceHint => 'sem pressão';

  @override
  String get gameMilestone3 => 'boa!';

  @override
  String get gameMilestone5 => 'ótimo!';

  @override
  String get gameMilestone10 => 'incrível!';

  @override
  String get gameMilestone15 => 'lendário!';

  @override
  String get gameMilestone20 => 'mestre!';

  @override
  String get gameHintDialogWatchAd => 'ver anúncio';

  @override
  String get gameHintDialogSpendPoints => 'gastar 50 pontos';

  @override
  String resultNearMiss(String points) {
    return 'faltaram $points pontos para o recorde — mais uma?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'olá, $name';
  }

  @override
  String get dailyChallengeTitle => 'desafio de hoje';

  @override
  String get dailyChallengeAlreadyDone => 'já resolvido hoje!';

  @override
  String dailyChallengeNextIn(String time) {
    return 'em $time';
  }

  @override
  String highScoreLabel(String score) {
    return 'melhor: $score ★';
  }

  @override
  String get noScoreYet => 'ainda sem jogo';

  @override
  String get tutorialTitle => 'como jogar';

  @override
  String get tutorialStep1 => 'Alcance o número alvo.';

  @override
  String get tutorialStep2 =>
      'Combine os 4 números com +, −, ×, ÷ e parênteses.';

  @override
  String get tutorialStep3 =>
      'Cada número é usado uma vez — todos os quatro devem ser usados.';

  @override
  String get tutorialStep4 =>
      'Certo → +pontos, +tempo, próximo. Errado → −1 vida.';

  @override
  String get tutorialStep5 =>
      'O botão de dica revela parte da solução (−50 pontos).';

  @override
  String get tutorialGotIt => 'entendi';

  @override
  String get collectionEmptyTitle => 'sua coleção está vazia';

  @override
  String get collectionEmptyHint =>
      'resolva seu primeiro puzzle e comece sua coleção!';

  @override
  String collectionTotalSolved(int count) {
    return '$count resolvidos';
  }

  @override
  String get collectionFilterAll => 'todos';

  @override
  String get rarityCommon => 'comum';

  @override
  String get rarityUncommon => 'incomum';

  @override
  String get rarityRare => 'raro';

  @override
  String get rarityEpic => 'épico';

  @override
  String collectionDetailSolutions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soluções',
      one: '1 solução',
    );
    return '$_temp0';
  }

  @override
  String collectionDetailSolvedAt(String date) {
    return 'resolvido em $date';
  }

  @override
  String get collectionDetailExample => 'exemplo';

  @override
  String get collectionClose => 'fechar';

  @override
  String get usernameTitle => 'escolha seu nome';

  @override
  String get usernameHint => 'este nome aparecerá no ranking';

  @override
  String get usernameRules => '3–16 caracteres, letras/números/sublinhado';

  @override
  String get usernameInvalid => 'nome inválido';

  @override
  String get usernameContinue => 'continuar';

  @override
  String get usernameLabel => 'nome de usuário';

  @override
  String get usernameEdit => 'editar';

  @override
  String settingsAccountSignedInAs(String provider) {
    return 'conectado com $provider';
  }

  @override
  String get settingsAccountSignOut => 'sair';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError => 'não foi possível entrar. tente novamente.';

  @override
  String get signInConflictTitle => 'trocar de conta?';

  @override
  String signInConflictBody(String provider) {
    return 'esta conta $provider já está ligada a outro progresso. se continuares, perdes o progresso ATUAL deste aparelho (pontos, sequência, coleção).';
  }

  @override
  String get signInConflictKeep => 'ficar aqui';

  @override
  String get signInConflictReplace => 'trocar e perder';

  @override
  String get leaderboardLinkBannerTitle => 'salva o teu progresso';

  @override
  String get leaderboardLinkBannerBody =>
      'a tua pontuação só existe neste aparelho. liga Google ou Apple para não perderes.';

  @override
  String get leaderboardLinkBannerCta => 'ligar';

  @override
  String get leaderboardLinkBannerDismiss => 'depois';

  @override
  String get highScoreLinkPromptTitle => 'boa — novo recorde!';

  @override
  String get highScoreLinkPromptBody =>
      'a tua pontuação está no ranking. liga a tua conta para não perderes ao mudar de telemóvel.';

  @override
  String get highScoreLinkPromptCta => 'ligar conta';

  @override
  String get highScoreLinkPromptDismiss => 'agora não';

  @override
  String get deleteAccountLabel => 'apagar conta';

  @override
  String get deleteAccountConfirmTitle => 'apagar a tua conta?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'a pontuação, sequência, coleção e nome deste aparelho serão apagados permanentemente. não é possível desfazer.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return 'a tua conta $provider, todas as pontuações, sequência, coleção e nome serão apagados permanentemente deste aparelho e do ranking. não é possível desfazer.';
  }

  @override
  String get deleteAccountConfirmCancel => 'manter';

  @override
  String get deleteAccountConfirmDelete => 'apagar para sempre';

  @override
  String get deleteAccountReauthTitle => 'confirma que és tu';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'por segurança, entra novamente com $provider antes de apagar.';
  }

  @override
  String get deleteAccountReauthContinue => 'continuar';

  @override
  String get deleteAccountError =>
      'não foi possível apagar. verifica a ligação e tenta de novo.';

  @override
  String get deleteAccountSuccess => 'a tua conta foi apagada.';

  @override
  String get cloudRestoredSnack => 'progresso anterior restaurado da cloud.';

  @override
  String signInSuccessSnack(String provider) {
    return 'ligado com $provider.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return 'ligado com $provider — progresso restaurado.';
  }

  @override
  String get connectingLoader => 'a ligar';

  @override
  String get usernameChangeUsedHint =>
      'já mudaste o teu nome de utilizador uma vez.';

  @override
  String get premiumPurchasingLoader => 'a processar pagamento';

  @override
  String get premiumRestoringLoader => 'a restaurar compras';

  @override
  String get premiumPendingSnack =>
      'a tua compra está em aprovação. serás avisado quando estiver pronta.';

  @override
  String get premiumErrNetwork =>
      'sem ligação. verifica a internet e tenta novamente.';

  @override
  String get premiumErrPayment =>
      'o pagamento não pôde ser concluído. verifica o cartão ou a faturação.';

  @override
  String get premiumErrProductNotFound =>
      'esta compra está temporariamente indisponível. tenta mais tarde.';

  @override
  String get premiumErrNotAllowed =>
      'as compras dentro da app estão desativadas para esta conta.';

  @override
  String get premiumErrUnknown => 'algo correu mal. tenta mais tarde.';

  @override
  String get flashTitle => 'flash math';

  @override
  String get flashShortHint => 'jogo rápido';

  @override
  String get flashHintChipLabel => 'dica';

  @override
  String get flashHintAdChipLabel => 'ver anúncio';

  @override
  String flashStageLabel(int stage) {
    return 'fase $stage';
  }

  @override
  String get flashStageBannerHint => 'nova dificuldade!';

  @override
  String get leaderboardModeClassic => 'clássico';

  @override
  String get leaderboardModeFlash => 'flash';

  @override
  String get menuRecordClassicLabel => 'clássico';

  @override
  String get menuRecordFlashLabel => 'flash';

  @override
  String flashComboLabel(int count) {
    return '$count× COMBO!';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points rápido!';
  }

  @override
  String get flashGetReady => 'prepara-te';

  @override
  String flashRoundLabel(int round) {
    return 'ronda $round';
  }

  @override
  String get flashScoreLabel => 'pontos';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'fim de jogo';

  @override
  String get flashYourScore => 'a tua pontuação';

  @override
  String get flashBestScore => 'melhor';

  @override
  String get flashPlayAgain => 'joga de novo';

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
  String get leaderboardEmptyTitle => 'ainda sem pontuações';

  @override
  String get leaderboardEmptyHint => 'seja o primeiro!';

  @override
  String unlockAtScore(int score) {
    return 'desbloqueia com $score ★';
  }

  @override
  String get sectionDifficulty => 'dificuldade';

  @override
  String get difficultyEasy => 'fácil';

  @override
  String get difficultyMedium => 'médio';

  @override
  String get difficultyHard => 'difícil';

  @override
  String get difficultyMaster => 'mestre';

  @override
  String get pressBackAgainToExit => 'pressione voltar novamente para sair';

  @override
  String get resultWonTitle => 'muito bem!';

  @override
  String get resultLostTitle => 'fim de rodada';

  @override
  String get correctLabel => 'certo';

  @override
  String get wrongLabel => 'errado';

  @override
  String get bestStreakLabel => 'maior sequência';

  @override
  String get youSuffix => '  (você)';

  @override
  String get comingSoon => '— em breve —';

  @override
  String get settingsTitle => 'ajustes';

  @override
  String get sectionLanguage => 'idioma';

  @override
  String get sectionAppearance => 'aparência';

  @override
  String get sectionSoundHaptic => 'som e vibração';

  @override
  String get sectionAccount => 'conta';

  @override
  String get sectionPremium => 'premium';

  @override
  String get sectionAbout => 'sobre';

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
  String get darkModeLabel => 'modo escuro';

  @override
  String get soundLabel => 'som';

  @override
  String get hapticLabel => 'vibração';

  @override
  String get onLabel => 'ligado';

  @override
  String get offLabel => 'desligado';

  @override
  String get signInWithGoogle => 'entrar com Google';

  @override
  String get signInWithApple => 'entrar com Apple';

  @override
  String get accountDescription =>
      'entre para sincronizar seus pontos e desbloquear recursos da nuvem';

  @override
  String get comingSoonBadge => 'em breve';

  @override
  String get premiumRemoveAds => 'remover anúncios';

  @override
  String get premiumDescription =>
      'apoie o desenvolvimento e remova todos os anúncios';

  @override
  String get buyButton => 'comprar';

  @override
  String get restorePurchasesButton => 'restaurar compras';

  @override
  String get privacyPolicyLabel => 'política de privacidade';

  @override
  String get termsOfServiceLabel => 'termos de uso';

  @override
  String get rateUsLabel => 'avalie-nos';

  @override
  String versionLabel(String version) {
    return 'versão $version';
  }

  @override
  String get aboutLabel => 'sobre';

  @override
  String get backLabel => 'voltar';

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
