import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/providers/tutorial_done_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/core/widgets/sketch_popup.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';
import 'package:find_math/services/haptic_service.dart';

/// Zorunlu interaktif onboarding tutorial — Splash sonrası bir kez gösterilir.
/// Sabit puzzle: sayılar [1,2,3,4], hedef 14, çözüm `(1×2) + (4×3)`.
/// Kullanıcı her tuşa sırayla yönlendirilir; yanlış tap'ler engellenir +
/// haptic heavy + balon shake. Çıkış izni yok (PopScope canPop:false).
class TutorialScreen extends ConsumerStatefulWidget {
  const TutorialScreen({super.key});

  @override
  ConsumerState<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends ConsumerState<TutorialScreen>
    with TickerProviderStateMixin {
  // Sabit tutorial puzzle
  static const _numbers = [1, 2, 3, 4];
  static const _target = 14;
  // Token sequence — kullanıcı bu tuşlara sırayla basacak
  static const _sequence = <String>[
    '(', '1', '×', '2', ')', '+', '(', '4', '×', '3', ')',
  ];

  /// 0 = intro popup, 1..N = beklenen tuş tap, N+1 = success popup gösterildi.
  int _step = 0;
  /// Şu ana kadar basılan tuşlar (ifade gösterimi için).
  final List<String> _builtTokens = [];
  /// Hangi sayı index'leri kullanıldı — number kart faded görünümü için.
  final Set<int> _usedNumberIndices = {};

  late final AnimationController _pulseCtrl;
  late final AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    // İlk frame'de intro popup göster
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showIntroPopup();
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  String? get _expected =>
      (_step >= 1 && _step <= _sequence.length) ? _sequence[_step - 1] : null;

  Future<void> _showIntroPopup() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    await SketchPopup.show<void>(
      context,
      title: l.tutorialIntroTitle,
      seed: 950,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.tutorialIntroBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(17),
                color: t.palette.pencil,
                height: 1.4,
              ),
            ),
            SizedBox(height: r.scale(20)),
            SketchButton(
              label: l.tutorialIntroStart,
              primary: true,
              width: r.value(phone: 220.0, tablet: 280.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 24.0, tablet: 28.0),
              seed: 951,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () {
                ref.read(settingsViewModelProvider).light();
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() => _step = 1);
  }

  Future<void> _showSuccessPopup() async {
    final l = AppLocalizations.of(context);
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    await SketchPopup.show<void>(
      context,
      title: l.tutorialSuccessTitle,
      seed: 952,
      builder: (ctx) => Padding(
        padding: EdgeInsets.symmetric(vertical: r.scale(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.tutorialSuccessBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Kalam',
                fontSize: r.scale(17),
                color: t.palette.pencil,
                height: 1.4,
              ),
            ),
            SizedBox(height: r.scale(20)),
            SketchButton(
              label: l.tutorialSuccessGo,
              primary: true,
              width: r.value(phone: 220.0, tablet: 280.0),
              height: r.value(phone: 56.0, tablet: 64.0),
              fontSize: r.value(phone: 24.0, tablet: 28.0),
              seed: 953,
              tilt: -1,
              color: t.palette.inkGreen,
              onTap: () async {
                ref.read(settingsViewModelProvider).medium();
                await ref.read(tutorialDoneProvider.notifier).markDone();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
    // Tutorial tamamen bitti → /menu'ye geç. Bildirim prompt'u MainMenuScreen
    // tarafından (notificationPromptShown false ise) gösterilir; popup'ların
    // tutorial üzerine binmesini önler.
    if (mounted) context.go('/menu');
  }

  void _handleTap(String token, {int? numberIndex}) {
    final expected = _expected;
    if (expected == null) return; // intro veya success — tap kabul etme
    if (token != expected) {
      // Yanlış tap — haptic heavy + shake balon
      ref.read(settingsViewModelProvider).heavy();
      _shakeCtrl.forward(from: 0);
      return;
    }
    ref.read(settingsViewModelProvider).light();
    setState(() {
      _builtTokens.add(token);
      if (numberIndex != null) _usedNumberIndices.add(numberIndex);
      _step++;
    });
    if (_step > _sequence.length) {
      // Tüm token tamamlandı → success popup
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSuccessPopup();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);

    return PopScope(
      canPop: false, // çıkış izni yok
      child: PaperPage(
        withMargin: true,
        doodles: false,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              r.marginX + 14, r.scale(8), r.scale(16), r.scale(8)),
            child: Column(
              children: [
                // Üst: yönlendirici balon
                _InstructionBubble(
                  expected: _expected,
                  shakeCtrl: _shakeCtrl,
                ),
                SizedBox(height: r.scale(14)),
                // Hedef
                _TargetBox(target: _target),
                SizedBox(height: r.scale(12)),
                // İfade
                _ExpressionBox(tokens: _builtTokens),
                const Spacer(),
                // Keypad — beklenen tuş pulse, diğerleri faded
                _TutorialKeypad(
                  expected: _expected,
                  pulseCtrl: _pulseCtrl,
                  numbers: _numbers,
                  usedNumberIndices: _usedNumberIndices,
                  onTap: _handleTap,
                ),
                SizedBox(height: r.scale(4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Üstteki yönlendirici balon — beklenen tuşa göre dinamik metin.
/// Yanlış tap'te shake animasyonu (sin × 4π × 8px decay).
class _InstructionBubble extends ConsumerWidget {
  final String? expected;
  final AnimationController shakeCtrl;
  const _InstructionBubble({required this.expected, required this.shakeCtrl});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final text = expected == null
        ? ''
        : l.tutorialStepTap(expected!);

    return AnimatedBuilder(
      animation: shakeCtrl,
      builder: (ctx, child) {
        if (shakeCtrl.value == 0) return child!;
        final v = shakeCtrl.value;
        final decay = Curves.easeOutCubic.transform(1 - v);
        // Sin pulse — ~3 oscillation, 8px amplitude
        final dx = math.sin(v * math.pi * 6) * 8 * decay;
        return Transform.translate(offset: Offset(dx, 0), child: child!);
      },
      child: SizedBox(
        width: double.infinity,
        child: CustomPaint(
          painter: SketchRectPainter(
            color: t.palette.inkBlue,
            strokeWidth: 2.2,
            seed: 960,
            doubleStroke: true,
            radius: 8,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.scale(14), vertical: r.scale(12)),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: r.value(phone: 26.0, tablet: 34.0),
                color: t.palette.inkBlue,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hedef sayı kartı — sabit "14".
class _TargetBox extends StatelessWidget {
  final int target;
  const _TargetBox({required this.target});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);
    final w = r.value(phone: 200.0, tablet: 280.0);
    final h = r.value(phone: 100.0, tablet: 140.0);
    return SizedBox(
      width: w,
      height: h,
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.pencil,
          strokeWidth: 2.5,
          seed: 961,
          doubleStroke: true,
          radius: 10,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l.gameTargetLabel,
              style: TextStyle(
                fontFamily: 'ArchitectsDaughter',
                fontSize: r.value(phone: 18.0, tablet: 24.0),
                color: t.palette.pencil.withOpacity(0.7),
              ),
            ),
            SizedBox(height: r.scale(4)),
            Text(
              '$target',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: r.value(phone: 56.0, tablet: 80.0),
                color: t.palette.pencil,
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kullanıcının kurduğu ifadeyi gösterir.
class _ExpressionBox extends StatelessWidget {
  final List<String> tokens;
  const _ExpressionBox({required this.tokens});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final h = r.value(phone: 70.0, tablet: 90.0);
    final exprSize = r.value(phone: 26.0, tablet: 34.0);
    final text = tokens.join(' ');
    return SizedBox(
      width: double.infinity,
      height: h,
      child: CustomPaint(
        painter: SketchRectPainter(
          color: t.palette.pencil,
          strokeWidth: 2.0,
          seed: 962,
          radius: 8,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.scale(14), vertical: r.scale(8)),
          child: Center(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: TextStyle(
                fontFamily: 'Caveat',
                fontWeight: FontWeight.w700,
                fontSize: exprSize,
                color: t.palette.inkBlue,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tutorial keypad — beklenen tuş pulse, diğerleri opacity 0.25 (faded).
/// Sayı kartları kullanıldıysa ayrıca opacity 0.4'a düşürülür.
class _TutorialKeypad extends StatelessWidget {
  final String? expected;
  final AnimationController pulseCtrl;
  final List<int> numbers;
  final Set<int> usedNumberIndices;
  final void Function(String token, {int? numberIndex}) onTap;

  const _TutorialKeypad({
    required this.expected,
    required this.pulseCtrl,
    required this.numbers,
    required this.usedNumberIndices,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final t = AppTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Sıra 1: parantezler
        _PadRow(children: [
          _PadButton(
            label: '(',
            seed: 970,
            color: t.palette.pencil,
            isExpected: expected == '(',
            pulseCtrl: pulseCtrl,
            onTap: () => onTap('('),
          ),
          _PadButton(
            label: ')',
            seed: 971,
            color: t.palette.pencil,
            isExpected: expected == ')',
            pulseCtrl: pulseCtrl,
            onTap: () => onTap(')'),
          ),
        ]),
        SizedBox(height: r.scale(8)),
        // Sıra 2: operatörler
        _PadRow(children: [
          _PadButton(
            label: '+', seed: 972, color: t.palette.pencil,
            isExpected: expected == '+', pulseCtrl: pulseCtrl,
            onTap: () => onTap('+'),
          ),
          _PadButton(
            label: '−', seed: 973, color: t.palette.pencil,
            isExpected: expected == '−', pulseCtrl: pulseCtrl,
            onTap: () => onTap('−'),
          ),
          _PadButton(
            label: '×', seed: 974, color: t.palette.pencil,
            isExpected: expected == '×', pulseCtrl: pulseCtrl,
            onTap: () => onTap('×'),
          ),
          _PadButton(
            label: '÷', seed: 975, color: t.palette.pencil,
            isExpected: expected == '÷', pulseCtrl: pulseCtrl,
            onTap: () => onTap('÷'),
          ),
        ]),
        SizedBox(height: r.scale(8)),
        // Sıra 3: sayı kartları
        _PadRow(children: [
          for (var i = 0; i < numbers.length; i++)
            _NumberCard(
              value: numbers[i],
              used: usedNumberIndices.contains(i),
              isExpected: expected == '${numbers[i]}',
              pulseCtrl: pulseCtrl,
              seed: 980 + i,
              onTap: () => onTap('${numbers[i]}', numberIndex: i),
            ),
        ]),
      ],
    );
  }
}

class _PadRow extends StatelessWidget {
  final List<Widget> children;
  const _PadRow({required this.children});

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i < children.length - 1) SizedBox(width: r.scale(8)),
        ],
      ],
    );
  }
}

/// Beklenen tuş ise pulse + tam opaklık; değilse faded (0.25).
class _PadButton extends StatelessWidget {
  final String label;
  final int seed;
  final Color color;
  final bool isExpected;
  final AnimationController pulseCtrl;
  final VoidCallback onTap;

  const _PadButton({
    required this.label,
    required this.seed,
    required this.color,
    required this.isExpected,
    required this.pulseCtrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final h = r.value(phone: 52.0, tablet: 64.0);
    final fontSize = r.value(phone: 28.0, tablet: 34.0);
    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (ctx, child) {
        final scale = isExpected
            ? 1.0 + (pulseCtrl.value * 0.06)
            : 1.0;
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: isExpected ? 1.0 : 0.25,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: h,
          child: CustomPaint(
            painter: SketchRectPainter(
              color: color,
              strokeWidth: isExpected ? 2.6 : 2.0,
              seed: seed,
              doubleStroke: isExpected,
              radius: 6,
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: fontSize,
                  color: color,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sayı kartı — beklenen ise pulse, kullanılmışsa daha da fade.
class _NumberCard extends StatelessWidget {
  final int value;
  final bool used;
  final bool isExpected;
  final AnimationController pulseCtrl;
  final int seed;
  final VoidCallback onTap;

  const _NumberCard({
    required this.value,
    required this.used,
    required this.isExpected,
    required this.pulseCtrl,
    required this.seed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = used ? t.palette.pencilFaded : t.palette.inkBlue;
    final h = r.value(phone: 64.0, tablet: 80.0);
    final fontSize = r.value(phone: 32.0, tablet: 40.0);

    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (ctx, child) {
        final scale = isExpected
            ? 1.0 + (pulseCtrl.value * 0.08)
            : 1.0;
        // Faded: kullanıldıysa 0.4, beklenen değilse 0.25, beklenen ise 1.0
        final opacity = isExpected
            ? 1.0
            : used
                ? 0.4
                : 0.25;
        return Transform.scale(
          scale: scale,
          child: Opacity(opacity: opacity, child: child),
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: used ? null : onTap,
        child: SizedBox(
          height: h,
          child: CustomPaint(
            painter: SketchRectPainter(
              color: color,
              strokeWidth: isExpected ? 2.8 : 2.0,
              seed: seed,
              doubleStroke: isExpected,
              radius: 8,
            ),
            child: Center(
              child: Text(
                '$value',
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: fontSize,
                  color: color,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

