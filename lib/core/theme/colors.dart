import 'package:flutter/material.dart';

class AppColors {
  // Açık tema (kareli kağıt)
  static const paperBg = Color(0xFFF1E7CE);          // ana kağıt
  static const paperBg2 = Color(0xFFE8DBB8);         // kenar tonu
  static const paperEdge = Color(0xFFD4C18E);
  static const gridLine = Color(0x546582A8);          // %33 mavi-gri
  static const gridLineStrong = Color(0x756582A8);
  static const marginRed = Color(0x80B43C3C);          // %50 koyu kırmızı

  static const pencil = Color(0xFF1F1A14);             // gerçek karakalem siyahı
  static const pencilSoft = Color(0xFF3A332A);
  static const pencilLight = Color(0xFF6B6358);
  static const pencilFaded = Color(0x801F1A14);

  static const inkRed = Color(0xFFA82F2F);
  static const inkBlue = Color(0xFF24486E);
  static const inkGreen = Color(0xFF3F6F44);
  static const inkAmber = Color(0xFFB8791E);
}

class AppColorsDark {
  static const paperBg = Color(0xFF1B2622);
  static const paperBg2 = Color(0xFF15201C);
  static const paperEdge = Color(0xFF0B1210);
  static const gridLine = Color(0x1FDCE6DC);
  static const gridLineStrong = Color(0x33DCE6DC);
  static const marginRed = Color(0x66E88282);

  static const pencil = Color(0xFFF4EFE3);
  static const pencilSoft = Color(0xFFDCD6C6);
  static const pencilLight = Color(0xFFA8A294);
  static const pencilFaded = Color(0x80F4EFE3);

  static const inkRed = Color(0xFFE88282);
  static const inkBlue = Color(0xFF8AB4D8);
  static const inkGreen = Color(0xFF9BC89E);
  static const inkAmber = Color(0xFFE8C878);
}

class AppColorsPalette {
  final Color paperBg, paperBg2, gridLine, marginRed;
  final Color pencil, pencilSoft, pencilLight, pencilFaded;
  final Color inkRed, inkBlue, inkGreen, inkAmber;

  const AppColorsPalette({
    required this.paperBg, required this.paperBg2, required this.gridLine, required this.marginRed,
    required this.pencil, required this.pencilSoft, required this.pencilLight, required this.pencilFaded,
    required this.inkRed, required this.inkBlue, required this.inkGreen, required this.inkAmber,
  });

  static const light = AppColorsPalette(
    paperBg: AppColors.paperBg, paperBg2: AppColors.paperBg2,
    gridLine: AppColors.gridLine, marginRed: AppColors.marginRed,
    pencil: AppColors.pencil, pencilSoft: AppColors.pencilSoft,
    pencilLight: AppColors.pencilLight, pencilFaded: AppColors.pencilFaded,
    inkRed: AppColors.inkRed, inkBlue: AppColors.inkBlue,
    inkGreen: AppColors.inkGreen, inkAmber: AppColors.inkAmber,
  );

  static const dark = AppColorsPalette(
    paperBg: AppColorsDark.paperBg, paperBg2: AppColorsDark.paperBg2,
    gridLine: AppColorsDark.gridLine, marginRed: AppColorsDark.marginRed,
    pencil: AppColorsDark.pencil, pencilSoft: AppColorsDark.pencilSoft,
    pencilLight: AppColorsDark.pencilLight, pencilFaded: AppColorsDark.pencilFaded,
    inkRed: AppColorsDark.inkRed, inkBlue: AppColorsDark.inkBlue,
    inkGreen: AppColorsDark.inkGreen, inkAmber: AppColorsDark.inkAmber,
  );
}

// InheritedWidget ile tema verisini ekrana taşı
class AppTheme extends InheritedWidget {
  final AppColorsPalette palette;
  final bool isDark;
  const AppTheme({super.key, required this.palette, required this.isDark, required super.child});

  static AppTheme of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<AppTheme>();
    assert(t != null, 'AppTheme bulunamadı');
    return t!;
  }

  @override
  bool updateShouldNotify(AppTheme old) => isDark != old.isDark;
}
