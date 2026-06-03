import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/features/flash/view/flash_screen.dart';
import 'package:find_math/features/game/view/game_screen.dart';
import 'package:find_math/features/legal/view/about_screen.dart';
import 'package:find_math/features/legal/view/privacy_policy_screen.dart';
import 'package:find_math/features/legal/view/terms_of_service_screen.dart';
import 'package:find_math/features/main_menu/view/main_menu_screen.dart';
import 'package:find_math/features/onboarding/view/username_screen.dart';
import 'package:find_math/features/result/view/result_screen.dart';
import 'package:find_math/features/splash/view/splash_screen.dart';
import 'package:find_math/features/tutorial/view/tutorial_screen.dart';

/// Uygulama rotaları.
/// - `/`         splash
/// - `/menu`     bottom nav shell (4 sekme: menü / koleksiyon / sıralama / ayarlar)
/// - `/game`     oyun ekranı (push, shell dışı)
/// - `/result`   sonuç ekranı (push, shell dışı)
///
/// Sıralama / koleksiyon / ayarlar standalone rota DEĞİL — sadece bottom nav
/// üzerinden erişilir. Bu, deep-link gereksinimi çıkana kadar yeterli.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Otomatik screen_view event'i (kullanıcı hangi rotada ne kadar kaldı).
  // Firebase init fail olduysa (offline cold-start, widget test ortamı)
  // observer'ı kurma — yoksa `FirebaseAnalytics.instance` patlar.
  final observers = <NavigatorObserver>[];
  if (Firebase.apps.isNotEmpty) {
    try {
      observers.add(FirebaseAnalyticsObserver(
        analytics: FirebaseAnalytics.instance,
      ));
    } catch (_) {}
  }
  return GoRouter(
    initialLocation: '/',
    observers: observers,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding/username',
        builder: (_, __) => const UsernameScreen(),
      ),
      GoRoute(
        path: '/tutorial',
        builder: (_, __) => const TutorialScreen(),
      ),
      GoRoute(
        path: '/menu',
        builder: (_, __) => const MainMenuScreen(),
      ),
      GoRoute(
        path: '/game',
        builder: (_, __) => const GameScreen(),
      ),
      GoRoute(
        path: '/flash',
        builder: (_, __) => const FlashScreen(),
      ),
      GoRoute(
        path: '/result',
        builder: (_, __) => const ResultScreen(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (_, __) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (_, __) => const TermsOfServiceScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (_, __) => const AboutScreen(),
      ),
    ],
  );
});
