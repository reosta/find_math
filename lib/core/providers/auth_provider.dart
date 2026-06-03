import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/services/auth_service.dart';

/// Singleton AuthService.
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Aktif Firebase user (anonim ya da bağlı). null ise hâlâ auth alınmamış —
/// genelde offline veya init henüz tamamlanmamış demektir.
final authUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

/// Hızlı erişim: aktif UID. null = no auth.
final uidProvider = Provider<String?>((ref) {
  return ref.watch(authUserProvider).asData?.value?.uid;
});

/// Aktif user anonim mi (henüz Google/Apple ile linklenmemiş)?
final isAnonymousProvider = Provider<bool>((ref) {
  final user = ref.watch(authUserProvider).asData?.value;
  return user?.isAnonymous ?? true;
});
