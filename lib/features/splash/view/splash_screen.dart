import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:find_math/core/providers/tutorial_done_provider.dart';
import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/icon_asset.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  double _progress = 0;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..addListener(() => setState(() => _progress = _ctrl.value))
      ..forward().then((_) {
        if (!mounted) return;
        // Akış: username yoksa /onboarding → tutorial yapılmadıysa /tutorial
        // (zorunlu) → tutorial bitince /menu.
        final username = ref.read(usernameProvider);
        final tutorialDone = ref.read(tutorialDoneProvider);
        if (username == null || username.isEmpty) {
          context.go('/onboarding/username');
        } else if (!tutorialDone) {
          context.go('/tutorial');
        } else {
          context.go('/menu');
        }
      });
  }
  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final titleSize = r.value(phone: 110.0, tablet: 180.0);
    final subSize = r.value(phone: 22.0, tablet: 32.0);
    final barWidth = r.value(phone: 220.0, tablet: 240.0);
    final lineWidth = r.value(phone: 280.0, tablet: 500.0);

    return PaperPage(withMargin: true, child: Padding(
      padding: EdgeInsets.only(left: r.marginX),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Transform.rotate(angle: -0.035, child: Text('find math',
          style: TextStyle(fontFamily: 'Caveat', fontWeight: FontWeight.w700,
            fontSize: titleSize, color: t.palette.pencil, height: 1.0))),
        const SizedBox(height: 8),
        SizedBox(width: lineWidth, height: 8,
          child: CustomPaint(painter: SketchLinePainter(color: t.palette.pencil, strokeWidth: 3, seed: 11))),
        SizedBox(height: r.scale(24)),
        Text('— ${AppLocalizations.of(context).appTagline} —', style: TextStyle(
          fontFamily: 'ShadowsIntoLight', fontSize: subSize, color: t.palette.pencil.withOpacity(0.75))),
        SizedBox(height: r.scale(40)),
        IconAsset('pencil', size: r.value(phone: 56.0, tablet: 80.0)),
        SizedBox(height: r.scale(28)),
        Text(AppLocalizations.of(context).splashLoading, style: TextStyle(
          fontFamily: 'Kalam', fontSize: r.scale(17), color: t.palette.pencil.withOpacity(0.7))),
        const SizedBox(height: 12),
        SizedBox(width: barWidth, height: 14, child: Stack(children: [
          CustomPaint(size: Size(barWidth, 14),
            painter: SketchRectPainter(color: t.palette.pencil, strokeWidth: 1.5, seed: 20, radius: 3)),
          Positioned(top: 3, left: 3, height: 8, width: (barWidth - 6) * _progress,
            child: ClipRect(child: CustomPaint(size: Size(barWidth, 8),
              painter: SketchHatchPainter(color: t.palette.pencil, spacing: 3, angle: -30, opacity: 0.7)))),
        ])),
      ]),
    ));
  }
}
