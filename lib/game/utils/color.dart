import 'package:flutter/material.dart';

class ColorUtils {
  static Color adjustColorBrightness(Color color, double factor) {
    assert(factor >= 0.0 && factor <= 2.0);
    if (factor == 1.0) return color;
    
    final double r = (color.red * factor).clamp(0, 255);
    final double g = (color.green * factor).clamp(0, 255);
    final double b = (color.blue * factor).clamp(0, 255);

    return Color.fromARGB(color.alpha, r.toInt(), g.toInt(), b.toInt());
  }

  static Color getShadowColor() {
    return const Color(0x3F000000);
  }

  static Paint getGradientPaint(Color top, Color bottom, Rect bounds) {
    return Paint()
      ..shader = LinearGradient(
        colors: [top, bottom],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds);
  }
}
