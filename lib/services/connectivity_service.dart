import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cihazın genel internet erişim durumu — `true` = en az bir tipte
/// (wifi/mobile/ethernet) bağlantı var, `false` = tamamen offline.
///
/// Not: gerçek internet doğruluğu garantili değildir (kullanıcı captive portal'a
/// bağlı olabilir, DNS bozuk olabilir). Cloud sync'in kendi try/catch'i var, bu
/// stream sadece "denesin mi" kararı için kaba bir filtre.
final connectivityStreamProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(_anyConnected);
});

/// Cihazın anlık bağlantı durumu (synchronous read için).
/// İlk çağrıda async fetch eder, sonra stream'e bırakır.
final connectivityProvider = Provider<bool>((ref) {
  final asyncValue = ref.watch(connectivityStreamProvider);
  return asyncValue.maybeWhen(
    data: (connected) => connected,
    orElse: () => true, // Bilinmiyorsa optimistic — false negatives engellesin
  );
});

bool _anyConnected(List<ConnectivityResult> results) {
  for (final r in results) {
    if (r != ConnectivityResult.none) return true;
  }
  return false;
}
