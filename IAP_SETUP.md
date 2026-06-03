# FindMath — IAP Manuel Kurulum Rehberi

> Native `in_app_purchase` paketi ile **lifetime "remove ads"** IAP kurulum adımları.
> Bu rehber **sıfırdan başlar** — eksiksiz takip et. Tahmini süre: **2-4 saat** (Apple/Google onayları beklenirken paralel iş yapılabilir).

---

## 0. Genel bilgi

- **IAP tipi**: Non-consumable (iOS) / Managed product, one-time (Android)
- **Product ID**: tek bir ID, iki store'da da aynı kullanılacak. Bu dosyada `com.findmath.findmath.removeads` olarak referans edildi — kendi reverse-domain'inle değiştir (aşağıda **Bölüm 1.A** ve **Bölüm 2.B**'de yerler işaretli).
- **Fiyat**: lifetime, sen belirleyeceksin (tipik: $2.99 / $4.99 / $9.99). Türkiye için ₺ otomatik dönüştürülür.
- **Davranış**: tek satın alım → `premiumProvider` true → `AdsController.maybeShow*()` tüm reklamları bypass eder.
- **Restore**: kullanıcı yeni telefonda → "geri yükle" → satın alım taşınır. Apple/Google bu özelliği zorunlu kılar.

---

## 1. Apple App Store Connect

### 1.A — Ön koşullar

- [ ] **Apple Developer Program üyeliği** ($99/yıl). Yoksa: https://developer.apple.com/programs/
- [ ] **App'in App Store Connect'te kayıtlı olması** (TestFlight'tan en az bir build atılmış olmalı).
- [ ] **Bundle ID** Apple Developer portal'da kayıtlı (`Identifiers` > `App IDs` > `+`). Örn: `com.findmath.findmath`.

### 1.B — Sözleşme, vergi, banka (KRİTİK)

App Store Connect → **Agreements, Tax, and Banking**. **Bu adım yapılmamışsa IAP hiç çalışmaz** — products "Waiting for Review"da takılır.

- [ ] **Paid Apps Agreement** kabul edildi
- [ ] **Banking** bilgisi girildi (Türkiye için TL hesabı uygun)
- [ ] **Tax forms**: W-8BEN (Türkiye için en yaygın) doldur
- [ ] Tüm satırlar yeşil onay almalı, "Active" durumda

### 1.C — IAP Product oluştur

App Store Connect → **My Apps** → FindMath → **In-App Purchases** → **`+`**

- [ ] **Type**: Non-Consumable
- [ ] **Reference Name** (internal, kullanıcı görmez): `Remove Ads`
- [ ] **Product ID**: `com.findmath.findmath.removeads` *(kendi bundle ID'ne göre güncelle, ama kodda da aynısı kullanılacak)*
- [ ] **Cleared for Sale**: ON
- [ ] **Price Schedule**: Tier seç (örn. Tier 3 = $2.99, Tier 5 = $4.99). Türkiye için TL eş değerini App Store Connect otomatik gösterir.
- [ ] **Localizations** (en az bu ikisi):
  - **English (U.S.)**: Display Name `Remove Ads` · Description `One-time purchase. Removes all ads forever.`
  - **Turkish**: Display Name `Reklamları Kaldır` · Description `Tek seferlik satın alım. Tüm reklamları sonsuza kadar kaldırır.`
- [ ] **Review Information**:
  - **Screenshot** (1024×1024 veya benzer): Settings ekranındaki "Reklamları Kaldır" butonunun ekran görüntüsü
  - **Review Notes**: "Non-consumable. Removes all in-app advertising. Tested with sandbox accounts."

Kaydet → durum **"Ready to Submit"** olacak. App ile birlikte review'a gider; ayrı review yoktur.

### 1.D — Sandbox Tester

App Store Connect → **Users and Access** → **Sandbox** → **Testers** → **`+`**

- [ ] Yeni Apple ID oluştur (gerçek olmayan, test only — örn. `find.math.test+1@yourdomain.com`)
- [ ] First/Last name, password, secret questions, dummy address
- [ ] **Country/Region**: Türkiye (TL ile test için)
- [ ] **App Store**: Türkiye

**Cihazda test için**:
- [ ] iPhone'da **Settings** → **App Store** → mevcut Apple ID'den **Sign Out** (yalnızca App Store'dan, iCloud'dan değil)
- [ ] Test build'i (TestFlight veya Xcode dev) çalıştır → satın alım denediğinde sandbox account ile sign-in iste, oluşturduğun sandbox testeri kullan

### 1.E — Xcode capability

Xcode → `ios/Runner.xcworkspace` aç → Runner target → **Signing & Capabilities** → **`+ Capability`** → **In-App Purchase**.

Bu adım otomatik olarak entitlement ekler. Adım atlanırsa satın alım dialog'u hiç açılmaz.

---

## 2. Google Play Console

### 2.A — Ön koşullar

- [ ] **Google Play Developer hesabı** ($25 one-time). Yoksa: https://play.google.com/console
- [ ] **App listing** oluşturulmuş (Internal testing track yeterli, production'a yükseltmek zorunda değilsin).
- [ ] **Signed AAB upload** edilmiş (en az bir track'te) — IAP product oluşturmak için zorunlu.
- [ ] **Application ID** kayıtlı: `com.findmath.findmath` (Bundle ID ile aynı)

### 2.B — Merchant Center

Play Console → **Setup** → **Payments profile** → "Set up payments profile"

- [ ] **Banking**: Türkiye TL hesabı
- [ ] **Tax info**: Türkiye için doğru form
- [ ] **Verification**: Google 1-3 iş günü içinde onaylar (banka belgesi isteyebilir). **Bu adım tamamlanmadan IAP satılamaz** — products görünür ama "purchase failed" hatası verir.

### 2.C — In-App Product oluştur

Play Console → FindMath → **Monetize** → **Products** → **In-app products** → **Create product**

- [ ] **Product ID**: `com.findmath.findmath.removeads` *(iOS ile aynı tutulması zorunlu değil ama tutarlılık iyi — kodda tek sabit kullanılacak)*
- [ ] **Name**: `Remove Ads`
- [ ] **Description**: `One-time purchase. Removes all ads forever.`
- [ ] **Pricing**: Tier seç (iOS Tier 3 ile aynı yap, Türkiye TL eş değeri otomatik gelir)
- [ ] **Status**: Active

Kaydet → durum **"Active"** olacak. Google review yok.

### 2.D — License testers (test için kritik)

Play Console → **Setup** → **License testing** → "Add tester emails"

- [ ] Test cihazına sign-in yapacağın **Google account email**'leri ekle (kendi gmail'in olabilir)
- [ ] **License test response**: `LICENSED` (test purchase ücretsiz olur)

Bu adım atlanırsa cihazda gerçek satın alım denenir → kart bilgisi ister.

### 2.E — Test track

Play Console → **Testing** → **Internal testing** → "Create new release"

- [ ] Signed AAB upload
- [ ] Tester listesi: license testers ile aynı email'ler
- [ ] **Release** → "Save" → "Review release" → "Start rollout to internal testing"

Test cihazına link gelir, yükle → IAP test edilebilir.

### 2.F — Native config (AndroidManifest.xml)

`android/app/src/main/AndroidManifest.xml` içinde, `<application>` etiketinden **önce**:

```xml
<uses-permission android:name="com.android.vending.BILLING" />
```

`in_app_purchase` paketi v3.2+ otomatik ekler ama el ile kontrol et — yoksa ekle.

---

## 3. Flutter projesinde yapılacaklar (BENİM kısmım)

Aşağıdakiler bu PR'da yapıldı / yapılacak — sen sadece bilgi olarak oku:

- [x] `pubspec.yaml`: `in_app_purchase: ^3.2.0`
- [x] `lib/services/iap_service.dart`: query / purchase / restore / listen
- [x] `lib/core/providers/premium_provider.dart`: satın alım event'inde otomatik `markPurchased`
- [x] `main.dart`: IapService init + provider override
- [x] `lib/features/settings/view/settings_screen.dart`: Premium section gerçek butonlar
- [x] `lib/services/analytics_service.dart`: `purchase` event
- [x] L10n (7 dil): satın al / geri yükle / aktif / hata metinleri

**Product ID kontrolü**: `IapService.productId` sabiti store'larda oluşturduğun ID ile eşleşmeli. Aşağıdaki yer sabit:

```dart
// lib/services/iap_service.dart
static const productId = 'com.findmath.findmath.removeads';
```

Bundle ID'nin farklıysa bu satırı değiştir.

---

## 4. Test prosedürü

### iOS sandbox

1. iPhone Settings → App Store → Sign Out (sadece store'dan)
2. TestFlight build aç → Settings → "Reklamları Kaldır" → tap
3. Apple sandbox sign-in pop-up gelir → 1.D'deki sandbox testeri ile sign-in
4. "Buy" tap → "Sandbox Environment" yazısı görünmeli
5. Onay → app'te premium aktif olmalı, reklamlar kaybolmalı
6. App'i sil ve yeniden yükle → "Geri Yükle" → premium tekrar aktif olmalı

### Android internal test

1. Cihazda 2.D'deki license tester email'iyle Google account aktif olmalı
2. Internal testing link'inden app'i yükle (Play Store'dan değil)
3. Settings → "Reklamları Kaldır" → tap
4. Google Play purchase dialog → "Test card, always approves" görünmeli (license tester olduğun için)
5. Onay → premium aktif
6. App'i sil ve yeniden yükle → "Geri Yükle" → premium aktif

### Yaygın hatalar

| Hata | Sebep | Çözüm |
|---|---|---|
| iOS: "Cannot connect to iTunes Store" | Sandbox account sign-in yapılmadı | Settings → App Store sign-out, satın alımda sandbox ile sign-in |
| iOS: Product not found | "Cleared for Sale" off, ya da banking yapılmadı | 1.B ve 1.C kontrol |
| Android: "DEVELOPER_ERROR" | Tester değil veya AAB signed değil | 2.D + signed release |
| Android: Item bulunamadı | Internal test track'te değil, ya da merchant verify olmadı | 2.B + 2.E |
| Restore boş döner | Daha önce satın alım yok | Önce sandbox/test purchase yap |

---

## 5. Production'a geçiş

Bu rehberdeki tüm adımlar tamamlandığında:

- [ ] iOS: App Store Connect → app submit (IAP otomatik birlikte review'a gider)
- [ ] Android: Internal → Closed → Production track'e yükselt (her track ayrı review)
- [ ] Production'da gerçek kart ile satın alım test et (kendi parana, sonra refund alabilirsin)

**Receipt verification güvenlik notu**: Native IAP receipt sahteciliğine açıktır (jailbreak/root cihazlar). Tek "remove ads" için risk düşük (en kötü durumda kullanıcı reklam görmez), ama subscription veya tüketilebilir IAP ekleyeceksen **server-side receipt validation** gerekir. Şimdilik gerek yok.

---

## Hızlı checklist (özet)

**Apple:**
- [ ] Developer hesap aktif
- [ ] Bundle ID kayıtlı
- [ ] Agreements/Tax/Banking yeşil
- [ ] IAP product oluşturuldu, "Ready to Submit"
- [ ] Sandbox tester eklendi
- [ ] Xcode'da In-App Purchase capability aktif

**Google:**
- [ ] Developer hesap aktif
- [ ] Application ID kayıtlı, signed AAB yüklendi
- [ ] Merchant Center verify oldu
- [ ] In-app product oluşturuldu, Active
- [ ] License tester eklendi
- [ ] Internal testing track aktif
- [ ] AndroidManifest.xml'de BILLING permission

**Flutter:**
- [ ] `in_app_purchase` paketi yüklü (otomatik)
- [ ] Product ID kodda eşleşiyor

Tamamlandığında cihazda test → çalışırsa store'a submit.
