// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'FindMath';

  @override
  String get appTagline => 'kafadan hesap oyunu';

  @override
  String get navMenu => 'menü';

  @override
  String get navCollection => 'koleksiyon';

  @override
  String get navLeaderboard => 'sıralama';

  @override
  String get navSettings => 'ayarlar';

  @override
  String get playButton => 'oyna';

  @override
  String get playAgainButton => 'tekrar oyna';

  @override
  String get menuButton => 'menü';

  @override
  String get splashLoading => 'kalem keskileniyor...';

  @override
  String get lastGameLabel => 'son oyunun';

  @override
  String bestScoreLabel(String score) {
    return 'en yüksek: $score ★';
  }

  @override
  String get scoreLabel => 'skor';

  @override
  String get streakLabel => 'seri';

  @override
  String get answerPlaceholder => 'cevap';

  @override
  String get gameTargetLabel => 'hedef';

  @override
  String get gameExpressionPlaceholder => 'ifadeni kur';

  @override
  String get gameSubmitButton => 'tamam';

  @override
  String get gameHintLabel => 'ipucu';

  @override
  String get gameSkipLabel => 'atla';

  @override
  String get gameUseAllFour => 'dört sayının hepsini kullan';

  @override
  String gameHintReveal(String fragment) {
    return 'ipucu: $fragment...';
  }

  @override
  String gameLivePreview(String value) {
    return '= $value';
  }

  @override
  String get exitGameTitle => 'oyundan çık?';

  @override
  String get exitGameMessage =>
      'şu anki oyunun bitecek ve skorun kaydedilecek.';

  @override
  String get exitGameConfirm => 'çık';

  @override
  String get exitGameCancel => 'devam et';

  @override
  String get gameTimeUpDrain => 'süre bitti! can düşüyor...';

  @override
  String gameLiveResultLabel(String value) {
    return '= $value';
  }

  @override
  String get reviewModeTitle => 'tekrar dene';

  @override
  String get reviewModeHint => 'süre yok · can düşmez';

  @override
  String get reviewModeSolved => 'çözdün!';

  @override
  String get reviewModeSolvedHint => 'tebrikler, doğru cevabı buldun.';

  @override
  String get reviewModeBackToMenu => 'menüye dön';

  @override
  String get resultSolveThisPuzzle => 'son kaldığın soruyu çöz';

  @override
  String get musicVolumeLabel => 'menü müziği';

  @override
  String get menuWelcomeGreeting => 'merhaba, hoş geldin';

  @override
  String get menuWonBadge => 'kazandın';

  @override
  String get menuRecordLabel => 'rekorun';

  @override
  String get menuNoRecordYet => 'henüz yok';

  @override
  String get premiumActiveLabel => 'premium aktif';

  @override
  String get premiumActiveHint => 'tüm reklamlar kaldırıldı, teşekkürler!';

  @override
  String premiumBuyButton(String price) {
    return 'reklamları kaldır $price';
  }

  @override
  String get premiumBuyButtonNoPrice => 'reklamları kaldır';

  @override
  String get premiumPurchaseSuccess => 'reklamlar kaldırıldı — teşekkürler!';

  @override
  String premiumPurchaseError(String message) {
    return 'satın alma başarısız: $message';
  }

  @override
  String get premiumRestoreEmpty => 'geri yüklenecek satın alma yok.';

  @override
  String get premiumStoreUnavailable => 'mağaza şu an erişilemiyor.';

  @override
  String get notifFallbackName => 'dostum';

  @override
  String get notifPromptTitle => 'bildirim açalım mı?';

  @override
  String get notifPromptBody =>
      'her gün belirlediğin saatte motive edici küçük bir hatırlatma. ayarlar\'dan her zaman değiştirebilirsin.';

  @override
  String get notifPromptYes => 'açalım';

  @override
  String get notifPromptNo => 'şimdi değil';

  @override
  String get notifAppTitle => 'find math';

  @override
  String notifDaily0(String name) {
    return '$name, kafan yorulsun — 1 puzzle bekliyor';
  }

  @override
  String notifDaily1(String name) {
    return 'merhaba $name, beynin için 5 dakika';
  }

  @override
  String notifDaily2(String name) {
    return '$name, rekorun seni özledi';
  }

  @override
  String notifDaily3(String name) {
    return 'bir kahve, bir puzzle — $name';
  }

  @override
  String notifDaily4(String name) {
    return '$name, sayılar konuşmak istiyor';
  }

  @override
  String notifDaily5(String name) {
    return 'kareli kağıt seni bekliyor $name';
  }

  @override
  String notifDaily6(String name) {
    return '$name, beynin sıcakken bir el';
  }

  @override
  String notifDaily7(String name) {
    return '$name, günün soru zamanı';
  }

  @override
  String notifStreak0(String name) {
    return '$name, sayılar seni özledi — 3 gün oldu';
  }

  @override
  String notifStreak1(String name) {
    return '$name, rekorun toz tutmasın';
  }

  @override
  String notifStreak2(String name) {
    return '$name, hadi geri dön — biraz çözelim';
  }

  @override
  String notifStreak3(String name) {
    return '$name, beynin paslanmasın gel';
  }

  @override
  String get settingsNotificationsLabel => 'bildirimler';

  @override
  String get settingsNotificationsTime => 'saat';

  @override
  String get commonDone => 'tamam';

  @override
  String get leaderboardOfflineTitle => 'çevrimdışısın';

  @override
  String get leaderboardOfflineHint =>
      'sıralamayı görmek için internete bağlan. yine de oynamaya devam edebilirsin.';

  @override
  String get tutorialIntroTitle => 'hoş geldin!';

  @override
  String get tutorialIntroBody =>
      'find math\'e hoş geldin. burada 4 sayıyı kullanarak hedef sayıya ulaşmaya çalışırsın. hadi birlikte bir tane çözelim ve sistemi öğrenelim.';

  @override
  String get tutorialIntroStart => 'başlayalım';

  @override
  String tutorialStepTap(String token) {
    return 'şimdi $token tuşuna dokun';
  }

  @override
  String tutorialStepWrong(String token) {
    return 'şimdi $token tuşuna dokunman gerek';
  }

  @override
  String get tutorialSuccessTitle => 'harika, başardın!';

  @override
  String get tutorialSuccessBody =>
      '(1×2) + (4×3) = 14. çarpma toplamadan önce yapılır, parantez gruplama için. artık hazırsın!';

  @override
  String get tutorialSuccessGo => 'menüye git';

  @override
  String get comboRunTitle => 'zincir modu';

  @override
  String get comboRunHint => '1 yanlış = oyun biter';

  @override
  String get practiceTitle => 'egzersiz';

  @override
  String get practiceHint => 'stressiz antrenman';

  @override
  String get gameMilestone3 => 'iyi gidiyorsun!';

  @override
  String get gameMilestone5 => 'harika!';

  @override
  String get gameMilestone10 => 'müthiş!';

  @override
  String get gameMilestone15 => 'efsane!';

  @override
  String get gameMilestone20 => 'usta!';

  @override
  String get gameHintDialogWatchAd => 'reklam izle';

  @override
  String get gameHintDialogSpendPoints => '−50 puan ile aç';

  @override
  String resultNearMiss(String points) {
    return 'rekoruna $points puan kala bitti — bir el daha?';
  }

  @override
  String menuWelcomeGreetingNamed(String name) {
    return 'merhaba, $name';
  }

  @override
  String get dailyChallengeTitle => 'günün sorusu';

  @override
  String get dailyChallengeAlreadyDone => 'bugünkü çözüldü!';

  @override
  String dailyChallengeNextIn(String time) {
    return '$time sonra';
  }

  @override
  String highScoreLabel(String score) {
    return 'en yüksek: $score ★';
  }

  @override
  String get noScoreYet => 'henüz oyun yok';

  @override
  String get tutorialTitle => 'nasıl oynanır';

  @override
  String get tutorialStep1 => 'Hedef sayıya ulaşmaya çalış.';

  @override
  String get tutorialStep2 =>
      'Verilen 4 sayıyı +, −, ×, ÷ ve parantezlerle birleştir.';

  @override
  String get tutorialStep3 =>
      'Her sayı bir kez kullanılır — dört sayının HEPSİ kullanılmalı.';

  @override
  String get tutorialStep4 =>
      'Doğru → +puan, +süre, sonraki soru. Yanlış → −1 can.';

  @override
  String get tutorialStep5 =>
      'İpucu butonu çözümün bir kısmını açar (−50 puan).';

  @override
  String get tutorialGotIt => 'anladım';

  @override
  String get collectionEmptyTitle => 'koleksiyonun boş';

  @override
  String get collectionEmptyHint =>
      'ilk puzzle\'ını çöz, koleksiyonun başlasın!';

  @override
  String collectionTotalSolved(int count) {
    return '$count çözüldü';
  }

  @override
  String get collectionFilterAll => 'tümü';

  @override
  String get rarityCommon => 'sıradan';

  @override
  String get rarityUncommon => 'az bulunur';

  @override
  String get rarityRare => 'nadir';

  @override
  String get rarityEpic => 'efsane';

  @override
  String collectionDetailSolutions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çözüm yolu',
      one: '1 çözüm yolu',
    );
    return '$_temp0';
  }

  @override
  String collectionDetailSolvedAt(String date) {
    return 'çözüldü: $date';
  }

  @override
  String get collectionDetailExample => 'örnek çözüm';

  @override
  String get collectionClose => 'kapat';

  @override
  String get usernameTitle => 'kullanıcı adını seç';

  @override
  String get usernameHint => 'bu isim sıralamada görünecek';

  @override
  String get usernameRules => '3–16 karakter, harf/rakam/alt çizgi';

  @override
  String get usernameInvalid => 'geçersiz kullanıcı adı';

  @override
  String get usernameContinue => 'devam';

  @override
  String get usernameLabel => 'kullanıcı adı';

  @override
  String get usernameEdit => 'düzenle';

  @override
  String settingsAccountSignedInAs(String provider) {
    return '$provider ile bağlı';
  }

  @override
  String get settingsAccountSignOut => 'çıkış yap';

  @override
  String get providerGoogle => 'Google';

  @override
  String get providerApple => 'Apple';

  @override
  String get signInError => 'giriş yapılamadı. sonra tekrar deneyin.';

  @override
  String get signInConflictTitle => 'hesap değiştirelim mi?';

  @override
  String signInConflictBody(String provider) {
    return 'bu $provider hesabı başka bir ilerlemeye bağlı. devam edersen bu cihazdaki ŞU ANKİ ilerlemen (skor, seri, koleksiyon) kaybolur ve diğer hesaba geçersin.';
  }

  @override
  String get signInConflictKeep => 'burada kal';

  @override
  String get signInConflictReplace => 'geç ve ilerlememi kaybet';

  @override
  String get leaderboardLinkBannerTitle => 'ilerlemeni güvenceye al';

  @override
  String get leaderboardLinkBannerBody =>
      'skorun sadece bu cihazda. Google veya Apple ile bağla, kaybetme.';

  @override
  String get leaderboardLinkBannerCta => 'bağla';

  @override
  String get leaderboardLinkBannerDismiss => 'sonra';

  @override
  String get highScoreLinkPromptTitle => 'harika — yeni rekor!';

  @override
  String get highScoreLinkPromptBody =>
      'skorun artık sıralamada. hesabını bağlarsan telefonunu değiştirsen bile kaybolmaz.';

  @override
  String get highScoreLinkPromptCta => 'hesabımı bağla';

  @override
  String get highScoreLinkPromptDismiss => 'şimdi değil';

  @override
  String get deleteAccountLabel => 'hesabımı sil';

  @override
  String get deleteAccountConfirmTitle =>
      'hesabını silmek istediğine emin misin?';

  @override
  String get deleteAccountConfirmBodyAnon =>
      'bu cihazdaki skor, seri, koleksiyon ve kullanıcı adın kalıcı olarak silinecek. bu işlem geri alınamaz.';

  @override
  String deleteAccountConfirmBodyLinked(String provider) {
    return '$provider hesabın, tüm skorların, serin, koleksiyonun ve kullanıcı adın bu cihazdan ve sıralamadan kalıcı olarak silinecek. bu işlem geri alınamaz.';
  }

  @override
  String get deleteAccountConfirmCancel => 'vazgeç';

  @override
  String get deleteAccountConfirmDelete => 'kalıcı sil';

  @override
  String get deleteAccountReauthTitle => 'kimliğini doğrula';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'güvenlik için silmeden önce $provider ile bir kez daha giriş yap.';
  }

  @override
  String get deleteAccountReauthContinue => 'devam et';

  @override
  String get deleteAccountError =>
      'silinemedi. bağlantını kontrol edip tekrar dene.';

  @override
  String get deleteAccountSuccess => 'hesabın silindi.';

  @override
  String get cloudRestoredSnack =>
      'önceki ilerlemen bulutta bulunup geri yüklendi.';

  @override
  String signInSuccessSnack(String provider) {
    return '$provider ile bağlandın.';
  }

  @override
  String signInSuccessWithRestoreSnack(String provider) {
    return '$provider ile bağlandın — önceki ilerlemen geri yüklendi.';
  }

  @override
  String get connectingLoader => 'bağlanıyor';

  @override
  String get usernameChangeUsedHint =>
      'kullanıcı adını bir kez zaten değiştirdin.';

  @override
  String get premiumPurchasingLoader => 'ödeme işleniyor';

  @override
  String get premiumRestoringLoader => 'satın alımlar geri yükleniyor';

  @override
  String get premiumPendingSnack =>
      'ödemen onay bekliyor. hazır olunca sana bildirilecek.';

  @override
  String get premiumErrNetwork =>
      'bağlantı yok. internetini kontrol edip tekrar dene.';

  @override
  String get premiumErrPayment =>
      'ödeme tamamlanamadı. kart veya fatura bilgilerini kontrol et.';

  @override
  String get premiumErrProductNotFound =>
      'bu satın alım şu an geçici olarak kullanılamıyor. lütfen sonra tekrar dene.';

  @override
  String get premiumErrNotAllowed =>
      'bu hesap için uygulama içi satın alım kapalı.';

  @override
  String get premiumErrUnknown => 'bir sorun oluştu. lütfen sonra tekrar dene.';

  @override
  String get flashTitle => 'şimşek matematik';

  @override
  String get flashShortHint => 'hız oyunu';

  @override
  String get flashHintChipLabel => 'ipucu';

  @override
  String get flashHintAdChipLabel => 'reklam izle';

  @override
  String flashStageLabel(int stage) {
    return 'aşama $stage';
  }

  @override
  String get flashStageBannerHint => 'yeni zorluk!';

  @override
  String get leaderboardModeClassic => 'klasik';

  @override
  String get leaderboardModeFlash => 'şimşek';

  @override
  String get menuRecordClassicLabel => 'klasik';

  @override
  String get menuRecordFlashLabel => 'şimşek';

  @override
  String flashComboLabel(int count) {
    return '$count× COMBO!';
  }

  @override
  String flashSpeedBonusLabel(int points) {
    return '+$points hızlı!';
  }

  @override
  String get flashGetReady => 'hazır ol';

  @override
  String flashRoundLabel(int round) {
    return 'tur $round';
  }

  @override
  String get flashScoreLabel => 'skor';

  @override
  String get flashEqualsPrompt => '= ?';

  @override
  String get flashGameOver => 'oyun bitti';

  @override
  String get flashYourScore => 'skorun';

  @override
  String get flashBestScore => 'en iyi';

  @override
  String get flashPlayAgain => 'yine oyna';

  @override
  String get flashBackToMenu => 'menü';

  @override
  String get flashNewBestBanner => 'yeni rekor!';

  @override
  String get flashStatStage => 'aşama';

  @override
  String get flashStatRound => 'tur';

  @override
  String get flashStatStreak => 'en uzun seri';

  @override
  String get flashStatCorrect => 'doğru';

  @override
  String get flashStatWrong => 'yanlış';

  @override
  String get leaderboardEmptyTitle => 'henüz skor yok';

  @override
  String get leaderboardEmptyHint => 'ilk skoru sen yaz!';

  @override
  String unlockAtScore(int score) {
    return '$score ★ ile açılır';
  }

  @override
  String get sectionDifficulty => 'zorluk';

  @override
  String get difficultyEasy => 'kolay';

  @override
  String get difficultyMedium => 'orta';

  @override
  String get difficultyHard => 'zor';

  @override
  String get difficultyMaster => 'usta';

  @override
  String get pressBackAgainToExit => 'çıkmak için tekrar geri tuşuna basın';

  @override
  String get resultWonTitle => 'aferin sana!';

  @override
  String get resultLostTitle => 'oyun sonu';

  @override
  String get correctLabel => 'doğru';

  @override
  String get wrongLabel => 'yanlış';

  @override
  String get bestStreakLabel => 'en uzun seri';

  @override
  String get youSuffix => '  (sen)';

  @override
  String get comingSoon => '— yakında —';

  @override
  String get settingsTitle => 'ayarlar';

  @override
  String get sectionLanguage => 'dil';

  @override
  String get sectionAppearance => 'görünüm';

  @override
  String get sectionSoundHaptic => 'ses ve titreşim';

  @override
  String get sectionAccount => 'hesap';

  @override
  String get sectionPremium => 'premium';

  @override
  String get sectionAbout => 'hakkında';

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
  String get darkModeLabel => 'koyu tema';

  @override
  String get soundLabel => 'ses';

  @override
  String get hapticLabel => 'titreşim';

  @override
  String get onLabel => 'açık';

  @override
  String get offLabel => 'kapalı';

  @override
  String get signInWithGoogle => 'Google ile giriş';

  @override
  String get signInWithApple => 'Apple ile giriş';

  @override
  String get accountDescription =>
      'skorlarını senkronla, bulut özelliklerini aç';

  @override
  String get comingSoonBadge => 'yakında';

  @override
  String get premiumRemoveAds => 'reklamları kaldır';

  @override
  String get premiumDescription => 'geliştirmeyi destekle, reklamları kaldır';

  @override
  String get buyButton => 'satın al';

  @override
  String get restorePurchasesButton => 'satın alımları geri yükle';

  @override
  String get privacyPolicyLabel => 'gizlilik politikası';

  @override
  String get termsOfServiceLabel => 'kullanım koşulları';

  @override
  String get rateUsLabel => 'bizi değerlendir';

  @override
  String versionLabel(String version) {
    return 'sürüm $version';
  }

  @override
  String get aboutLabel => 'hakkında';

  @override
  String get backLabel => 'geri';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get termsOfServiceTitle => 'Kullanım Koşulları';

  @override
  String get aboutTitle => 'Hakkında';

  @override
  String get aboutContent =>
      'FindMath; karakalem ve kareli kağıt estetiğiyle tasarlanmış kafadan hesap oyunudur.\n\nÇocukların aritmetik pratiği yapmasından yetişkinlerin zihin matematiğini bilemesine kadar her yaşa hitap edecek şekilde eğlenceli, hızlı ve sade bir oyun olması hedeflenmiştir.\n\nÖzenle geliştirildi. Oynadığınız için teşekkürler.';
}
