import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:find_math/core/providers/username_provider.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:find_math/core/theme/responsive.dart';
import 'package:find_math/core/widgets/back_to_exit_scope.dart';
import 'package:find_math/core/widgets/paper_page.dart';
import 'package:find_math/core/widgets/sketch_button.dart';
import 'package:find_math/core/widgets/sketch_painters.dart';
import 'package:find_math/features/settings/viewmodel/settings_view_model.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

/// İlk açılışta gösterilen username toplama ekranı.
/// Splash → (username yoksa) /onboarding/username → /menu
class UsernameScreen extends ConsumerStatefulWidget {
  const UsernameScreen({super.key});

  @override
  ConsumerState<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends ConsumerState<UsernameScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _controller.text.trim();
    final l = AppLocalizations.of(context);
    if (!UsernameNotifier.isValid(value)) {
      setState(() => _error = l.usernameInvalid);
      return;
    }
    final settings = ref.read(settingsViewModelProvider);
    if (settings.hapticEnabled) HapticFeedback.lightImpact();
    await ref.read(usernameProvider.notifier).set(value);
    // İlk kayıttan sonra tutorial'a yönlendir (zorunlu).
    if (mounted) context.go('/tutorial');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final l = AppLocalizations.of(context);

    return BackToExitScope(
      message: l.pressBackAgainToExit,
      child: PaperPage(
        withMargin: true,
        doodles: !r.isPhone,
        child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            r.marginX + 14, r.scale(40), r.scale(20), r.scale(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Transform.rotate(
                angle: -0.018,
                child: Text(
                  l.usernameTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontWeight: FontWeight.w700,
                    fontSize: r.value(phone: 44.0, tablet: 60.0),
                    color: t.palette.pencil,
                    height: 1.0,
                  ),
                ),
              ),
              SizedBox(height: r.scale(8)),
              Text(
                l.usernameHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'ShadowsIntoLight',
                  fontSize: r.scale(19),
                  color: t.palette.pencil.withOpacity(0.75),
                ),
              ),
              SizedBox(height: r.scale(32)),
              _SketchInput(
                controller: _controller,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              SizedBox(height: r.scale(8)),
              Text(
                _error ?? l.usernameRules,
                style: TextStyle(
                  fontFamily: 'Kalam',
                  fontSize: r.scale(15),
                  color: _error != null
                      ? t.palette.inkRed
                      : t.palette.pencil.withOpacity(0.7),
                ),
              ),
              const Spacer(),
              SketchButton(
                label: l.usernameContinue,
                primary: true,
                width: r.value(phone: 240.0, tablet: 300.0),
                height: r.value(phone: 64.0, tablet: 76.0),
                fontSize: r.value(phone: 28.0, tablet: 34.0),
                seed: 901,
                tilt: -1,
                color: t.palette.inkGreen,
                onTap: _submit,
              ),
              SizedBox(height: r.scale(12)),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _SketchInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _SketchInput({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final r = Responsive.of(context);
    final w = r.value(phone: 280.0, tablet: 380.0);
    final h = r.value(phone: 64.0, tablet: 76.0);

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: SketchRectPainter(
                  color: t.palette.pencil,
                  strokeWidth: 2,
                  seed: 902,
                  doubleStroke: true,
                  radius: 8,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.scale(16), vertical: r.scale(8)),
            child: Center(
              child: TextField(
                controller: controller,
                autofocus: true,
                textAlign: TextAlign.center,
                textInputAction: TextInputAction.done,
                cursorColor: t.palette.inkBlue,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(16),
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                ],
                style: TextStyle(
                  fontFamily: 'Caveat',
                  fontWeight: FontWeight.w700,
                  fontSize: r.scale(32),
                  color: t.palette.inkBlue,
                  height: 1.0,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: 'oyuncu_1',
                  hintStyle: TextStyle(
                    fontFamily: 'Caveat',
                    fontSize: r.scale(28),
                    color: t.palette.pencil.withOpacity(0.4),
                  ),
                ),
                onChanged: onChanged,
                onSubmitted: onSubmitted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
