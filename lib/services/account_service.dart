import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/daily_challenge_provider.dart';
import 'package:find_math/core/providers/flash_high_score_provider.dart';
import 'package:find_math/core/providers/has_played_provider.dart';
import 'package:find_math/core/providers/high_score_provider.dart';
import 'package:find_math/core/providers/last_game_result_provider.dart';
import 'package:find_math/core/providers/link_account_provider.dart';
import 'package:find_math/core/providers/notification_prompt_provider.dart';
import 'package:find_math/core/providers/notification_settings_provider.dart';
import 'package:find_math/core/providers/premium_provider.dart';
import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/core/providers/social_sign_in_provider.dart';
import 'package:find_math/core/providers/tutorial_done_provider.dart';
import 'package:find_math/core/providers/tutorial_provider.dart';
import 'package:find_math/core/providers/username_change_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/features/collection/viewmodel/collection_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/services/auth_service.dart';
import 'package:find_math/services/score_service.dart';

/// Hesap silme akışında reauth gerektiğinde fırlatılır. UI yakalar, kullanıcıya
/// "Google/Apple ile tekrar giriş yap" prompt'u gösterip
/// [SocialSignInService.reauthenticateGoogle/Apple] çağırır, sonra
/// [AccountService.deleteAccount] yeniden çağrılır.
class ReauthRequiredException implements Exception {
  /// 'google.com', 'apple.com' veya null (anonim için olmaz; sadece linked
  /// user'da `requires-recent-login` çıkar).
  final String? providerId;
  ReauthRequiredException({this.providerId});
}

/// Hesap silme, lokal temizlik ve cloud restore akışlarını orchestrate eder.
/// Stateful değil — provider'lara erişim için sadece [Ref] tutar.
///
/// ### Lokal anahtar grupları
/// - **User-bound** (link / conflict-replace / silme'de temizlenir): username,
///   highScore, bestStreak, collection, daily, lastGameResult, hasPlayed,
///   tutorial flags, link prompt flags.
/// - **Device-bound** (sadece tam silmede temizlenir; sign in/out etkilemez):
///   settings (ses/titreşim/zorluk), notification ayarları, premium (IAP —
///   restore butonuyla store'dan geri gelir).
class AccountService {
  final Ref _ref;
  AccountService(this._ref);

  /// Cihaz/kullanıcı geçişlerinde ayrılan keys — link/conflict-replace/silme
  /// durumlarında bunlar temizlenir. Eski hesabın ilerlemesi yeni hesaba
  /// "miras kalmasın" diye.
  static const _userBoundKeys = <String>{
    'username_v1',
    'username_changed_once_v1',
    'high_score_classic',
    'best_streak_v1',
    'flash_high_score_v1',
    'collection_v1',
    'daily_last_solved_at_v2',
    'daily_last_attempted_date',
    'last_game_result_v1',
    'has_played',
    'tutorial_shown_v1',
    'interactive_tutorial_done_v1',
    'link_banner_dismissed_v1',
    'link_highscore_prompt_shown_v1',
    'last_played_at_v1',
  };

  /// Tam temizlik (hesap silmede) — settings ve premium dahil her şey.
  /// `notification_prompt_shown_v1` ve diğer cihaz-bağlı flag'ler de gider.
  static const _allKeys = <String>{
    ..._userBoundKeys,
    'settings_sound_v1',
    'settings_haptic_v1',
    'settings_music_volume_v1',
    'settings_base_difficulty_v1',
    'notifications_enabled_v1',
    'notification_hour_v1',
    'notification_minute_v1',
    'notification_prompt_shown_v1',
    'premium_no_ads_v1',
  };

  SharedPreferences get _prefs => _ref.read(sharedPreferencesProvider);
  AuthService get _auth => _ref.read(authServiceProvider);
  ScoreService get _scoreService => _ref.read(scoreServiceProvider);

  /// User-bound lokal datayı temizle (link / conflict-replace flow).
  /// Settings ve premium korunur — kullanıcı oyuncu olmaya devam ediyor.
  ///
  /// `prefs.remove` sonrası ilgili Riverpod **Notifier'larını invalidate** eder
  /// — aksi halde provider state'i eski değeri tutmaya devam eder, prefs ile
  /// senkron olmaz. UI bir sonraki read'de fresh build (yeni prefs'ten) alır.
  Future<void> clearUserBoundLocalData() async {
    for (final key in _userBoundKeys) {
      await _prefs.remove(key);
    }
    _invalidateUserBoundProviders();
  }

  /// Tüm lokal datayı temizle (hesap silme flow). Splash → onboarding'e
  /// geri döner gibi tertemiz başlangıç. Settings ve premium dahil her
  /// provider invalidate.
  Future<void> clearAllLocalData() async {
    for (final key in _allKeys) {
      await _prefs.remove(key);
    }
    _invalidateUserBoundProviders();
    _invalidateDeviceBoundProviders();
  }

  /// User-bound provider'lar — `_userBoundKeys` ile birebir eşleşir. Hangi
  /// provider hangi key'i okuyor: provider dosyalarındaki `_k*Key` sabitleri.
  void _invalidateUserBoundProviders() {
    _ref.invalidate(usernameProvider);
    _ref.invalidate(usernameChangedOnceProvider);
    _ref.invalidate(highScoreProvider);
    _ref.invalidate(bestStreakProvider);
    _ref.invalidate(flashHighScoreProvider);
    _ref.invalidate(collectionViewModelProvider);
    _ref.invalidate(dailyChallengeProvider);
    _ref.invalidate(lastGameResultProvider);
    _ref.invalidate(hasPlayedProvider);
    _ref.invalidate(tutorialShownProvider);
    _ref.invalidate(tutorialDoneProvider);
    _ref.invalidate(linkBannerDismissedProvider);
    _ref.invalidate(linkHighScorePromptShownProvider);
    _ref.invalidate(lastPlayedAtProvider);
  }

  /// Device-bound provider'lar — settings, notification, premium. Sadece
  /// hesap silmede invalidate edilir.
  void _invalidateDeviceBoundProviders() {
    _ref.invalidate(settingsViewModelProvider);
    _ref.invalidate(notificationsEnabledProvider);
    _ref.invalidate(notificationTimeProvider);
    _ref.invalidate(notificationPromptShownProvider);
    _ref.invalidate(premiumProvider);
  }

  /// Cross-device profil flag'ini `/users/{uid}` doc'una yaz (merge:true).
  /// Tutorial tamamlandı / game popup gösterildi / username 1 kez değiştirildi
  /// gibi durumlar bu helper ile cloud'a yansıtılır. UID yoksa sessiz no-op.
  ///
  /// Bool dışında bir tip yazmak için ayrı bir helper gerekir; bu metod
  /// `bool?` ile sınırlı (cross-device flag'lerimizin tümü bool).
  Future<void> setProfileFlag(String fieldName, bool value) async {
    final uid = _auth.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        fieldName: value,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Network/permission hatası — sessiz. Lokal hâlâ doğru, sonraki
      // online geçişinde rehearsal gerekirse manuel retry mekanizması yok
      // (bu flag'ler "best effort" sync — kullanıcı yine bir cihazda
      // markX yaparsa cloud üzerinden yayılır).
    }
  }

  /// Aktif user'ın cloud'daki özetini çek. Hem `/users/{uid}` (canonical
  /// username + cross-device flag'ler) hem `/scores/{uid}` (best score/streak)
  /// doc'larını okur ve birleşik snapshot döner.
  ///
  /// **Cross-device flag'ler** (`/users/{uid}` üzerinde):
  ///   - `tutorialDone` — interactive tutorial bir kez yapıldı
  ///   - `gameTutorialShown` — game ekranı popup'ı bir kez gösterildi
  ///   - `usernameChangedOnce` — username bir kez değiştirildi (exploit önle)
  ///
  /// Username için `/users` önceliklidir — `/scores` doc'u sadece game over
  /// sonrası yaratılıyor; oyun oynamamış kullanıcının username'i
  /// `/users`'tadır.
  ///
  /// null = hem `/users` hem `/scores` boş ve hiç flag yok (network hatası
  /// dahil).
  Future<CloudAccountSnapshot?> fetchCloudSnapshot() async {
    final uid = _auth.uid;
    if (uid == null) return null;

    String? username;
    bool? tutorialDone;
    bool? gameTutorialShown;
    bool? usernameChangedOnce;

    // 1) /users/{uid} — canonical username + cross-device flag'ler
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (userDoc.exists) {
        final data = userDoc.data();
        if (data != null) {
          username = data['username'] as String?;
          tutorialDone = data['tutorialDone'] as bool?;
          gameTutorialShown = data['gameTutorialShown'] as bool?;
          usernameChangedOnce = data['usernameChangedOnce'] as bool?;
        }
      }
    } catch (_) {
      // Network hatası — devam, /scores'tan dene
    }

    // 2) /scores/{uid} — best score/streak. Username burada da var
    //    (her game over'da merge:true ile yazılıyor); /users yoksa fallback.
    final scoreSnap = await _scoreService.fetchScore(uid);

    final hasAnyData = scoreSnap != null ||
        (username != null && username.isNotEmpty) ||
        tutorialDone != null ||
        gameTutorialShown != null ||
        usernameChangedOnce != null;
    if (!hasAnyData) return null;

    return CloudAccountSnapshot(
      bestScore: scoreSnap?.bestScore ?? 0,
      bestStreak: scoreSnap?.bestStreak ?? 0,
      bestFlashScore: scoreSnap?.bestFlashScore ?? 0,
      username: (username != null && username.isNotEmpty)
          ? username
          : scoreSnap?.username,
      tutorialDone: tutorialDone,
      gameTutorialShown: gameTutorialShown,
      usernameChangedOnce: usernameChangedOnce,
    );
  }

  /// Hesap silme — kademeli:
  ///   1) Firestore /scores/{uid} sil (rules `delete: if owner`)
  ///   2) Firestore /users/{uid} sil
  ///   3) Firebase Auth user.delete() — anon için sorunsuz, linked için
  ///      `requires-recent-login` çıkabilir → [ReauthRequiredException]
  ///   4) Lokal tüm data sil
  ///   5) Anon UID re-create (ensureSignedIn)
  ///
  /// Caller (UI): exception yakalanırsa reauth flow → tekrar çağır.
  Future<void> deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Edge: hiç user yok. Lokal temizle, anon yeniden imzala, OK.
      await clearAllLocalData();
      await _auth.ensureSignedIn();
      return;
    }
    final uid = user.uid;

    // 1+2) Firestore — kullanıcı veri sahibiyse rules izin verir
    try {
      await _scoreService.deleteScoreDoc(uid);
    } catch (_) {
      // Doc yoksa veya offline → devam et
    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
    } catch (_) {}

    // 3) Firebase Auth
    try {
      await _auth.deleteCurrentUser();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Linked user → UI reauth'a yönlendirsin. Lokal data hâlâ duruyor;
        // reauth + tekrar deleteAccount() çağrıldığında temizlenir.
        final providerId = user.providerData.isNotEmpty
            ? user.providerData.first.providerId
            : null;
        throw ReauthRequiredException(providerId: providerId);
      }
      rethrow;
    }

    // 4) Lokal
    await clearAllLocalData();

    // 5) Yeni anon UID — splash + onboarding tertemiz görsün
    await _auth.ensureSignedIn();

    // Google sign-in cache temizliği (kullanıcı silip aynı Google ile tekrar
    // link denerse, hesap seçici dialog'unun doğru açılması için)
    try {
      await _ref.read(socialSignInServiceProvider).clearGoogleCache();
    } catch (_) {}
  }
}

final accountServiceProvider =
    Provider<AccountService>((ref) => AccountService(ref));

/// `fetchCloudSnapshot` çıktısı — kullanıcının cloud'daki tüm restore-edilebilir
/// verisi. Username + best score/streak + cross-device flag'ler.
///
/// Bool flag'ler nullable: cloud'da hiç yazılmamışsa `null`. Restore akışı
/// `null` durumunda lokal flag'e dokunmaz (örn. yeni hesabın eski cihazdaki
/// tutorial durumunu silmesin diye).
class CloudAccountSnapshot {
  final int bestScore;
  final int bestStreak;
  final int bestFlashScore;
  final String? username;
  final bool? tutorialDone;
  final bool? gameTutorialShown;
  final bool? usernameChangedOnce;

  const CloudAccountSnapshot({
    required this.bestScore,
    required this.bestStreak,
    required this.bestFlashScore,
    required this.username,
    required this.tutorialDone,
    required this.gameTutorialShown,
    required this.usernameChangedOnce,
  });
}
