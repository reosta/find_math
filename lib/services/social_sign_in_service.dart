import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:find_math/services/auth_service.dart';

/// Google ve Apple sign-in flow'ları. Her ikisi de FirebaseAuth credential'a
/// dönüşür ve mevcut anonim user'a `linkWithCredential` ile bağlanır
/// (UID korunur, veriler aynı kalır).
class SocialSignInService {
  final AuthService _auth;
  final GoogleSignIn _google;
  bool _googleInitialized = false;

  SocialSignInService({AuthService? auth, GoogleSignIn? google})
      : _auth = auth ?? AuthService(),
        _google = google ?? GoogleSignIn.instance;

  /// Apple Sign-In yalnızca iOS'ta gösterilir.
  bool get isAppleAvailable => Platform.isIOS || Platform.isMacOS;

  /// Google ile giriş + mevcut anonim user'a link.
  ///
  /// Credential başka bir hesaba bağlıysa [CredentialConflictException]
  /// fırlatılır (anonim ilerlemeyi sessizce ezmemek için). UI dialog gösterip
  /// kullanıcı onaylarsa [confirmReplaceWithCredential] çağrılır.
  Future<User?> signInWithGoogle() async {
    // initialize() yalnızca ilk çağrıda — google_sign_in 7.x best practice.
    if (!_googleInitialized) {
      await _google.initialize();
      _googleInitialized = true;
    }
    final GoogleSignInAccount account = await _google.authenticate();
    final GoogleSignInAuthentication auth = account.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: auth.idToken,
    );
    return _auth.linkCredential(credential, allowReplace: false);
  }

  /// Apple ile giriş + mevcut anonim user'a link.
  ///
  /// **Nonce flow (replay-attack koruması — Firebase önerisi)**:
  ///   1) `rawNonce` = rastgele string
  ///   2) `nonce` = SHA256(rawNonce) → Apple'a gönderilir
  ///   3) Apple identityToken döner; içinde Apple'ın hash'lediği nonce var
  ///   4) Firebase credential'a `rawNonce` verilir; Firebase aynı SHA256'yı
  ///      hesaplayıp Apple'ın token'ındaki ile karşılaştırır
  /// Nonce eksikse Firebase bazı durumlarda credential'ı reddeder.
  ///
  /// Credential başka bir hesaba bağlıysa [CredentialConflictException]
  /// fırlatılır — Google ile aynı flow.
  Future<User?> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = _sha256(rawNonce);
    final apple = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );
    final credential = OAuthProvider('apple.com').credential(
      idToken: apple.identityToken,
      rawNonce: rawNonce,
      accessToken: apple.authorizationCode,
    );
    return _auth.linkCredential(credential, allowReplace: false);
  }

  /// Conflict onayı sonrası — anonim ilerlemeyi bırak, mevcut Google/Apple
  /// hesabına geç. Yalnızca [CredentialConflictException]'dan gelen credential
  /// ile çağrılmalı (kullanıcı sign-in dialog'unu ikinci kez görmesin diye
  /// service'in cache'lediği credential).
  Future<User?> confirmReplaceWithCredential(AuthCredential credential) {
    return _auth.linkCredential(credential, allowReplace: true);
  }

  /// Recent-login için Google credential yenile. Hesap silme akışında çağrılır
  /// (Firebase `user.delete()` `requires-recent-login` fırlatırsa). User
  /// dialog ile Google hesabını **tekrar** seçer; alınan credential ile mevcut
  /// linked user yenilenir (UID değişmez).
  Future<void> reauthenticateGoogle() async {
    if (!_googleInitialized) {
      await _google.initialize();
      _googleInitialized = true;
    }
    final account = await _google.authenticate();
    final auth = account.authentication;
    final credential = GoogleAuthProvider.credential(idToken: auth.idToken);
    await _auth.reauthenticate(credential);
  }

  /// Recent-login için Apple credential yenile. Apple bazı durumlarda ikinci
  /// sign-in'de email/name dönmez ama identityToken yine credentialvalidir.
  Future<void> reauthenticateApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = _sha256(rawNonce);
    final apple = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );
    final credential = OAuthProvider('apple.com').credential(
      idToken: apple.identityToken,
      rawNonce: rawNonce,
      accessToken: apple.authorizationCode,
    );
    await _auth.reauthenticate(credential);
  }

  /// Hesap silme sonrası Google sign-in cache temizliği — bir sonraki link
  /// denemesinde "hesap seç" dialog'u doğru açılsın diye.
  Future<void> clearGoogleCache() async {
    try {
      await _google.signOut();
    } catch (_) {}
  }

  /// 32 karakterlik rastgele nonce (Apple/Firebase önerisi).
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
        length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();
}
