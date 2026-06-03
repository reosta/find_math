import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:find_math/core/theme/colors.dart';

/// Root rotalarda (back stack boş olduğunda) "tekrar bas çıkmak için"
/// pattern'ı. İlk geri tuşunda snackbar gösterilir, [interval] içinde
/// ikinci geri → uygulama kapanır (`SystemNavigator.pop()`).
///
/// Sadece geri stack'i boş olan ekranlarda anlamlı (genelde /menu,
/// /onboarding gibi root'lar). Push edilmiş rotalarda PopScope normal
/// pop'a izin verir, snackbar hiç tetiklenmez.
class BackToExitScope extends StatefulWidget {
  final Widget child;
  final String message;
  final Duration interval;

  const BackToExitScope({
    super.key,
    required this.child,
    required this.message,
    this.interval = const Duration(seconds: 2),
  });

  @override
  State<BackToExitScope> createState() => _BackToExitScopeState();
}

class _BackToExitScopeState extends State<BackToExitScope> {
  DateTime? _lastBackAt;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackAt != null &&
            now.difference(_lastBackAt!) < widget.interval) {
          // İkinci geri — uygulamadan çık.
          await SystemNavigator.pop();
          return;
        }
        _lastBackAt = now;
        if (!mounted) return;
        final t = AppTheme.of(context);
        final messenger = ScaffoldMessenger.of(context);
        messenger.removeCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              widget.message,
              style: const TextStyle(fontFamily: 'Kalam'),
            ),
            backgroundColor: t.palette.pencil,
            duration: widget.interval,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: widget.child,
    );
  }
}
