import 'package:flutter_riverpod/flutter_riverpod.dart';

/// MainMenu shell'inin sekme indeksi. 0=menü, 1=koleksiyon, 2=sıralama, 3=ayarlar.
class MainMenuViewModel extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) {
    if (index < 0 || index > 3) return;
    state = index;
  }
}

final mainMenuViewModelProvider =
    NotifierProvider<MainMenuViewModel, int>(MainMenuViewModel.new);
