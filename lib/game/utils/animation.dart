import 'dart:math';

class GameAnimation {
  // Returns a value between -1 and 1 based on time and frequency
  static double sinWave(double time, double frequency, [double phase = 0]) {
    return sin(time * frequency * 2 * pi + phase);
  }

  // Bobbing animation offset (useful for running chibis)
  static double getBobbingOffset(double time, double speed) {
    if (speed <= 0) return 0.0;
    return (sinWave(time, 4.0 * (speed / 200.0)).abs()) * -10.0; // scale down y
  }

  // Squish scale factor (width multiplier, height multiplier)
  static List<double> getSquishScale(double time, double bounceSpeed) {
    if (bounceSpeed <= 0) return [1.0, 1.0];
    final double squish = sinWave(time, 8.0) * 0.08 * (bounceSpeed / 100.0);
    return [1.0 + squish, 1.0 - squish];
  }
}
