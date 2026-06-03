# CLAUDE.md

Bu dosya, bu Flutter projesinde çalışan Claude Code (veya başka AI) için **birinci kaynak rehberdir**. Açtığın her oturumda önce bunu, sonra `FINDMATH_FLUTTER_HANDOFF.md` dosyasını oku.

---

## 1. Proje

**FindMath** — kareli kağıt + karakalem estetiğinde kafadan hesap oyunu. iOS/Android, telefon (dikey + yatay) ve tablet (dikey + yatay) için **tek kod tabanı**. Yatay zorlama yok; kullanıcı cihazını çevirebilir.

- Flutter SDK: `^3.11.0` (bkz. `pubspec.yaml`)
- **State management**: Riverpod 3.x (`flutter_riverpod: ^3.2.1`) — MVVM pattern, `Notifier` = ViewModel
- **Routing**: `go_router: ^17.2.3`
- **Mimari**: MVVM + feature-based klasörleme (`lib/features/<feature>/{view, viewmodel, model}/`)
- Persistance: yok (skor in-memory; uygulama kapanınca sıfırlanır)
- Lokalizasyon: yok (UI metinleri Türkçe, hardcoded)

---

## 2. Otorite Sırası (Çatışma Çözümü)

1. **Mevcut kod** — gerçeklik buradadır.
2. **Bu dosya (CLAUDE.md)** — güncel mimari ve kod kalıpları.
3. **`FINDMATH_FLUTTER_HANDOFF.md`** — orijinal tasarım/responsive kuralları (mimari kısmı eskimiştir).

---

## 3. Asla Dokunma (Çekirdek Dosyalar)

Tasarım sisteminin omurgası — kullanıcı açıkça istemedikçe **düzenleme**:

- `lib/core/theme/responsive.dart` — `Responsive`, `DeviceType`
- `lib/core/theme/colors.dart` — `AppColors`, `AppColorsDark`, `AppColorsPalette`, `AppTheme`
- `lib/core/theme/text_styles.dart` — `AppText` font sabitleri
- `lib/core/widgets/sketch_painters.dart` — 4 primitive painter
- `lib/core/widgets/paper_page.dart` — `PaperPage` + `_GridPainter`
- `lib/core/widgets/icon_asset.dart` — `IconAsset` (fallback dahil)
- `lib/core/widgets/sketch_button.dart` — `SketchButton`
- `lib/core/widgets/sketch_bottom_nav.dart` — `SketchBottomNav`, `SketchNavItem`
- `lib/core/widgets/sketch_popup.dart` — `SketchPopup` (generic modal, `SketchPopup.show<T>(...)` ile aç)

---

## 4. Hard Rules (Tasarım Sistemi + Etkileşim)

> Çelişki olursa **bu liste** geçerlidir. Yeni özellik / ekran / widget eklerken bu kuralların hepsine uy — biri bile ihlal edilirse iş eksik sayılır.

### 4.1 Görsel sistem
1. **Tasarım dilini değiştirme.** Tüm kutu/buton/çerçeve `SketchRectPainter` (veya kardeşleri) ile çizilir. Material `Container` (background dışında), `ElevatedButton`, `Card`, `Border`, `BoxDecoration` (background dışında) **kullanma**.
2. **Material/Cupertino ikon kullanma.** `IconAsset('isim')` ile PNG yükle.
3. **`Image.asset` veya `Icon()` doğrudan kullanma** — `IconAsset` zaten var.
4. **Yeni font yok.** Sadece `Caveat`, `Kalam`, `ShadowsIntoLight`, `ArchitectsDaughter`.
5. **Yeni renk uydurma.** Sadece `AppTheme.of(context).palette.*`.
6. **Her painter'a benzersiz `seed`.** Aynı ekrandaki kardeş öğelere farklı seed.
7. **Tasarım sistemi primitivlerinin etrafına wrapper widget yazma.** `SketchButton`, `IconAsset`, `SketchRectPainter`, `PaperPage` vb. doğrudan inline kullanılır. Sadece parametreleri forward eden private widget (`_PlayButton extends StatelessWidget` → `SketchButton(...)`) yasaktır — gereksiz soyutlama.

### 4.2 Responsive (ZORUNLU — atlanmaz)
8. **Sabit pixel yazma.** Tüm boyutlar `Responsive.of(context)` üzerinden — `r.value(phone: X, tablet: Y)` veya `r.scale(N)`. **İstisna yok.**
9. **`r.value(...)` çağrısında `phone:` her zaman zorunlu** (responsive.dart'ta required).
10. **Her ekran 4 cihazda test edilir** — telefon dikey, telefon yatay, tablet dikey, tablet yatay. Bunlardan birinde overflow / kırpılma / kötü oran varsa iş bitmemiştir.
11. **`SystemChrome.setPreferredOrientations` çağırma.** Yatay zorlama yok; kullanıcı cihazını çevirebilir.
12. **Telefon dikey ile diğerleri için iki ayrı düzen** yaz (`r.isPhone && r.isPortrait` ile branch). Tablet ve yatay'da daha geniş düzenler kullan.

### 4.3 Animasyon (oyunun doğasına uygun, ZORUNLU)
13. **Anlamlı her durum geçişine animasyon ekle.** Dahil ama bunlarla sınırlı değil: ekran geçişleri, doğru/yanlış cevap, can kaybı, soru değişimi, kazanma/kaybetme, tab değişimi, buton press, kilit açılması.
14. **Karakalem estetiğine uygun animasyon türleri:** `AnimatedScale` (buton press), `AnimatedOpacity` / fade, `AnimatedPositioned` / slide, `AnimatedBuilder` ile sketch seed değişimi (titreyen/silkelenen efekt), `AnimationController` + custom curve. `Material` motion (ripple, hero) **kullanma** — kağıt/kalem hissini bozar.
15. **Süre tutarlılığı:** kısa etkileşim (buton press) ~100ms, durum geçişi ~200–300ms, ekran transition ~250–400ms. `Duration` sabit kullan, çok hızlı (<80ms) veya çok yavaş (>500ms) animasyon kullanma.
16. **Animasyon `Responsive` ile uyumlu çalışmalı** — boyut hesaplarken `r.value/scale` kullan, animation duration'ı cihaz tipine göre değiştirme.

### 4.4 Haptic feedback (ZORUNLU)
17. **Anlamlı her dokunsal etkileşime haptic ekle.** `import 'package:flutter/services.dart';` (ek paket gerekmez) → `HapticFeedback.X()`.
18. **Seviye eşlemesi:**
    - `selectionClick()` — sekme değişimi, küçük seçimler, klavye tuşu
    - `lightImpact()` — buton press (oyna, menü, normal aksiyonlar)
    - `mediumImpact()` — doğru cevap, başarılı işlem, kazanma
    - `heavyImpact()` — yanlış cevap, can kaybı, hata, kaybetme
    - `vibrate()` — sadece kritik bildirim (örn. süre bitti); aşırı kullanma
19. **Merkezi sarmalayıcı: `lib/services/haptic_service.dart` (`SettingsHaptics` extension).** Kullanım — tek satır, ConsumerWidget veya Notifier farketmez:
    ```dart
    ref.read(settingsViewModelProvider).selection();  // sekme/seçim
    ref.read(settingsViewModelProvider).light();      // buton press
    ref.read(settingsViewModelProvider).medium();     // doğru cevap, başarı
    ref.read(settingsViewModelProvider).heavy();      // yanlış cevap, hata
    ref.read(settingsViewModelProvider).vibrate();    // kritik
    ```
    `hapticEnabled: false` ise no-op. **Yeni kod bu pattern'ı kullansın** — mevcut `if (settings.hapticEnabled) HapticFeedback.X()` çağrıları çalışır durumda, dokunma zorunluluğu yok ama yeni eklenen yerler service üzerinden gitsin.

### 4.5 Ses (audio) — ZORUNLU
> Sadece **menü müziği** var (`assets/sounds/menu_music.wav`). Paket: `audioplayers ^6.5.0`. SFX (button_click/correct/wrong) **denedik, kaldırdık** — iOS/Android default audio session SFX çalınca music player'ının focus'unu çalıyor; per-player AudioContext / lowLatency / onComplete-resume çözümleri ya init'i bozdu ya akıcılık kaybına neden oldu. Yeniden eklemek istenirse `flame_audio` veya `flutter_soloud` gibi SoundPool tabanlı paket gerekir.

24. **AudioService API**: sadece `startMenuMusic(volume:)`, `stopMenuMusic()`, `setMusicVolume(v)`. SFX yok — yeni button click sesi vb. eklenmek istenirse §4.5 baş notunu oku, paket değişimi gerekiyor.
25. **Müzik lifecycle**: ilk başlatma `MainMenuScreen.initState`'te (sadece `_shouldPlayMusic(s) = s.soundEnabled && s.musicVolume > 0` doğruysa). **`/game`'e geçişte müzik DURMAZ** — kareli kağıt atmosferi oyun süresince akmaya devam etsin diye bilerek dispose'ta `stopMenuMusic` yok. Menüye dönünce `startMenuMusic` idempotent (zaten çalıyorsa sadece volume günceller). Settings değişimine reaktif kontrol `ref.listen(settingsViewModelProvider)` ile build içinde; settings UI yalnızca menüde görünür olduğundan menü tekrar açıldığında yeniden bağlanır. Başka ekran müzik başlatmaz/durdurmaz.
26. **Volume slider**: `lib/core/widgets/sketch_slider.dart` (`SketchSlider`) — sketch çerçeve + hatch fill + sketch thumb. Material `Slider` yasak.
27. **`settings.soundEnabled` artık master mute** (sadece müzik için, SFX olmadığından): false → music susar, true + volume > 0 → music çalar.

### 4.6 Tipografi okunabilirliği (ZORUNLU)
> Kullanıcı testi: küçük fontlar (r.scale(12-13)) ve düşük opaklık (0.5-0.6) en sık şikayet edilen UX sorunuydu. Aşağıdaki tabanı asla geçme.

20. **Caption/info metni minimum `r.scale(15)`.** Kalam / ArchitectsDaughter / ShadowsIntoLight el yazısı fontları küçük puntoda iyice silikleşir — 12-13 px değerlerini kullanma. İki istisna: (a) kompakt badge/chip etiketleri (`comingSoonBadge`, "İPUCU" labeli, difficulty badge gibi) `r.scale(13-14)` olabilir, ama yalnızca `letterSpacing` + `uppercase` ile kompanse edildiğinde; (b) `SketchBottomNav` etiketleri kompakt nav alanı kısıtı nedeniyle `r.value(phone: 14, tablet: 17)`.
21. **Silikleştirilmiş metin opaklığı `0.7` altına inmesin.** Caption/hint için `withOpacity(0.55-0.6)` küçük ekranlarda neredeyse okunamaz. Versiyon/timestamp gibi *gerçekten* tali bilgi için 0.6 izinli, daha azı yasak.
22. **Hardcoded `fontSize: N` kullanma.** Her zaman `r.scale(...)` veya `r.value(phone:, tablet:)`. Aksi halde küçük cihazlarda fontlar daha da küçülür (textScale floor `0.95`).
23. **`Responsive.textScale` clamp aralığı `0.95-1.6`.** Küçük telefonlarda metni *neredeyse hiç* küçültme — 0.85 floor kullanıcı testlerinde "yazı çok ufak" şikayetine sebep oldu, dokunma.

---

## 5. Klasör Yapısı (MVVM + features/)

```
lib/
├── main.dart                          Firebase init + AdsService init + ProviderScope override
├── app.dart                           AppTheme + MaterialApp.router + l10n + locale
├── firebase_options.dart              flutterfire configure çıktısı (DOKUNMA)
├── l10n/                              ARB kaynakları + üretilen kod
│   ├── app_en.arb (template) + app_tr.arb + app_es/de/fr/pt/ru.arb
│   └── generated/app_localizations*.dart  (flutter gen-l10n çıktısı, DOKUNMA)
├── core/
│   ├── theme/                         (DOKUNMA)
│   ├── widgets/                       (DOKUNMA tasarım sistemi + yardımcılar)
│   │   ├── sketch_painters.dart       4 primitive painter
│   │   ├── sketch_button.dart, sketch_bottom_nav.dart, sketch_popup.dart
│   │   ├── sketch_progress_bar.dart   splash + game timer ortak
│   │   ├── paper_page.dart            (expand: bool — fullscreen veya content-driven)
│   │   ├── icon_asset.dart            SVG-first, error fallback PNG → harf kutusu
│   │   ├── back_to_exit_scope.dart    "tekrar bas çıkmak için" SnackBar pattern
│   │   └── doodle.dart
│   ├── providers/                     Cross-feature state (Riverpod)
│   │   ├── shared_preferences_provider.dart  SharedPreferences instance (main'de override)
│   │   ├── theme_provider.dart        themeIsDarkProvider (default false=light)
│   │   ├── locale_provider.dart       localeProvider (default tr)
│   │   ├── auth_provider.dart         Firebase auth Stream<User?> + uid + isAnonymous
│   │   ├── username_provider.dart     PERSISTENT lokal + Firestore /users/{uid} sync
│   │   ├── tutorial_provider.dart     PERSISTENT bir kez game tutorial popup'ı için
│   │   ├── has_played_provider.dart   PERSISTENT (legacy; lock kontrolü artık highScore'la)
│   │   ├── high_score_provider.dart   PERSISTENT en yüksek klasik skor (recordIfBest)
│   │   ├── unlock_thresholds.dart     Skor bazlı kilit eşikleri (sınıf, sabitler)
│   │   ├── active_game_mode_provider.dart  Game'e girmeden mode set (classic|daily)
│   │   ├── daily_challenge_provider.dart   PERSISTENT günün challenge state'i
│   │   ├── last_game_result_provider.dart  PERSISTENT son oyun sonucu (JSON)
│   │   ├── score_sync_provider.dart   Cloud sync controller + Firestore top scores stream
│   │   ├── premium_provider.dart      PERSISTENT reklamsız mode flag (IAP success'inde set edilir)
│   │   ├── ads_provider.dart          AdsController (premium kontrolü dahil)
│   │   └── social_sign_in_provider.dart  Google/Apple link service + linkedProviderId
│   └── router/app_router.dart         GoRouter (8 rota)
├── services/                          External integration ince sarmalayıcılar
│   ├── auth_service.dart              FirebaseAuth + ensureSignedIn (anon) + linkCredential
│   ├── score_service.dart             Firestore /scores read/write (transaction'lı)
│   ├── social_sign_in_service.dart    Google + Apple → Firebase credential + link
│   └── ads_service.dart               AdMob: Interstitial / Rewarded / App Open + frequency cap
└── features/
    ├── splash/
    │   └── view/splash_screen.dart           Animasyon → username yoksa onboarding'e
    ├── onboarding/
    │   └── view/username_screen.dart         3-16 char username, BackToExitScope ile sarmalı
    ├── main_menu/                            ← bottom nav SHELL
    │   ├── view/main_menu_screen.dart        BackToExitScope + PaperPage + IndexedStack
    │   ├── view/tabs/menu_tab.dart           logo + günün sorusu + oyna + son skor
    │   └── viewmodel/main_menu_view_model.dart  currentTabIndex
    ├── collection/                           ← Tab 1 (TAM)
    │   ├── view/collection_screen.dart       grid + filter chips + empty state
    │   ├── view/widgets/                     puzzle_card, filter_chips, empty_state, detail_popup, rarity_helpers
    │   ├── viewmodel/collection_view_model.dart  PERSISTENT JSON
    │   └── model/collection_entry.dart       toJson/fromJson + rarity getter
    ├── leaderboard/                          ← Tab 2
    │   ├── view/leaderboard_screen.dart      Firestore stream + empty state
    │   ├── viewmodel/leaderboard_view_model.dart  topScoresStreamProvider'dan beslenir
    │   └── model/player.dart
    ├── settings/                             ← Tab 3 (TAM)
    │   ├── view/settings_screen.dart  dil / görünüm / zorluk / ses-titreşim / hesap (gerçek auth) / premium / hakkında
    │   ├── viewmodel/settings_view_model.dart   PERSISTENT: sound, haptic, baseDifficulty
    │   └── model/settings_state.dart
    ├── legal/                                ← bottom nav DIŞI (push)
    │   └── view/                              legal_document_layout + privacy/terms/about
    ├── game/                                 ← bottom nav DIŞI. 24-game / Countdown.
    │   ├── domain/                           Saf Dart (test edilebilir)
    │   │   ├── expression_evaluator.dart     Shunting-yard + allNumbersUsed
    │   │   ├── puzzle_generator.dart         seed parametresi (daily için)
    │   │   └── puzzle_solver.dart            5 tree × 24 perm × 64 op = 7,680 ifade
    │   ├── model/
    │   │   ├── difficulty.dart               kolay/orta/zor/usta + winThreshold + DifficultyTime (puzzleTimeSeconds, wrongPenaltySeconds, skipTimePercent)
    │   │   ├── expression_token.dart         sealed
    │   │   ├── puzzle.dart, game_mode.dart (classic/daily/review), game_state_model.dart (liveResultEnabled)
    │   ├── view/
    │   │   ├── game_screen.dart              PopScope + shake/burst + tutorial popup + ad sync
    │   │   └── widgets/
    │   │       ├── game_top_bar.dart         X | hearts | (centered SCORE+streak chip) | skip(N)
    │   │       ├── game_timer_panel.dart     hint chip | timer | hearts + full-width slider
    │   │       ├── game_target_display.dart  difficulty badge + animated target
    │   │       ├── game_expression_view.dart hint banner (inkBlue) + ifade kutusu
    │   │       └── game_keypad.dart          3 sıra (parens/op/sayı). Submit YOK (auto-submit)
    │   └── viewmodel/game_view_model.dart    Notifier autoDispose: streak escalation,
    │                                          pauseTimer/resumeTimer (tutorial + reklam için)
    └── result/view/result_screen.dart        PopScope → /menu
    └── result/                        ← bottom nav DIŞI (push)
        └── view/result_screen.dart    ConsumerWidget, lastGameResultProvider'dan okur
```

`l10n.yaml` (kök): `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, `output-class: AppLocalizations`, `output-dir: lib/l10n/generated`. Yeni string ekleyince `flutter gen-l10n` koş.

---

## 6. Riverpod 3.x Kalıpları

> Riverpod 3'te `AutoDisposeNotifier` SINIFI YOK. Class her zaman `extends Notifier<T>`. AutoDispose sadece provider builder'dan gelir.

### Basit state (Notifier)
```dart
class MyNotifier extends Notifier<MyState> {
  @override
  MyState build() => const MyState();

  void update(...) => state = state.copyWith(...);
}

final myProvider = NotifierProvider<MyNotifier, MyState>(MyNotifier.new);
```

### Auto-dispose (her ekran açılışında sıfır)
```dart
final gameVmProvider =
  NotifierProvider.autoDispose<GameViewModel, GameStateModel>(GameViewModel.new);
```

### Read/watch
```dart
class MyScreen extends ConsumerWidget {
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myProvider);              // rebuild on change
    final vm = ref.read(myProvider.notifier);         // method call only

    ref.listen(myProvider, (prev, next) {             // side effect
      if (next.isDone) context.go('/done');
    });
  }
}
```

### `StateProvider` artık legacy
Riverpod 3'te `StateProvider` `package:flutter_riverpod/legacy.dart` altında. Yeni kod **NotifierProvider** kullansın.

---

## 7. Routing (go_router)

`lib/core/router/app_router.dart` — 7 rota:

| Rota | Ekran | Yöntem |
|---|---|---|
| `/` | SplashScreen | Animasyon → username yoksa `/onboarding/username`, varsa `/menu` |
| `/onboarding/username` | UsernameScreen | İlk açılışta username toplama (3–16 char). BackToExitScope sarmalı |
| `/menu` | MainMenuScreen (shell) | Bottom nav 4 sekme. BackToExitScope sarmalı |
| `/game` | GameScreen | PopScope → exit confirm dialog (X butonu ile aynı) |
| `/result` | ResultScreen | PopScope → `/menu`. Game biter → `lastGameResultProvider`'a yaz |
| `/privacy`, `/terms`, `/about` | Legal screens | Settings'ten `context.push` |

**Sıralama / koleksiyon / ayarlar standalone rota DEĞİL** — sadece bottom nav ile erişilir. Privacy/Terms/About ise `push` ile (Settings'ten geri tuşu çalışsın diye).

---

## 7.6 Oyun Kuralları

Mekanik = klasik **24 game / Countdown numbers round**:

- **4 farklı sayı** verilir (kolay 1-10; orta-zor-usta'da 25/50/75/100 karışır). Sayılar **tekrar etmez**.
- **Hedef sayı** zorluğa göre 10-999 aralığında. Solver-garantili çözülebilir.
- Kullanıcı `+ − × ÷` ve **parantez** ile hedefe ulaşır.
- **4 sayının HEPSİ kullanılmalı** — eksik kullanım = geçersiz, otomatik değerlendirme tetiklenmez.
- Ara hesap ondalık olabilir; final sonuç tam sayı target'a eşit olmalı.

**Auto-submit (live detection)** — submit butonu YOK:
- Token değişiminde: 4 sayı kullanılmış + ifade syntax-valid ise otomatik değerlendir.
- Doğru → `_onCorrect` (advance, +score, +5s, +1 streak, koleksiyona ekle).
- Yanlış → `_onWrong` (-1 can). **Hash de-dup**: aynı yanlış token dizisi sadece 1 kez can yer; user backspace'leyip aynı şeye dönerse tekrar penalize edilmez.
- İfade temizlenmez — user backspace'leyerek hatasını düzeltir.

### Klasik Mod (per-puzzle timer)
- **Süre**: her puzzle, zorluğuna göre kendi süresi (kolay 75s, orta 120s, zor 160s, usta 220s).
- **Doğru cevap** → yeni puzzle taze (full) süre + score (`100 + streak*10 + 50`).
- **Skip** → yeni puzzle, **base zorluğun süresinin %75'i**, streak sıfır. Max 3 hak.
- **Yanlış cevap** → -1 can **+ zorluk bazlı süre cezası** (kolay -3s, orta -6s, zor -12s, usta -18s). İfade auto-clear.
- **Süre 0 → drain modu**: her 5 saniyede 1 can düşer (heavy haptic + kalp atışı pulse + kırmızı edge flash). Drain yanlış cevap sayılmaz (wrongCount artmaz).
- **Game over**: lives = 0 → /result.
- **Hint**: exampleSolution kademeli açılır (+3 karakter per tap, -50 puan) **+ canlı sonuç bonusu** — kullanıcının ifadesinin anlık değeri ekranda chip olarak görünür (hint açıldığı andan o puzzle bitene kadar).
- **Won eşiği**: `score >= difficulty.winThreshold` (kolay 500, orta 1000, zor 2000, usta 3000)

### Daily Challenge Mod
- 1 puzzle per gün, deterministik (seed = `YYYY*10000+MM*100+DD` UTC)
- 3 can, **timer YOK**; hint var, skip yok
- Çözüldüğünde → `markSolved` + game ends (lives=0 trick) → /result
- Aynı gün tekrar girilemez (`isSolvedToday` ile menü butonu disabled)
- `dailyChallengeProvider`: persistent, `lastSolvedCode`/`lastAttemptedCode` tutar.

### Review Mod (kaybedilen puzzle'ı tek başına çözme)
- Game over (lost) sonrası ResultScreen'de **"bu soruyu çöz"** butonu görünür.
- `lastFailedPuzzleProvider` (in-memory) son aktif puzzle'ı tutar; review'a geçişte buradan okur.
- Timer YOK, can düşmez (yanlış cevap = sadece ifade temizlenir), skip yok, skor takibi yok.
- Hint ücretsiz; canlı sonuç hep açık (review modu).
- Doğru cevap → success popup → /menu. Çözüldükten sonra `lastFailedPuzzle` temizlenir.
- `GameMode.review` üzerinden çalışır; aynı `/game` rotasını kullanır, mode'a göre VM ayarlanır.

### Animasyonlar
- **Wrong shake**: GameScreen Transform.translate sin pulse (~700ms) — wrongCount delta'da tetiklenir
- **Correct burst**: TargetDisplay scale-pulse (1.0 → 1.20 → 1.0, ~900ms) — correctCount delta'da
- **Heartbeat pulse**: lives delta'da (yanlış cevap veya drain) tüm layout subtle scale 1.03 + kırmızı edge glow (~600ms)
- **Drain blink**: timer alanında "süre bitti! can düşüyor..." opaklık 0.55↔1.0 yanıp söner (~1.6s döngü)
- **Live result chip**: hint açıkken expression box'ın altında AnimatedSwitcher size+fade ile değer değişimi
- **X exit**: SketchPopup confirm dialog ("oyundan çık? — devam et / çık")

### Persistence (shared_preferences)
- `high_score_classic` — en yüksek klasik skor (cloud'a da yansır)
- `best_streak_v1` — lifetime bestStreak; offline→online retry'da cloud'u 0 ile ezmemek için lokal kopya
- `collection_v1` — JSON list of solved puzzles (CollectionEntry)
- `has_played` — legacy lock control (artık skor eşiğine çevrildi)
- `daily_last_solved_at_v2`, `daily_last_attempted_date` — daily challenge state
- `last_game_result_v1` — JSON; menü "son oyunun" kartı için
- `username_v1` — kullanıcı adı (Firestore ile sync)
- `tutorial_shown_v1` — game tutorial bir kez gösterildi mi
- `interactive_tutorial_done_v1` — TutorialScreen tamamlandı mı
- `link_banner_dismissed_v1`, `link_highscore_prompt_shown_v1` — anonim user hesap bağla nudge'larının bir kez gösterildiğini işaretler
- `notification_prompt_shown_v1` — tutorial sonrası bildirim soft-prompt gösterildi mi
- `notifications_enabled_v1`, `notification_hour_v1`, `notification_minute_v1` — bildirim ayarları
- `settings_sound_v1`, `settings_haptic_v1`, `settings_music_volume_v1`, `settings_base_difficulty_v1` — kullanıcı ayarları
- `premium_no_ads_v1` — IAP "remove ads" satın alımdan sonra true (lifetime, persistent)

**Lokal anahtarların yaşam döngüsü** (AccountService):
- **user-bound** (link / conflict-replace / hesap silme'de temizlenir): `username_v1`, `high_score_classic`, `best_streak_v1`, `collection_v1`, `daily_*`, `last_game_result_v1`, `has_played`, `tutorial_*`, `link_*`, `last_played_at_v1`
- **device-bound** (sadece hesap silme'de temizlenir): `settings_*`, `notification_*`, `premium_no_ads_v1`

### Skor bazlı kilit eşikleri (`UnlockThresholds`)
- `dailyChallenge = 500`
- `collection = 800`
- `leaderboard = 2000`

Bottom nav (koleksiyon/sıralama) ve menüdeki günün sorusu butonu high score eşiğe ulaşınca açılır. Locked durumda lock ikonu altında "{eşik} ★" hint görünür.

### Streak escalation (Hybrid difficulty)
- Kullanıcı Settings'ten `baseDifficulty` seçer (kolay/orta/zor/usta)
- `GameViewModel.effectiveDifficulty(base, streak)` — her **3 streak = +1 seviye** yukarı (cap usta)
- Yanlış olunca streak=0 → bir sonraki doğru cevapta base'a dön
- Skip → base'a anında geri
- Daily mode sabit `Difficulty.zor` (settings görmezden gelinir)
- In-game UI:
  - Hedef üstünde **"★ ORTA" badge** (rarity rengi: kolay→pencilFaded, orta→inkBlue, zor→inkGreen, usta→inkAmber)
  - Top bar score yanında **streak chip "×N"** (inkAmber, AnimatedSwitcher elastic)

---

## 7.7 Auth & Cloud Sync (Firebase)

**Anonymous auth ile başlıyoruz.** Login sıfır friction; kullanıcı oyunu açar, arka planda Firebase anonim UID alınır. Sonradan Google/Apple ile bu hesap **link**lenir (UID korunur, veriler kaybolmaz).

### Akış
1. `main()` → `Firebase.initializeApp()` + `AuthService().ensureSignedIn()` (anon)
2. Splash → username yoksa `/onboarding/username` → username `/users/{uid}` Firestore'a yazılır
3. Game over → score `/scores/{uid}` Firestore'a yazılır (transaction; sadece yeni rekorsa bestScore güncellenir)
4. Settings → "Google ile giriş" → `linkWithCredential` (anon → Google'a yükselt)

### Firestore yapısı
```
/users/{uid}     {username, updatedAt}
/scores/{uid}    {uid, username, bestScore, bestStreak, totalGames, totalCorrect, totalWrong, updatedAt}
```

### Servisler ve provider'lar
| | Görev |
|---|---|
| `AuthService` | `ensureSignedIn()` (anon), `linkCredential(allowReplace)` (Google/Apple), `deleteCurrentUser()`, `reauthenticate()` |
| `authUserProvider` | `Stream<User?>` — UI watch |
| `usernameProvider` | Lokal cache + Firestore sync; `set()` (sync) + `setSilent()` (cloud restore'da kullanılır, cloud'a yazmaz) |
| `ScoreService` | `recordScore()` transaction (game over), `recordBestScoreOnly()` (online retry; totals'a dokunmaz), `updateUsername()` (rename), `fetchScore()` (restore), `deleteScoreDoc()` (hesap silme), `topScoresStream()` |
| `scoreSyncControllerProvider.recordIfPossible()` | Game over'da çağrılır; auth+username yoksa no-op |
| `scoreSyncControllerProvider.syncBestOnly()` | Offline → online retry; sadece best score sync, totals şişirilmez |
| `topScoresStreamProvider` | Sıralama ekranı için canlı stream |
| `SocialSignInService` | Google + Apple flow; `signInWith*` link, `confirmReplaceWithCredential` conflict onayı, `reauthenticate*` recent-login (hesap silme), `clearGoogleCache` (delete sonrası) |
| `AccountService` (`accountServiceProvider`) | `deleteAccount()`, `clearUserBoundLocalData()` (link/conflict-replace), `clearAllLocalData()` (silme), `fetchCloudSnapshot()` (restore) |
| `bestStreakProvider` | Lifetime bestStreak persistent; offline retry'da cloud'u 0 ile ezmemek için |

### Önemli kurallar
- **Cloud sync fire-and-forget**: lokal yazımdan sonra await edilmez, network hangs UI'ı bloklamaz
- **Tüm Firestore call'ları try/catch ile sessiz fail**
- **Firestore Rules** (`firestore.rules`): auth zorunlu, sadece kendi UID'sine yazma+silme, username regex `[a-zA-Z0-9_]{3,16}`, score sanity caps (bestScore ≤ 1M, bestStreak ≤ 1000, totals caps)
- **Firestore persistence**: `main.dart`'ta `Settings(persistenceEnabled: true, cacheSizeBytes: UNLIMITED)` explicit set — offline yazımlar queue'lanır

### Hesap akışı (sign in / out / sil / restore)
- **Sign in (link)**: `signInWithGoogle/Apple` → linkCredential(allowReplace: false). Başarılı → `AccountService.fetchCloudSnapshot` ile lokali güncelle (snackbar "ilerlemen geri yüklendi"). Doc yok = sessiz.
- **Conflict (already-in-use)**: `CredentialConflictException` throw → UI dialog "burada kal / geç ve kaybet". "Geç" onayı → `clearUserBoundLocalData()` (yeni hesaba miras kalmasın) → `confirmReplaceWithCredential` → restore.
- **Sign out yok**: Casual oyun akışında belirsiz fayda + lokal/cloud tutarsızlık riski. Linked user farklı hesaba geçmek isterse Google/Apple butonuna basıp **başka hesap** seçebilir (conflict dialog onu yönetir).
- **Hesap silme** (KVKK/GDPR + App Store iOS 5.1.1 + Play Aug 2023 zorunluluğu):
  - `AccountService.deleteAccount()`: /scores/{uid} sil → /users/{uid} sil → `user.delete()` → `clearAllLocalData()` (settings + premium dahil) → yeni anon UID
  - Linked user'da Firebase `requires-recent-login` çıkarsa `ReauthRequiredException` → UI reauth dialog → `reauthenticate*` → tekrar `deleteAccount()`
  - Başarılı sonra `context.go('/')` → splash → onboarding (tertemiz başlangıç)
- **Cloud restore** (link sonrası): cloud'daki bestScore/bestStreak `recordIfBest` ile max alınır; username sessizce yazılır (round-trip yok)

---

## 7.8 Reklamlar & Premium (AdMob)

**Test ID'lerle çalışıyor.** Production'a geçiş tek dosya değişikliği (`AdUnitIds`).

### Reklam yerleşimi
| Tip | Tetikleyici | Sıklık | Premium'da |
|---|---|---|---|
| Interstitial | Game over → menüye | Her 3. oyun + min 90s gap | Yok |
| Rewarded (skip) | Skip hakkı 0 → chip "ads_play ▶ atla" | Kullanıcı opt-in | Yok (zaten ödenmiş) |
| Rewarded (hint) | Skor < 50 → chip "ads_play ▶ ipucu" | Kullanıcı opt-in | Yok |
| App Open | Background → foreground geçişinde | Her geçiş (loaded ise) | Yok |

### Servisler ve provider'lar
- `AdsService` — pre-load + frequency cap (alt katman)
- `AdsController` (`adsControllerProvider`) — premium kontrolü dahil facade
- `PremiumProvider` (PERSISTENT) — `isPremium` flag, IAP success listener tarafından set edilir
- `IapService` (`iapServiceProvider`) — native `in_app_purchase` paketi sarmalayıcısı: `init/queryProduct/purchase/restore` + purchase stream listener
- `_IapBridge` (main.dart) — IAP success → `premiumProvider.setPremium(true)` + Firebase `purchase` event

### Reklam UX kuralları (ZORUNLU)
- **Reklam açıkken oyun timer pause**: rewarded show öncesi `vm.pauseTimer()`, ad kapanınca `.whenComplete(() => vm.resumeTimer())`
- **Rewarded'da kullanıcı reklamı tamamlamazsa ödül verme**: `onUserEarnedReward` callback bekle
- **Reklam yüklenememişse görmezden gel** (chip kaybolur veya disable olur)
- **Premium kullanıcıya `onReward` direkt çalıştırılır**: AdsController'da bypass

### App Open lifecycle
`main.dart`'ta `_AppOpenLifecycle` (`WidgetsBindingObserver`) — `paused/hidden → resumed` geçişinde `showAppOpen()`. İlk cold-start'ta gösterMEZ (splash var).

### Native config (zaten ayarlı)
- Android: `AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID` meta-data
- iOS: `Info.plist` → `GADApplicationIdentifier`

---

## 7.9 BackToExitScope (UX standardı)

Root rotalarda (back stack boş) **"tekrar bas çıkmak için"** pattern. `lib/core/widgets/back_to_exit_scope.dart`.

Kullanım: `/menu` ve `/onboarding/username` `BackToExitScope(message: l.pressBackAgainToExit, child: ...)` ile sarmalı. Diğer rotalar gerekmiyor (push'tan pop normal çalışır).

`/game` özel: `PopScope` → `_onExitRequest()` confirm dialog (X butonu ile aynı).
`/result` özel: `PopScope` → `context.go('/menu')`.

---

## 7.5 Lokalizasyon (i18n) — ZORUNLU

7 dil destekli: **tr (default), en, es, de, fr, pt, ru**. ARB tabanlı (`flutter_localizations` + `intl`).

### Kullanım
```dart
import 'package:find_math/l10n/generated/app_localizations.dart';

@override
Widget build(BuildContext context) {
  final l = AppLocalizations.of(context);
  return Text(l.playButton);                    // "oyna" / "play" / ...
  // Placeholder'lı:
  return Text(l.bestScoreLabel('1,240'));       // "en yüksek: 1,240 ★"
}
```

### Yeni string ekleme
1. `lib/l10n/app_en.arb` (template) içine key + EN değeri + (opsiyonel) `@key` description ekle
2. Diğer 6 ARB'ye karşılık çevirileri ekle (eksik kalanlar EN'e fallback yapar)
3. **`flutter gen-l10n`** çalıştır → `lib/l10n/generated/app_localizations*.dart` yeniden üretilir
4. `AppLocalizations.of(context).newKey` ile kullan

### Privacy/Terms istisnası
`privacyPolicyTitle/Content`, `termsOfServiceTitle/Content`, `aboutTitle/Content` **sadece TR ve EN** ARB'lerinde tanımlı. Diğer 5 dil otomatik EN'e fallback yapar (kullanıcı isteği).

### Dil değiştirme
```dart
ref.read(localeProvider.notifier).set(const Locale('en'));
```

Default: `Locale('tr')`. Provider: `core/providers/locale_provider.dart`. Desteklenen liste: `supportedLocales` (aynı dosyada).

### Hardcoded TR yasağı
Yeni eklenen UI metni **asla** hardcoded TR olmaz. Önce ARB key'i ekle, sonra widget'ta kullan. Tek istisna: marka/uygulama adı (`'find math'`, `'FindMath'`) — bilerek İngilizce, çevrilmez.

### Navigation kullanımı
```dart
import 'package:go_router/go_router.dart';

context.go('/menu');         // route stack'i değiştir
context.push('/game');       // üstüne ekle (geri tuşu işler)
```

---

## 8. Responsive Sistemi (KRİTİK — değişmedi)

```dart
final r = Responsive.of(context);
final t = AppTheme.of(context);
```

### Cihaz tipleri (`DeviceType`)
- `phone` — kısa kenar < 600 dp, dikey
- `phoneLandscape` — telefon yatay
- `tablet` — kısa kenar ≥ 600 dp, dikey
- `tabletLandscape` — tablet yatay

### Boyut alma
```dart
r.value(phone: 56.0, phoneLandscape: 60.0, tablet: 80.0, tabletLandscape: 90.0)
// fallback zinciri: phoneLandscape→phone, tablet→phone, tabletLandscape→tablet→phone
// ⚠️ phone: HER ZAMAN zorunlu (required)

r.scale(28)            // baz × textScale (0.85–1.6 clamp)
r.marginX              // sol margin (phone: 36, tablet: 80)
r.pagePadding          // standart EdgeInsets
r.isPhone, r.isTablet, r.isLandscape, r.isPortrait
```

### Layout kuralı
**Telefon dikey** ve **diğerleri** için iki ayrı düzen:
```dart
return r.isPhone && r.isPortrait
    ? _phonePortrait(context, ref)   // SingleChildScrollView, tek kolon
    : _wideLayout(context, ref);     // Stack + Positioned, iki kolon
```

---

## 9. Tasarım Tokenları (değişmedi)

### Renkler — `AppTheme.of(context).palette`
`pencil`, `pencilSoft`, `pencilLight`, `pencilFaded`, `inkRed`, `inkGreen`, `inkBlue`, `inkAmber`, `paperBg`, `paperBg2`, `gridLine`, `marginRed`.

### Tipografi
`Caveat` (başlık/buton), `Kalam` (gövde), `ShadowsIntoLight` (alt başlık), `ArchitectsDaughter` (caption). `lib/core/theme/text_styles.dart` içinde sabitler.

### Sketch primitivleri
`SketchRectPainter` (buton/kutu, `doubleStroke: true` → primary), `SketchCirclePainter` (toggle/slider thumb), `SketchLinePainter` (separator), `SketchHatchPainter` (slider fill, podyum dolgusu).

### Hazır widget'lar
- `PaperPage(child, withMargin, doodles, doodleCount, expand)` — kareli arka plan + opsiyonel margin/doodle. `expand: true` (default) tam ekran (Scaffold + Stack.expand), `expand: false` content-driven (popup/kart için, child Stack'i boyutlandırır)
- `SketchButton(label, onTap, leading, width, height, fontSize, color, seed, primary, tilt)`
- `IconAsset('name', size, color)` — fallback: harf kutusu
- `SketchBottomNav(currentIndex, onTap, items)` — 4 sekme nav, sketch-styled
- `SketchPopup(title, child, seed)` — modal/seçici. Aç: `await SketchPopup.show<T>(context, title:, seed:, builder:)`. Sketch çerçeve + paper bg + close X + scale+fade animasyon, tap-outside dismiss. Dil/zorluk/onay gibi seçimler için.
- `DoodleStar(size, color)` — el çizimi yıldız

---

## 10. Yeni Feature/Ekran Şablonu

### Standalone ekran (rota üzerinden açılan)
```dart
// lib/features/myfeature/model/my_state.dart
class MyState {
  final ...;
  const MyState({...});
  MyState copyWith({...}) => MyState(...);
}

// lib/features/myfeature/viewmodel/my_view_model.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/my_state.dart';

class MyViewModel extends Notifier<MyState> {
  @override
  MyState build() => const MyState();
  void doSomething() => state = state.copyWith(...);
}

final myViewModelProvider =
    NotifierProvider<MyViewModel, MyState>(MyViewModel.new);

// lib/features/myfeature/view/my_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import '../viewmodel/my_view_model.dart';

class MyScreen extends ConsumerWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final state = ref.watch(myViewModelProvider);

    return PaperPage(
      withMargin: true,
      child: SafeArea(
        child: r.isPhone && r.isPortrait
            ? _phonePortrait(context, ref, state, t, r)
            : _wide(context, ref, state, t, r),
      ),
    );
  }

  // ...
}
```

Sonra `lib/core/router/app_router.dart`'a `GoRoute` ekle.

### Bottom nav tab'ı (shell içinde)
- Ekran kendi `PaperPage`'ini ÇİZMEZ — shell sağlar.
- Üstte geri butonu yok — bottom nav var.
- Sadece `SafeArea + Padding(EdgeInsets.fromLTRB(r.marginX + 14, 16, 24, 12)) + içerik`.
- ConsumerWidget olmalı; viewmodel'i `ref.watch(...)` ile oku.

---

## 11. Yeni Özellik Checklist

**Yapı**
- [ ] `ConsumerWidget` veya `ConsumerStatefulWidget` mı (provider gerekiyor mu)?
- [ ] go_router üzerinden navigation (`context.go(...)`) mu?
- [ ] Bottom nav tab ise `PaperPage` çizmedim mi (shell sağlıyor)?

**Görsel sistem**
- [ ] Renkleri `AppTheme.of(context).palette` üzerinden aldım mı?
- [ ] Yeni kutu/buton için `SketchRectPainter` (veya `SketchButton`)?
- [ ] Her painter'a benzersiz `seed` verdim mi?
- [ ] Material ikon yerine `IconAsset` mi?
- [ ] Tasarım sistemi widget'ını wrap etmedim mi (inline kullandım mı)?

**Responsive (zorunlu)**
- [ ] `Responsive.of(context)` ile `r` aldım mı?
- [ ] Tüm boyutlar `r.value(...)` veya `r.scale(...)` üzerinden mi (sabit pixel SIFIR)?
- [ ] `r.value(...)` çağrılarımda `phone:` hep var mı?
- [ ] Telefon dikey için ayrı düzen yazdım mı?
- [ ] 4 cihazda görsel test ettim mi (telefon dikey/yatay, tablet dikey/yatay)? Overflow var mı?

**Animasyon (zorunlu)**
- [ ] Anlamlı her durum geçişine animasyon ekledim mi (buton press, soru değişimi, doğru/yanlış, can kaybı, ekran transition)?
- [ ] Karakalem estetiğine uyumlu mu (Material ripple/hero kullanmadım)?
- [ ] Süreler tutarlı mı (etkileşim ~100ms, durum geçişi ~200–300ms, ekran ~250–400ms)?

**Haptic (zorunlu)**
- [ ] Anlamlı her dokunsal etkileşime `HapticFeedback.X()` ekledim mi?
- [ ] Doğru seviye seçtim mi (selection / light / medium / heavy / vibrate)?
- [ ] Settings `hapticEnabled` false ise erken çıkıyor mu?

**Tipografi okunabilirliği (zorunlu)**
- [ ] Tüm caption/info metni `r.scale(15)` veya üstü mü? (12-13 yasak; kompakt badge istisnası uppercase+letterSpacing ile)
- [ ] Silikleştirilmiş metin opaklığı `0.7`'nin altında değil mi? (versiyon/timestamp 0.6'ya izinli)
- [ ] Hardcoded `fontSize: N` yok mu, her şey `r.scale(...)` üzerinden mi?

**Ses (zorunlu, varsa)**
- [ ] Müzik kontrolü sadece MainMenuScreen lifecycle + `ref.listen(settingsViewModelProvider)` üzerinden mi (başka ekran müzik başlatmıyor)?
- [ ] SFX yok — yeni "button press sesi" / "correct sesi" gibi öneriler için §4.5 baş notunu oku (paket değişimi gerekir).

**Lokalizasyon (zorunlu)**
- [ ] Yeni TR/EN/diğer string'leri ARB dosyalarına ekledim mi (hardcoded yok)?
- [ ] `flutter gen-l10n` çalıştırdım mı?
- [ ] `AppLocalizations.of(context).keyName` ile kullandım mı?
- [ ] Diğer dillerde de en azından temel anlamı verecek çeviri var mı?

---

## 12. Mevcut Ekran Durumu (2026-05-03 — Auth + Ads dahil)

| Ekran | Durum | Notlar |
|---|---|---|
| SplashScreen | ✅ | Animasyon → username yoksa `/onboarding/username`, varsa `/menu` |
| UsernameScreen (`/onboarding/username`) | ✅ | İlk açılışta username toplama, regex doğrulama, BackToExitScope |
| MainMenuScreen | ✅ Shell | 4 tab + SketchBottomNav, BackToExitScope, koleksiyon/sıralama skor eşiğine kadar kilitli |
| MenuTab (tab 0) | ✅ TAM | Logo + Daily button (3-state) + Oyna + son skor kartı; lokalize |
| CollectionScreen (tab 1) | ✅ TAM | Rarity-coded card grid + filter chips + detail popup; persistent JSON |
| LeaderboardScreen (tab 2) | ✅ TAM | Firestore stream (`/scores`); 3 podyum + liste; empty state; loading state |
| SettingsScreen (tab 3) | ✅ TAM | Dil (7) + tema toggle + ses + müzik volume + titreşim + zorluk seçici + hesap (Google/Apple) + premium (gerçek IAP) + hakkında |
| PrivacyPolicyScreen | ✅ | TR + EN içerik (KVKK uyumlu, Firebase/AdMob/Firestore disclosure); diğer 5 dil EN fallback |
| TermsOfServiceScreen | ✅ | TR + EN içerik (TR hukuku, hesap kuralları, reklam); fallback EN |
| AboutScreen | ✅ | TR + EN içerik; fallback EN |
| GameScreen | ✅ TAM (Klasik + Daily) | Auto-submit, shake/burst + edge glow, PopScope confirm, persistent state, hybrid difficulty (settings + streak escalation), tutorial popup, rewarded skip/hint, timer pause-on-ad |
| ResultScreen | ✅ | `lastGameResultProvider` (persistent), PopScope→`/menu`, lokalize |

---

## 13. Bilinen Sınırlar

- **Offline destek**: oyun mekaniği, daily seed, koleksiyon, ayarlar, müzik tamamen lokal. Cloud sync `fire-and-forget` (Firestore yazımı UI'ı bloklamaz). Kullanıcı offline'da rekorunu kırarsa, `_OnlineSyncListener` (main.dart) connectivity stream'i izler; offline → online geçişinde otomatik `recordIfPossible(highScore)` tetikler. Leaderboard ekranı offline'da `_LeaderboardOfflineState` (kilit ikonu + "çevrimdışısın") gösterir.
- **IAP**: native `in_app_purchase` paketi ile lifetime "remove ads" entegrasyonu **mevcut**. Product ID `IapService.productId` sabiti — store'da farklı ID kullanılırsa burası güncellenmeli. Manuel store kurulum adımları `IAP_SETUP.md`'de (proje kök).
- IAP receipt verification client-side (server yok) — tek non-consumable için risk düşük; subscription/consumable eklenirse backend gerek.
- Reklam ID'leri test ID — production için `AdUnitIds`'i tek seferde değiştir.
- App Open ad cold-start'ta gösterMEZ (splash zaten var); sadece background→foreground geçişinde.
- Apple Sign-In sadece iOS/macOS'te (`Platform.isIOS || Platform.isMacOS`). Android'de buton hide.
- Leaderboard limit 50 — pagination yok (gerekirse `topScoresStream(limit: N)`).
- Cloud sync **fire-and-forget** — network hatasında lokal yazım korunur ama UI bildirim göstermez.
- Username uniqueness garantisi yok — regex doğrulama var ama collision check yok (rules üzerinde de yok).
- 24+ info-level lint (`withOpacity` deprecation vb.); ileride toplu temizlik.
- Game tutorial sadece bir kere gösterilir (`tutorial_shown_v1`); reset için Settings'e seçenek yok.
- **Koleksiyon cloud'a sync edilmez** (bilinçli karar 2026-05). Decoratif data — ana progress (highScore/bestStreak/leaderboard) zaten cloud'da. Heavy user 5000+ puzzle'da 1 MB doc limitine yaklaşırdı → subcollection refactor gerekirdi → ROI düşük. Yeni cihazda koleksiyon sıfırlanır; kullanıcı şikayetleri gelirse v2.0'da hibrit "count-only" sync (count cloud, entries lokal) düşünülür.
- **Daily challenge state cloud'a sync edilmez** — `lastSolvedAt` sadece lokal. Yeni cihazda aynı daily tekrar oynanabilir. Bilinçli — kullanıcı genelde tek cihaz kullanır, multi-device exploit küçük.
- **Premium IAP flag cloud'a sync edilmez** — store'un kendi restore mekanizması yeni cihazda `_IapBridge.onPurchased` tetikler. Restore butonu settings'te zaten mevcut.

---

## 14. Komutlar

```bash
flutter pub get
flutter analyze
flutter test
flutter run                                # bağlı cihaz
flutter run -d "iPhone 15"                 # iOS sim
flutter run -d "Pixel 7"                   # Android emu
flutter run -d "iPad Pro (11-inch)"        # tablet
```

UI değişikliği sonrası **en az 4 cihazda** görsel doğrulama.

---

## 15. Yanıt Üslubu

- Türkçe konuş.
- Tasarım sistemini bozacak bir şey istenirse uyar ve alternatif öner — sessizce uygulama.
- Yeni ekran/özellik öncesi §11 checklist'i içinden geç.
- Riverpod 3 kalıplarını §6'daki gibi kullan; **`AutoDisposeNotifier` sınıfı yok**, sadece `NotifierProvider.autoDispose(...)` builder var.
- `r.value(...)`'ye `phone:` ekleyerek başla — yoksa derlenmez.
