import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/locale_provider.dart';
import 'package:find_math/core/providers/theme_provider.dart';
import 'package:find_math/core/router/app_router.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

class FindMathApp extends ConsumerWidget {
  const FindMathApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeIsDarkProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);

    return AppTheme(
      isDark: isDark,
      palette: isDark ? AppColorsPalette.dark : AppColorsPalette.light,
      child: MaterialApp.router(
        title: 'FindMath',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
  }
}
