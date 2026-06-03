import 'package:firebase_auth/firebase_auth.dart';

/// `linkCredential(allowReplace: false)` çağrılır ve Google/Apple credential
/// zaten başka bir hesaba bağlı çıkarsa fırlatılır. UI bu durumda kullanıcıya
/// "mevcut anonim ilerlemen kaybolacak, devam?" onayı gösterir; onaylarsa
/// service `signInWithCredential(credential)` ile o hesaba geçer.
class CredentialConflictException implements Exception {
  /// Çakışmaya neden olan credential — UI onayı sonrası `signInWithCredential`
  /// ile tekrar kullanılır (kullanıcının Google/Apple seçici dialog'unu iki
  /// kere açmaması için).
  final AuthCredential credential;
  CredentialConflictException(this.credential);
}

/// FirebaseAuth ince sarmalayıcısı. Asıl iş Firebase'in kendi instance'ında;
/// burada sadece game-specific helper'lar.
class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  String? get uid => _auth.currentUser?.uid;
  bool get isAnonymous => _auth.currentUser?.isAnonymous ?? false;
  bool get isSignedIn => _auth.currentUser != null;

  /// Firebase user state stream. `userChanges()` kullanılır (NOT
  /// `authStateChanges()`) çünkü `linkWithCredential` bir "profile change"
  /// sayılır — `authStateChanges` emit etmez ama `userChanges` eder. Anon →
  /// Google link sonrası UI'nın anında güncellenmesi için gerekli. Ayrıca
  /// token refresh ve diğer profile updates'i de yakalar (UI bağımlı
  /// provider'lar fazla rebuild etmez çünkü Riverpod equality check yapar).
  Stream<User?> authStateChanges() => _auth.userChanges();

  /// Eğer hiç user yoksa anonim oturum açar. Network hatasında sessizce geri dönerse
  /// lokalde devam edecek şekilde tasarlandı.
  Future<User?> ensureSignedIn() async {
    if (_auth.currentUser != null) return _auth.currentUser;
    try {
      final cred = await _auth.signInAnonymously();
      return cred.user;
    } catch (_) {
      return null;
    }
  }

  /// Mevcut anonim user'ı bir credential'a bağlar (Google/Apple). UID korunur,
  /// veriler kaybolmaz.
  ///
  /// `allowReplace`: credential başka bir hesaba bağlıysa davranış:
  ///   - **false** (default UI flow): [CredentialConflictException] fırlatır.
  ///     UI yakalar, kullanıcıya "ilerlemen kaybolacak" onayı gösterir.
  ///   - **true** (kullanıcı onayladıktan sonra): eski hesaba sessizce geçer.
  Future<User?> linkCredential(
    AuthCredential credential, {
    bool allowReplace = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      // Hiç user yok — direkt sign-in
      final cred = await _auth.signInWithCredential(credential);
      return cred.user;
    }
    if (user.isAnonymous) {
      try {
        final cred = await user.linkWithCredential(credential);
        return cred.user;
      } on FirebaseAuthException catch (e) {
        // Credential başka bir hesaba bağlı — kullanıcı onayı olmadan ezme.
        if (e.code == 'credential-already-in-use' ||
            e.code == 'email-already-in-use') {
          if (!allowReplace) {
            throw CredentialConflictException(credential);
          }
          await _auth.signOut();
          final cred = await _auth.signInWithCredential(credential);
          return cred.user;
        }
        rethrow;
      }
    } else {
      // Zaten linked — tekrar sign-in, idempotent
      final cred = await _auth.signInWithCredential(credential);
      return cred.user;
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Mevcut user'ı sil (Firebase Auth tarafında). Anon user için doğrudan
  /// çalışır — Firebase recent-login istemez. **Linked user için** Firebase
  /// son N dakika içinde sign-in olmamışsa `FirebaseAuthException
  /// 'requires-recent-login'` fırlatır; caller (AccountService) yakalayıp
  /// `SocialSignInService.reauthenticate*` ile yeniden imza alır, sonra
  /// tekrar `deleteCurrentUser` çağırır.
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.delete();
  }

  /// Mevcut user için recent-login credential yenilemesi. SocialSignInService
  /// Google/Apple credential alıp bunu çağırır; başarılı olursa Firebase
  /// `requires-recent-login` hatası bir sonraki delete çağrısında çıkmaz.
  Future<void> reauthenticate(AuthCredential credential) async {
    final user = _auth.currentUser;
    if (user == null) {
      // Edge case: sign-out olmuş → direkt sign-in. Aynı sonuç.
      await _auth.signInWithCredential(credential);
      return;
    }
    await user.reauthenticateWithCredential(credential);
  }
}
