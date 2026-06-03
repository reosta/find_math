import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/game/viewmodel/game_view_model.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';

/// Keypad: 3 sıra (parens/aksiyon, operatörler, sayılar). Tap-to-build pattern.
/// Submit yok — viewmodel'da auto-submit (tüm 4 sayı kullanılınca otomatik
/// değerlendir). Tüm tap'larda haptic.
class GameKeypad extends ConsumerWidget {
  const GameKeypad({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = Responsive.of(context);
    final state = ref.watch(gameViewModelProvider);
    final vm = ref.read(gameViewModelProvider.notifier);
    final settings = ref.read(settingsViewModelProvider);

    void selectionHaptic() {
      if (settings.hapticEnabled) HapticFeedback.selectionClick();
    }

    void lightHaptic() {
      if (settings.hapticEnabled) HapticFeedback.lightImpact();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Sıra 1: parantezler + tekli silme + tamamen silme
        _PadRow(
          children: [
            _PadButton(
              label: '(',
              seed: 740,
              onTap: () { selectionHaptic(); vm.appendLeftParen(); },
            ),
            _PadButton(
              label: ')',
              seed: 741,
              onTap: () { selectionHaptic(); vm.appendRightParen(); },
            ),
            _PadButton(
              label: '⌫',
              seed: 742,
              color: AppTheme.of(context).palette.inkAmber,
              onTap: () { lightHaptic(); vm.backspace(); },
            ),
            _PadButton(
              label: 'C',
              seed: 743,
              color: AppTheme.of(context).palette.inkRed,
              onTap: () {
                if (settings.hapticEnabled) HapticFeedback.mediumImpact();
                vm.clearExpression();
              },
            ),
          ],
        ),
        SizedBox(height: r.scale(10)),
        // Sıra 2: operatörler
        _PadRow(
          children: [
            _PadButton(label: '+', seed: 750, onTap: () { selectionHaptic(); vm.appendOperator('+'); }),
            _PadButton(label: '−', seed: 751, onTap: () { selectionHaptic(); vm.appendOperator('-'); }),
            _PadButton(label: '×', seed: 752, onTap: () { selectionHaptic(); vm.appendOperator('×'); }),
            _PadButton(label: '÷', seed: 753, onTap: () { selectionHaptic(); vm.appendOperator('÷'); }),
          ],
        ),
        SizedBox(height: r.scale(10)),
        // Sıra 3: 4 sayı kartı
        _PadRow(
          children: List.generate(state.current.numbers.length, (i) {
            final value = state.current.numbers[i];
            final used = state.usedNumberIndices.contains(i);
            return _NumberCard(
              value: value,
              used: used,
              seed: 760 + i,
              onTap: () { selectionHaptic(); vm.appendNumber(i); },
            );
          }),
        ),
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
    // Kullanıcı testleri: spacing 8 az → yanlış butona basma sık. 12'ye
    // çıkarıldı (parmak basışında daha az komşu butona değme).
    final spacing = r.scale(12);
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i < children.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

class _PadButton extends StatefulWidget {
  final String label;
  final int seed;
  final Color? color;
  final VoidCallback onTap;
  const _PadButton({
    required this.label,
    required this.seed,
    required this.onTap,
    this.color,
  });

  @override
  State<_PadButton> createState() => _PadButtonState();
}

class _PadButtonState extends State<_PadButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = widget.color ?? t.palette.pencil;
    // Tap target genişletildi (52→58 phone, 44→52 landscape). Apple HIG min
    // 44dp; Material 48dp. Eskisi sınırdaydı.
    final h = r.value(phone: 58.0, phoneLandscape: 52.0, tablet: 68.0, tabletLandscape: 72.0);
    final fontSize = r.value(phone: 30.0, phoneLandscape: 26.0, tablet: 36.0, tabletLandscape: 38.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // onTapDown'da hemen response — kullanıcı parmağını basar basmaz
      // visual feedback alır (gecikme hissi azalır).
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        // 100ms → 80ms: daha snappy his, tepkime daha hızlı algılansın.
        duration: const Duration(milliseconds: 80),
        child: SizedBox(
          height: h,
          child: CustomPaint(
            painter: SketchRectPainter(
              color: color,
              strokeWidth: 2.0,
              seed: widget.seed,
              radius: 6,
            ),
            child: Center(
              child: Text(
                widget.label,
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

class _NumberCard extends StatefulWidget {
  final int value;
  final bool used;
  final int seed;
  final VoidCallback onTap;
  const _NumberCard({
    required this.value,
    required this.used,
    required this.seed,
    required this.onTap,
  });

  @override
  State<_NumberCard> createState() => _NumberCardState();
}

class _NumberCardState extends State<_NumberCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final color = widget.used ? t.palette.pencilFaded : t.palette.inkBlue;
    // Sayı kartı daha büyük (70 phone) — primary interaction button.
    final h = r.value(phone: 70.0, phoneLandscape: 58.0, tablet: 86.0, tabletLandscape: 92.0);
    final fontSize = r.value(phone: 34.0, phoneLandscape: 30.0, tablet: 42.0, tabletLandscape: 46.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.used ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.used ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.used ? null : () => setState(() => _pressed = false),
      onTap: widget.used ? null : widget.onTap,
      child:
      AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: AnimatedOpacity(
          opacity: widget.used ? 0.4 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            height: h,
            child: CustomPaint(
              painter: SketchRectPainter(
                color: color,
                strokeWidth: widget.used ? 1.8 : 2.8,
                seed: widget.seed,
                doubleStroke: !widget.used,
                radius: 8,
              ),
              child: Center(
                child: Text(
                  '${widget.value}',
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
      ),
    );
  }
}
