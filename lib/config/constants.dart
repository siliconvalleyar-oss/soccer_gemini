import 'package:flutter/material.dart';

class GameConstants {
  // Field Dimensions
  static const double fieldWidth = 1600.0;
  static const double fieldHeight = 1000.0;
  static const double fieldPadding = 100.0;

  static const double goalWidth = 60.0;
  static const double goalHeight = 180.0;

  // Visual/Camera Limits
  static const double cameraMinZoom = 0.5;
  static const double cameraMaxZoom = 2.0;

  // Physics constants
  static const double gravity = 400.0; // px/s^2 for height (z-axis)
  static const double ballFriction = 0.85; // Ground friction coefficient per second
  static const double airFriction = 0.98; // Air friction coefficient
  static const double playerBaseSpeed = 220.0; // px/s
  static const double playerSprintSpeedMultiplier = 1.6;

  // Match times
  static const int defaultMatchDurationSeconds = 120; // 2 minutes

  // Energy/Powers config
  static const double maxPowerEnergy = 100.0;
  static const double energyRegenRate = 5.0; // per second
  static const double powerCost = 40.0; // activation cost
  static const double powerDurationSeconds = 8.0;

  // Colors
  static const Color grassDark = Color(0xFF2E7D32);
  static const Color grassLight = Color(0xFF388E3C);
  static const Color linesColor = Colors.white70;
  static const Color stadiumSeatColor = Color(0xFFC62828);
  static const Color publicDotColor1 = Colors.yellow;
  static const Color publicDotColor2 = Colors.orange;
  static const Color publicDotColor3 = Colors.cyan;
}
