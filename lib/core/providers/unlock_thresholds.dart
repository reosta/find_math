import 'package:flutter/foundation.dart' show kDebugMode;

/// Skor bazlı kilit eşikleri. Bottom nav (koleksiyon, sıralama) ve menüdeki
/// günün sorusu butonu bu eşiklere göre kilitlidir. Kullanıcının high score'u
/// (en yüksek klasik mod skoru) eşik veya üstündeyse açılır.
///
/// Ekonomi referansı: klasik mod doğru cevap ~150 puan (100 base + streak +
/// 50 allFour). Tipik 1 oyun ~600-1200 puan.
///
/// **Debug build**: Tüm eşikler 0 → bottom nav sekmeleri, daily challenge ve
/// combo run anında açık (test akışını hızlandırır). Release build'de prod
/// değerleri otomatik geri gelir — production yayını için ek bir adım yok.
class UnlockThresholds {
  // Production değerleri — release build'de geçerli.
  static const int _dailyChallengeProd = 500;
  static const int _collectionProd = 800;
  static const int _leaderboardProd = 2000;
  static const int _comboRunProd = 1500;
  static const int _flashMathProd = 1500;

  /// Günün sorusu — erken açılır, motivasyon.
  static int get dailyChallenge => kDebugMode ? 0 : _dailyChallengeProd;

  /// Koleksiyon — birkaç oyundan sonra.
  static int get collection => kDebugMode ? 0 : _collectionProd;

  /// Sıralama — daha sonra, gerçek rekabet için.
  static int get leaderboard => kDebugMode ? 0 : _leaderboardProd;

  /// Combo Run (1 can, skip yok) — tecrübeli oyuncular için.
  static int get comboRun => kDebugMode ? 0 : _comboRunProd;

  /// Flash Aritmetik — hız oyunu, classic'ten bağımsız mekanik. Kullanıcı
  /// önce 24-game'i kavradıktan sonra çeşitlilik için açılır.
  static int get flashMath => kDebugMode ? 0 : _flashMathProd;

  const UnlockThresholds._();
}
