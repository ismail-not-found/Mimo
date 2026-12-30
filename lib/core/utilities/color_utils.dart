import 'package:flutter/material.dart';

Color colorFromHex(String value, {Color fallback = Colors.white}) {
  final hex = value.replaceFirst('#', '').trim();
  if (hex.length != 6 && hex.length != 8) return fallback;
  final parsed = int.tryParse(hex, radix: 16);
  if (parsed == null) return fallback;
  return Color(hex.length == 6 ? 0xFF000000 | parsed : parsed);
}

String colorToHex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

Color textColorForBackground(Color background) =>
    background.computeLuminance() < 0.42
    ? Colors.white
    : const Color(0xFF252525);
