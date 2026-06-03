import 'package:flutter/material.dart';

/// Cihaz tipi
enum DeviceType { phone, phoneLandscape, tablet, tabletLandscape }

/// Responsive yardımcısı.
/// Her ekranda `final r = Responsive.of(context);` ile çağır,
/// sonra `r.scale(28)` veya `r.value(phone: 28, tablet: 42)` ile boyut al.
class Responsive {
  final Size size;
  final DeviceType device;
  final double textScale;

  const Responsive({required this.size, required this.device, required this.textScale});

  static Responsive of(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final isLandscape = w > h;
    final shortest = w < h ? w : h;
    final isTablet = shortest >= 600;

    DeviceType d;
    if (isTablet) {
      d = isLandscape ? DeviceType.tabletLandscape : DeviceType.tablet;
    } else {
      d = isLandscape ? DeviceType.phoneLandscape : DeviceType.phone;
    }

    // referans: telefon dikey 390pt
    final ts = (shortest / 390).clamp(0.95, 1.6);
    return Responsive(size: mq.size, device: d, textScale: ts.toDouble());
  }

  bool get isPhone => device == DeviceType.phone || device == DeviceType.phoneLandscape;
  bool get isTablet => device == DeviceType.tablet || device == DeviceType.tabletLandscape;
  bool get isLandscape => device == DeviceType.phoneLandscape || device == DeviceType.tabletLandscape;
  bool get isPortrait => !isLandscape;

  double get width => size.width;
  double get height => size.height;

  /// Telefon dikey için baz değeri girersin, tablet/landscape'te oranlı büyür.
  double scale(double phoneValue) => phoneValue * textScale;

  /// Cihaza göre değer seç. tablet boş ise phone × 1.4, phoneLandscape boş ise phone, tabletLandscape boş ise tablet.
  T value<T>({required T phone, T? phoneLandscape, T? tablet, T? tabletLandscape}) {
    switch (device) {
      case DeviceType.phone: return phone;
      case DeviceType.phoneLandscape: return phoneLandscape ?? phone;
      case DeviceType.tablet: return tablet ?? phone;
      case DeviceType.tabletLandscape: return tabletLandscape ?? tablet ?? phone;
    }
  }

  /// Margin çizgisi telefonda küçük olur
  double get marginX => isPhone ? 36 : 80;

  /// Genel padding
  EdgeInsets get pagePadding => isPhone
      ? const EdgeInsets.fromLTRB(48, 16, 16, 16)
      : const EdgeInsets.fromLTRB(96, 24, 32, 24);
}
