import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Desteklenen 7 dil. Bottom-of-app dil seçici bunları gösterir.
const supportedLocales = <Locale>[
  Locale('tr'),
  Locale('en'),
  Locale('es'),
  Locale('de'),
  Locale('fr'),
  Locale('pt'),
  Locale('ru'),
];

/// Aktif uygulama dili. Varsayılan: Türkçe.
/// İleride `shared_preferences` ile kalıcı hale getirilecek.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('tr');

  void set(Locale locale) {
    if (!supportedLocales.contains(locale)) return;
    state = locale;
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
