# FindMath — Flutter Projesi

Kareli kağıt + karakalem estetiğinde kafadan hesap oyunu.

## Kurulum

### 1. Yeni Flutter projesi oluştur

```bash
flutter create FindMath
cd FindMath
```

### 2. Bu klasördeki tüm dosyaları kopyala

`flutter_project/` içindeki her şeyi (pubspec.yaml, lib/, assets/) projenin köküne kopyala. Mevcut `lib/main.dart`'ı üzerine yaz.

### 3. Fontları indir

[Google Fonts](https://fonts.google.com) üzerinden şu fontları indir ve `assets/fonts/` klasörüne koy:

- **Caveat** → `Caveat-Regular.ttf`, `Caveat-Bold.ttf`
- **Kalam** → `Kalam-Light.ttf`, `Kalam-Regular.ttf`, `Kalam-Bold.ttf`
- **Shadows Into Light** → `ShadowsIntoLight-Regular.ttf`
- **Architects Daughter** → `ArchitectsDaughter-Regular.ttf`

Hızlı linkler:
- https://fonts.google.com/specimen/Caveat
- https://fonts.google.com/specimen/Kalam
- https://fonts.google.com/specimen/Shadows+Into+Light
- https://fonts.google.com/specimen/Architects+Daughter

### 4. İkonları ekle

`assets/icons/` klasörüne aşağıdaki PNG'leri koy (128×128, transparent bg, siyah ince çizgi):

| Dosya | Kullanım |
|---|---|
| `home.png` | Ana menü/geri |
| `settings.png` | Ayarlar (dişli) |
| `trophy.png` | Skor tablosu |
| `pause.png` | Duraklat |
| `play.png` | Oynat |
| `heart.png`, `heart_filled.png` | Canlar |
| `star.png`, `star_filled.png` | Yıldız |
| `clock.png` | Saat |
| `close.png` | Kapat |
| `check.png` | Onay |
| `volume.png`, `volume_muted.png` | Ses |
| `pencil.png` | Kalem |

**İkon kaynak önerileri:**
- https://www.svgrepo.com/collection/hand-drawn-icons/ (ücretsiz)
- https://www.flaticon.com/free-icons/hand-drawn (atıf gerekli)

İkonlar yoksa uygulama yine çalışır (placeholder gösterir).

### 5. Çalıştır

```bash
flutter pub get
flutter run
```

## Mimari

```
lib/
├── main.dart                       Uygulama giriş + tema state
├── theme/
│   ├── colors.dart                 Renk tokenları
│   └── text_styles.dart            Tipografi
├── widgets/
│   ├── sketch_rect.dart            Karakalem dikdörtgen painter
│   ├── sketch_circle.dart          Karakalem daire
│   ├── sketch_line.dart            Dalgalı altı çizili
│   ├── sketch_hatch.dart           Tarama dolgusu
│   ├── sketch_button.dart          Karakalem buton
│   ├── paper_page.dart             Kareli kağıt arka planı
│   ├── doodle.dart                 Yıldız, ok, swirl
│   └── icon_asset.dart             PNG ikon yardımcısı
├── screens/
│   ├── splash_screen.dart
│   ├── main_menu_screen.dart
│   ├── gameplay_screen.dart
│   ├── result_screen.dart
│   ├── leaderboard_screen.dart
│   └── settings_screen.dart
└── game/
    ├── question_generator.dart
    ├── difficulty.dart
    └── game_state.dart
```

## Responsive

Uygulama hem **telefon** (iOS/Android — dikey + yatay) hem **tablet** (dikey + yatay) için tek kod tabanından çalışır.

- `lib/theme/responsive.dart` — `Responsive.of(context)` ile cihaz tipi (`phone`, `phoneLandscape`, `tablet`, `tabletLandscape`) ve ölçek faktörü
- Her ekran `r.value(phone: ..., tablet: ...)` ve `r.scale(N)` ile boyutlandırılmış
- Ana menü telefon dikeyde tek kolonlu kart, tablet/yataylarda iki kolonlu
- Ayarlar telefon dikeyde 1, telefon yatay + tablette 2 sütunlu grid
- Yatay zorlama yok — kullanıcı cihazını çevirebilir

Test için emülatörler:
```bash
flutter emulators --launch Pixel_7_API_34       # telefon
flutter emulators --launch iPad_Pro_API_17      # tablet
```
