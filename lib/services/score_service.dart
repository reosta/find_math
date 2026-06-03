import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore üzerindeki skor okuma/yazma işlemleri.
/// Yapı: /scores/{uid} (her kullanıcı için tek doküman, en yüksek skor).
class ScoreService {
  final FirebaseFirestore _db;

  ScoreService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  /// Yeni en yüksek skor varsa Firestore'a yaz. Mevcut bestScore'dan büyükse
  /// günceller; eşit/küçükse no-op (server timestamp güncellenir ki "son
  /// aktif" sıralaması için kullanılabilsin).
  Future<void> recordScore({
    required String uid,
    required String username,
    required int score,
    required int bestStreak,
    required int correctCount,
    required int wrongCount,
  }) async {
    final ref = _db.collection('scores').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final existing = (snap.data()?['bestScore'] as int?) ?? 0;
      final isNewBest = score > existing;
      final data = <String, dynamic>{
        'uid': uid,
        'username': username,
        'updatedAt': FieldValue.serverTimestamp(),
        // total counters: increment via Transaction
        'totalGames': FieldValue.increment(1),
        'totalCorrect': FieldValue.increment(correctCount),
        'totalWrong': FieldValue.increment(wrongCount),
        if (isNewBest) ...{
          'bestScore': score,
          'bestStreak': bestStreak,
          'bestAt': FieldValue.serverTimestamp(),
        },
      };
      tx.set(ref, data, SetOptions(merge: true));
    });
  }

  /// Sadece "en yüksek skor" yazımı — totalGames/totalCorrect/totalWrong'a
  /// dokunmaz. Offline → online geçişinde retry için kullanılır: gerçek bir
  /// game over yaşanmadığı için totals şişirilmemeli.
  ///
  /// `bestStreak` opsiyonel: null verilirse cloud'daki mevcut değer korunur
  /// (sadece bestScore + bestAt güncellenir). Local'de bestStreak biliniyorsa
  /// verilebilir.
  Future<void> recordBestScoreOnly({
    required String uid,
    required String username,
    required int score,
    int? bestStreak,
  }) async {
    final ref = _db.collection('scores').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final existing = (snap.data()?['bestScore'] as int?) ?? 0;
      // Yeni best değilse no-op (eski değerleri koru).
      if (score <= existing) return;
      final data = <String, dynamic>{
        'uid': uid,
        'username': username,
        'updatedAt': FieldValue.serverTimestamp(),
        'bestScore': score,
        'bestAt': FieldValue.serverTimestamp(),
        if (bestStreak != null) 'bestStreak': bestStreak,
      };
      tx.set(ref, data, SetOptions(merge: true));
    });
  }

  /// Username değişikliği — `/scores/{uid}.username` field'ını güncelle.
  /// Settings'ten kullanıcı isim değiştirdiğinde leaderboard'da hâlâ eski
  /// isim görünmesin diye gerekli. Sadece doc varsa update; yoksa no-op
  /// (kullanıcı henüz oyun oynamamış → leaderboard'da zaten yok).
  ///
  /// merge:true ile sadece `username` + `updatedAt` field'larını yazar;
  /// bestScore/totals dokunulmaz. Rules üzerinde `uid` zorunlu olduğu için
  /// onu da geçiyoruz; merge:true ile mevcut uid değişmez.
  Future<void> updateUsername({
    required String uid,
    required String username,
  }) async {
    final ref = _db.collection('scores').doc(uid);
    final snap = await ref.get();
    if (!snap.exists) return; // Henüz score yok, leaderboard'da değil
    await ref.set({
      'uid': uid,
      'username': username,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Tek bir kullanıcının cloud score dokümanını çeker. Re-link sonrası
  /// "cloud → lokal restore" akışında kullanılır: linked olunca eski hesabın
  /// bestScore + bestStreak + username'i lokale geri yansıt.
  ///
  /// `null` döner: doc yok (kullanıcı hiç oyun oynamamış) veya network hatası.
  Future<CloudScoreSnapshot?> fetchScore(String uid) async {
    try {
      final snap = await _db.collection('scores').doc(uid).get();
      if (!snap.exists) return null;
      final data = snap.data();
      if (data == null) return null;
      return CloudScoreSnapshot(
        bestScore: (data['bestScore'] as int?) ?? 0,
        bestStreak: (data['bestStreak'] as int?) ?? 0,
        bestFlashScore: (data['bestFlashScore'] as int?) ?? 0,
        username: data['username'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  /// Hesap silme — `/scores/{uid}` dokümanını sil. Rules `delete: if owner`
  /// olmalı (firestore.rules). Network/permission hatasında throw eder
  /// (caller AccountService genel try/catch ile yutar).
  Future<void> deleteScoreDoc(String uid) async {
    await _db.collection('scores').doc(uid).delete();
  }

  /// Top N entries (bestScore desc) — classic mode leaderboard.
  Stream<List<LeaderEntry>> topScoresStream({int limit = 50}) {
    return _db
        .collection('scores')
        .orderBy('bestScore', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => LeaderEntry.fromDoc(d.id, d.data()))
            .toList());
  }

  // ─── Flash Aritmetik leaderboard ─────────────────────

  /// Flash skor yazımı — `/scores/{uid}` doc'una `bestFlashScore` field
  /// olarak eklenir. Classic'tan **bağımsız** çünkü farklı mekanik. Aynı doc
  /// kullanıyoruz (hesap silme + rules tek noktada yönetilsin). Game over'da
  /// çağrılır.
  ///
  /// Mevcut bestFlashScore'dan büyükse update; aksi halde no-op. Classic
  /// `recordScore`'un aksine totals'a dokunmuyoruz (flash totals şu an
  /// takip edilmiyor; ileride istenirse `totalFlashGames` eklenebilir).
  Future<void> recordFlashScore({
    required String uid,
    required String username,
    required int score,
  }) async {
    final ref = _db.collection('scores').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final existing = (snap.data()?['bestFlashScore'] as int?) ?? 0;
      if (score <= existing) return;
      tx.set(ref, {
        'uid': uid,
        'username': username,
        'updatedAt': FieldValue.serverTimestamp(),
        'bestFlashScore': score,
        'bestFlashAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  /// Flash skoru için top N — `bestFlashScore desc` + `> 0` filter
  /// (oynamamış user'lar listede görünmesin). Single-field index Firestore
  /// otomatik kurar.
  Stream<List<LeaderEntry>> topFlashScoresStream({int limit = 50}) {
    return _db
        .collection('scores')
        .where('bestFlashScore', isGreaterThan: 0)
        .orderBy('bestFlashScore', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => LeaderEntry.fromFlashDoc(d.id, d.data()))
            .toList());
  }
}

/// `fetchScore` çıktısı — bir kullanıcının cloud'daki özet skor bilgisi.
/// Hem classic hem flash skorları içerir.
class CloudScoreSnapshot {
  final int bestScore;
  final int bestStreak;
  final int bestFlashScore;
  final String? username;
  const CloudScoreSnapshot({
    required this.bestScore,
    required this.bestStreak,
    required this.bestFlashScore,
    required this.username,
  });
}

/// Leaderboard satırı. Hem classic hem flash leaderboard'unda kullanılır;
/// `bestScore` field'ı mode'a göre farklı kaynaktan gelir
/// (classic→bestScore, flash→bestFlashScore).
class LeaderEntry {
  final String uid;
  final String username;
  final int bestScore;
  final int bestStreak;

  const LeaderEntry({
    required this.uid,
    required this.username,
    required this.bestScore,
    required this.bestStreak,
  });

  factory LeaderEntry.fromDoc(String uid, Map<String, dynamic> data) =>
      LeaderEntry(
        uid: uid,
        username: (data['username'] as String?) ?? 'oyuncu',
        bestScore: (data['bestScore'] as int?) ?? 0,
        bestStreak: (data['bestStreak'] as int?) ?? 0,
      );

  /// Flash leaderboard satırı — `bestScore` field'ı `bestFlashScore`'dan
  /// alınır. UI tarafından aynı `bestScore` getter ile okunur, mode-aware
  /// görünüm sağlanır.
  factory LeaderEntry.fromFlashDoc(String uid, Map<String, dynamic> data) =>
      LeaderEntry(
        uid: uid,
        username: (data['username'] as String?) ?? 'oyuncu',
        bestScore: (data['bestFlashScore'] as int?) ?? 0,
        bestStreak: 0, // Flash'ta streak ayrı tutulmuyor
      );
}
