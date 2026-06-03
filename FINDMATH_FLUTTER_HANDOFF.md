# FindMath — Flutter Handoff (Claude Code için)

> Bu dosya, projeye yeni katılan AI veya geliştirici için **kuralları ve sınırları** belirler.
> Tasarım sistemi sabit. Responsive yapı sabit. Yeni özellik eklerken bu kurallara uy.

---

## 1. Proje Nedir?

**FindMath** — kareli kağıt + karakalem estetiğinde kafadan hesap oyunu.
Hem **telefon** (iOS/Android, dikey + yatay) hem **tablet** (dikey + yatay) için tek kod tabanı.

---

## 2. Asla Yapma (Hard Rules)

1. **Tasarım dilini değiştirme.** Tüm UI elemanları `SketchRectPainter`, `SketchCirclePainter`, `SketchLinePainter`, `SketchHatchPainter` ile çizilir. Material `Container`, `ElevatedButton`, `Card`, `Border`, `BoxDecoration` (background dışında) **kullanma**.
2. **Material/Cupertino ikon kullanma.** İkon istersen `IconAsset('isim')` ile PNG yükle. PNG yoksa kullanıcıya hangi isimle ekleyeceğini söyle.
3. **Sabit pixel boyutu yazma.** Tüm boyutlar `Responsive.of(context)` üzerinden gelmeli — `r.value(phone: X, tablet: Y)` veya `r.scale(N)`.
4. **`SystemChrome.setPreferredOrientations` çağırma.** Yatay zorlama yok. Kullanıcı cihazını çevirebilir.
5. **Yeni font ekleme.** Sadece bu 4 font: `Caveat`, `Kalam`, `ShadowsIntoLight`, `ArchitectsDaughter`.
6. **Yeni renk uydurma.** Sadece `FindMathTheme.of(context).palette` üzerinden renk al.
7. **Doğrudan `Image.asset` veya `Icon()` kullanma** — `IconAsset` widget'ı zaten fallback içeriyor.

---

## 3. Tasarım Sistemi (Sabit Tokenlar)

### Renkler (`lib/theme/colors.dart`)
İki tema var: `FindMathPalette.light` (kağıt) ve `FindMathPalette.dark` (kara tahta).
Asla `Colors.red`, `Color(0xFF...)` doğrudan yazma.

```dart
final t = FindMathTheme.of(context);
t.palette.pencil        // ana metin/çizim rengi
t.palette.pencilFaded   // %45 opaklıklı
t.palette.inkRed        // hata, can ikonu
t.palette.inkGreen      // doğru cevap, başarı
t.palette.inkBlue       // odaklı durum, ipucu
t.palette.inkAmber      // yıldız, kupa
t.palette.paperBg       // arka plan
t.palette.gridLine      // kareli kağıt çizgisi
t.palette.marginRed     // sol kenar margin çizgisi
```

### Tipografi
- **Caveat** (Bold) — başlıklar, skor, butonlar
- **Kalam** — gövde metni
- **ShadowsIntoLight** — alt başlıklar, küçük etiketler
- **ArchitectsDaughter** — caption, ufak label

```dart
TextStyle(fontFamily: 'Caveat', fontWeight: FontWeight.w700, fontSize: 32)
```

### Sketch primitivleri (`lib/widgets/sketch_painters.dart`)

| Painter | Ne için |
|---|---|
| `SketchRectPainter` | Buton, kutu, kart, çerçeve |
| `SketchCirclePainter` | Toggle thumb, slider thumb, avatar |
| `SketchLinePainter` | Alt çizili, separator |
| `SketchHatchPainter` | Tarama dolgu (slider fill, podyum) |

**Her painter'a benzersiz `seed` ver.** Aynı seed = aynı titrek hat. Aynı ekrandaki kardeş öğelere farklı seed!

---

## 4. Responsive Sistemi (KRİTİK)

`lib/theme/responsive.dart` — her ekranda **ilk satırda** çağır:

```dart
@override
Widget build(BuildContext context) {
  final r = Responsive.of(context);
  // ...
}
```

### Cihaz tipleri
- `DeviceType.phone` — kısa kenar < 600 dp, dikey
- `DeviceType.phoneLandscape` — telefon yatay
- `DeviceType.tablet` — kısa kenar ≥ 600 dp, dikey
- `DeviceType.tabletLandscape` — tablet yatay

### Boyut alma yolları (DOĞRU YOL)

```dart
// 1) Cihaza göre değer seç
final size = r.value(
  phone: 56.0,
  phoneLandscape: 60.0,   // opsiyonel — boş ise phone değeri
  tablet: 80.0,            // opsiyonel — boş ise phone değeri
  tabletLandscape: 90.0,   // opsiyonel — boş ise tablet değeri
);

// 2) Tek baz değer + ölçek
final fontSize = r.scale(28);  // telefon dikeyde 28, tablette ~42

// 3) Hazır yardımcılar
r.marginX        // sol kenar margin (telefon: 36, tablet: 80)
r.pagePadding    // standart EdgeInsets
r.isPhone, r.isTablet, r.isLandscape, r.isPortrait
```

### YANLIŞ YOL (yapma)
```dart
// ❌ Sabit pixel
SizedBox(width: 300, height: 80, ...)

// ❌ MediaQuery doğrudan
final w = MediaQuery.of(context).size.width;

// ✅ Doğrusu
SizedBox(
  width: r.value(phone: 220.0, tablet: 300.0),
  height: r.value(phone: 64.0, tablet: 80.0),
)
```

### Layout kuralı
**Telefon dikey** ve **diğerleri** için ayrı düzen yaz. Örnek (`main_menu_screen.dart`'a bak):

```dart
@override
Widget build(BuildContext context) {
  final r = Responsive.of(context);
  return PaperPage(
    child: r.isPhone && r.isPortrait
      ? _phonePortraitLayout(context)   // tek kolon, scroll'lu
      : _wideLayout(context),            // iki kolon, Stack
  );
}
```

Telefon dikeyde:
- `SingleChildScrollView` ile sar (içerik sığmazsa kayar)
- Tek kolon, dikey akış
- Butonlar daha küçük (`width: 240–260`)
- Sol margin 36 dp

Tablet/yatay'da:
- `Stack` + `Positioned` ile özgür yerleşim
- Çift kolon kullan
- Sol margin 80 dp

---

## 5. Klasör Yapısı

```
lib/
├── main.dart
├── theme/
│   ├── colors.dart          ← FindMathTheme, palette tokenları
│   ├── responsive.dart       ← Responsive helper (DOKUNMA)
│   └── text_styles.dart
├── widgets/
│   ├── sketch_painters.dart  ← 4 primitive painter (DOKUNMA)
│   ├── sketch_button.dart
│   ├── paper_page.dart       ← Kareli kağıt arka plan
│   ├── icon_asset.dart       ← PNG yükleyici + fallback
│   └── doodle.dart
├── screens/
│   ├── splash_screen.dart
│   ├── main_menu_screen.dart
│   ├── gameplay_screen.dart
│   ├── result_screen.dart
│   ├── leaderboard_screen.dart
│   └── settings_screen.dart
└── game/
    ├── difficulty.dart
    ├── question_generator.dart
    └── game_state.dart       ← ChangeNotifier
```

### Yeni ekran ekleme şablonu
```dart
import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/responsive.dart';
import '../widgets/paper_page.dart';

class YeniScreen extends StatelessWidget {
  const YeniScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = FindMathTheme.of(context);
    final r = Responsive.of(context);
    return PaperPage(withMargin: true, child: SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(r.marginX + 14, 16, 16, 16),
        // r.isPhone && r.isPortrait için ayrı düzen yazmayı unutma!
        child: ...,
      ),
    ));
  }
}
```

`main.dart` içindeki `_Screen` enum'una yeni ekranı ekle ve `switch` case'ine bağla.

---

## 6. Asset Dependency

### Fontlar (assets/fonts/)
Eksikse Google Fonts'tan indirilecek:
- Caveat-Regular.ttf, Caveat-Bold.ttf
- Kalam-Light.ttf, Kalam-Regular.ttf, Kalam-Bold.ttf
- ShadowsIntoLight-Regular.ttf
- ArchitectsDaughter-Regular.ttf

### İkonlar (assets/icons/)
Hepsi 128×128 PNG, transparan, ince siyah çizgi:
`home, settings, trophy, pause, play, heart, heart_filled, star, star_filled, clock, close, check, volume, volume_muted, pencil`

İkon eksikse `IconAsset` zaten fallback gösterir — projeyi kırmaz.

Kaynak: https://www.svgrepo.com/collection/hand-drawn-icons/

---

## 7. Yeni Özellik Eklerken Checklist

- [ ] `Responsive.of(context)` ile `r` aldım mı?
- [ ] Tüm boyutlar `r.value(...)` veya `r.scale(...)` üzerinden mi?
- [ ] Telefon dikey için ayrı düzen yazdım mı (gerekiyorsa)?
- [ ] `SafeArea` kullandım mı (status bar / notch için)?
- [ ] Yeni renk yerine `palette` üzerinden mi aldım?
- [ ] Yeni kutu/buton için `SketchRectPainter` kullandım mı?
- [ ] Her painter'a benzersiz `seed` verdim mi?
- [ ] Material ikon yerine `IconAsset` kullandım mı?
- [ ] Telefon dikey / yatay / tablet dikey / yatay 4 cihazda test ettim mi?

---

## 8. Sık Yapılacak Görevler

### "Pause modali ekle"
Yeni dosya: `lib/widgets/pause_dialog.dart`. `Dialog` widget'ı kullan, içine `CustomPaint(painter: SketchRectPainter(...))` ile karakalem çerçeve. İçeride `SketchButton` ile "devam et" / "menüye dön" / "yeniden başla". Boyutları `r.value(phone: ..., tablet: ...)`.

### "Skor kalıcı olsun"
`shared_preferences` ekle. `lib/game/score_storage.dart` yaz. `GameState` içinde `submit()` sonrası kaydet. Tasarımda değişiklik yok.

### "Ses efektleri"
`audioplayers` ekle. `lib/services/sound_service.dart`. Settings'teki slider'lar zaten var, oradan oku.

### "Yeni dil ekle"
`lib/l10n/` altında string dosyaları. Tüm hardcoded Türkçe metinleri `S.of(context).oyna` gibi çevir.
- Eklenecek diller 6 7 farklı dil seçeneği olsun

---

## 9. Bilinen Sınırlar

- Skorlar şimdilik in-memory; uygulama kapanınca sıfırlanır.
- Leaderboard'daki oyuncular dummy data.
- Tutorial / onboarding henüz yok.
- Pause özelliği şu an sadece menüye dönüyor — modal değil.

---

## 10. Test Komutları

```bash
flutter pub get
flutter run                                       # bağlı cihaz
flutter run -d "iPhone 15"                        # iOS simulator
flutter run -d "Pixel 7"                          # Android emulator
flutter run -d "iPad Pro (11-inch)"               # tablet
```

Her PR'da en az bu 4 cihazda görsel olarak doğrula.
