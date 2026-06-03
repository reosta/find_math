import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/providers/shared_preferences_provider.dart';
import 'package:find_math/services/account_service.dart';

const _kUsernameChangedOnceKey = 'username_changed_once_v1';
const _kCloudField = 'usernameChangedOnce';

/// Kullanıcı adının **bir kez** değiştirildiğini işaretler. Onboarding'deki
/// ilk username set'i bu flag'i TETİKLEMEZ — yalnızca settings'teki edit
/// dialog'undan değişim sonrası set edilir.
///
/// **Cross-device sync** (`/users/{uid}.usernameChangedOnce`): kullanıcı bir
/// cihazda username değiştirdiyse, başka cihaza link olunca aynı kilit
/// gelir — cihaz değiştirip sürekli rename exploit'i engellenir.
///
/// Hesap silindiğinde [AccountService._userBoundKeys] içine eklenmiş, dolayısı
/// ile sıfırlanır.
class UsernameChangedOnceNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_kUsernameChangedOnceKey) ?? false;
  }

  Future<void> markChanged() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kUsernameChangedOnceKey, true);
    // ignore: discarded_futures
    ref.read(accountServiceProvider).setProfileFlag(_kCloudField, true);
  }

  /// Cloud restore'da kullanılır — lokali yaz, cloud'a re-write yapma.
  Future<void> setSilent(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kUsernameChangedOnceKey, value);
  }
}

final usernameChangedOnceProvider =
    NotifierProvider<UsernameChangedOnceNotifier, bool>(
        UsernameChangedOnceNotifier.new);
