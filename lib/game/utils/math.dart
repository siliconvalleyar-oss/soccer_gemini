import 'dart:math';
import 'package:flame/extensions.dart';

class GameMath {
  static double distance(Vector2 a, Vector2 b) {
    return a.distanceTo(b);
  }

  static double distanceSq(Vector2 a, Vector2 b) {
    return a.distanceToSquared(b);
  }

  static Vector2 clampToRect(Vector2 pos, Rect rect) {
    return Vector2(
      pos.x.clamp(rect.left, rect.right),
      pos.y.clamp(rect.top, rect.bottom),
    );
  }

  // Linear interpolation
  static double lerp(double start, double end, double t) {
    return start + (end - start) * t;
  }

  // Vector linear interpolation
  static Vector2 lerpVector(Vector2 start, Vector2 end, double t) {
    return start + (end - start) * t;
  }

  // Check if position is inside goal area
  static bool isInGoal(Vector2 pos, Rect goalRect) {
    return goalRect.contains(pos.toOffset());
  }
}
