import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/auth_provider.dart';
import 'package:find_math/services/social_sign_in_service.dart';

final socialSignInServiceProvider =
    Provider<SocialSignInService>((ref) => SocialSignInService());

/// Aktif user'ın provider sağlayıcısı: 'google.com', 'apple.com', null (anonim).
final linkedProviderIdProvider = Provider<String?>((ref) {
  final user = ref.watch(authUserProvider).asData?.value;
  if (user == null || user.isAnonymous) return null;
  for (final p in user.providerData) {
    if (p.providerId == GoogleAuthProvider.PROVIDER_ID) return 'google.com';
    if (p.providerId == AppleAuthProvider.PROVIDER_ID) return 'apple.com';
  }
  return null;
});
