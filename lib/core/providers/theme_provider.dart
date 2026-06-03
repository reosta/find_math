import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Açık/koyu tema durumu. SettingsScreen ve AppTheme tarafından okunur.
class ThemeIsDarkNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
  void toggle() => state = !state;
}

final themeIsDarkProvider =
    NotifierProvider<ThemeIsDarkNotifier, bool>(ThemeIsDarkNotifier.new);
