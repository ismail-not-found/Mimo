/// Mimo — Uygulama logosu (mimo-logo.svg → PNG asset).
/// Splash, ana ekran ve widget önizlemelerinde kullanılır.
/// Tek logo (yazılı/yazısız ayrımı yok), tüm yerlerde aynı asset kullanılır.
import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';

class MimoLogo extends StatelessWidget {
  const MimoLogo({super.key, this.size = AppDimens.avatarLarge});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mimo-logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
