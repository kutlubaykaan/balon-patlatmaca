import 'package:flutter/material.dart';

/// Oyunun renk paleti.
class AppColors {
  static const ink = Color(0xFF2A1F3D);
  static const card = Color(0xFFFFF8EC);
  static const coral = Color(0xFFFF5A5F);
  static const coralDark = Color(0xFFC9393E);
  static const gold = Color(0xFFFFB703);

  // Gündüz gökyüzü
  static const skyTopDay = Color(0xFF4FB3FF);
  static const skyBottomDay = Color(0xFFBFE6FF);
  // Akşam gökyüzü (karanlık tema)
  static const skyTopNight = Color(0xFF1B2350);
  static const skyBottomNight = Color(0xFF5A3D78);

  /// Balon renkleri (RGB, alfa yok).
  static const balloonPalette = <int>[
    0xFF5A5F, 0x4CC9F0, 0x7BD389, 0xB388EB, 0xFF8FAB, 0x3A86FF, 0xFF9F1C,
  ];
  static const goldRgb = 0xFFB703;
  static const bombRgb = 0x2A1F3D;
}

/// RGB değerini [amount] kadar açar (+) ya da koyulaştırır (-).
Color shade(int rgb, int amount) {
  int c(int v) => (v + amount).clamp(0, 255);
  return Color.fromARGB(255, c((rgb >> 16) & 255), c((rgb >> 8) & 255), c(rgb & 255));
}

Color rgbColor(int rgb) => Color(0xFF000000 | rgb);

Color withAlpha(Color c, double opacity) => c.withAlpha((opacity.clamp(0.0, 1.0) * 255).round());
