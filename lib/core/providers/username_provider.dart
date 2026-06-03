import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/core/providers/score_sync_provider.dart';
import 'package:find_math/core/providers/shared_preferences_provider.dart';

const _kUsernameKey = 'username_v1';

/// Username state'i: lokal cache + Firestore /users/{uid}.profile.username
/// Lokal first — offline'da bile çalışır. Firestore'a network varsa yazılır.
///
/// Validasyon: 3–16 karakter, harf/rakam/_, Türkçe yok.
class UsernameNotifier extends Notifier<String?> {
  static final _validRegex = RegExp(r'^[a-zA-Z0-9_]{3,16}$');

  @override
  String? build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final stored = prefs.getString(_kUsernameKey);
    return (stored != null && stored.isNotEmpty) ? stored : null;
  }

  /// Username valid mi?
  static bool isValid(String value) => _validRegex.hasMatch(value);

  /// Lokale yaz, cloud'a fire-and-forget sync (network hangs UI'ı bloklamasın).
  Future<void> set(String username) async {
    if (!isValid(username)) {
      throw ArgumentError('invalid username: $username');
    }
    state = username;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kUsernameKey, username);
    // Cloud sync UI'ı bekletmesin — Firestore offline kuyruklara kendi alır.
    // ignore: discarded_futures
    _syncToCloud(username);
  }

  Future<void> clear() async {
    state = null;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kUsernameKey);
  }

  /// Sessiz set — cloud sync YAPMAZ, sadece lokal yazar. Cloud restore'da
  /// kullanılır: zaten cloud'da olan değeri tekrar cloud'a yazmamak için.
  Future<void> setSilent(String username) async {
    if (!isValid(username)) return;
    state = username;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kUsernameKey, username);
  }

  /// Public force-sync — lokal username varsa Firestore'a yaz. Idempotent.
  /// Offline → online geçişinde `_OnlineSyncListener` tarafından çağrılır
  /// (kullanıcı offline'da username oluşturduysa, online'da cloud'a düşmeli).
  Future<void> syncToCloudIfNeeded() async {
    final username = state;
    if (username == null || username.isEmpty) return;
    await _syncToCloud(username);
  }

  /// Cloud sync — auth varsa Firestore'a yaz. Network/permission hatasında
  /// sessizce geç (kritik değil, lokal hâlâ doğru).
  ///
  /// İki yere yazılır:
  ///   1) `/users/{uid}` — profil dokümanı (her zaman)
  ///   2) `/scores/{uid}.username` — leaderboard'da gözüken isim (doküman
  ///      zaten varsa). Aksi halde leaderboard isim değişikliği bir sonraki
  ///      game over'a kadar yansımıyordu (B1 bug).
  Future<void> _syncToCloud(String username) async {
    final uid = ref.read(uidProvider);
    if (uid == null) return; // Auth yok, sync yapılamaz
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'username': username,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Silent fail — lokal hâlâ doğru, sonra retry
    }
    // Leaderboard satırını da güncelle (doc varsa) — fire-and-forget
    try {
      await ref
          .read(scoreServiceProvider)
          .updateUsername(uid: uid, username: username);
    } catch (_) {
      // Doc yoksa updateUsername zaten no-op; network hatası da sessiz
    }
  }
}

final usernameProvider =
    NotifierProvider<UsernameNotifier, String?>(UsernameNotifier.new);
