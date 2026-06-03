import 'package:flutter/material.dart';
import 'package:find_math/core/theme/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// PNG ikonu yükler — yoksa kalem renginde fallback kutu çizer.
class IconAsset extends StatelessWidget {
  final String name;     // "play", "home", vs.
  final double size;
  final Color? color;

  const IconAsset(this.name, {super.key, this.size = 28, this.color});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final c = color ?? t.palette.pencil;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size, height: size,
      color: c,
      errorBuilder: (_, __, ___) => Container(
        width: size, height: size,
        decoration: BoxDecoration(
          border: Border.all(color: c, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(child: Text(
          name.substring(0, 1).toUpperCase(),
          style: TextStyle(fontFamily: 'Caveat', fontSize: size * 0.6, color: c),
        )),
      ),
    );
  }
}
