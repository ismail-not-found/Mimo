/// Mimo — Uygulama logosu (mimo-logo.svg → PNG asset).
/// Splash, ana ekran ve widget önizlemelerinde kullanılır.
/// variant: 'text' → yazılı logo (splash), 'icon' → yazısız logo (widget/launcher).
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

class MimoLogo extends StatelessWidget {
  const MimoLogo({super.key, this.size = AppDimens.avatarLarge, this.variant = 'icon'});

  final double size;
  final String variant; // 'text' | 'icon'

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      variant == 'text' ? 'assets/images/mimo-logo-text.png' : 'assets/images/mimo-logo.png',
      width: size,
      height: size * (320 / 750),
      fit: BoxFit.contain,
    );
  }
}
