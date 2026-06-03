import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences singleton'ı için provider. App start'ta `main()` içinde
/// `SharedPreferences.getInstance()` await edilir ve override ile geçirilir.
/// Bu sayede tüm Notifier'lar synchronously read/write yapabilir.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main() with the loaded instance.',
  );
});
