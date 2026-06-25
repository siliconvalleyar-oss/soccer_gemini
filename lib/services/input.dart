import 'package:flutter/material.dart';

class InputService {
  static final InputService instance = InputService._internal();
  InputService._internal();

  // Joystick state
  Offset joystickDelta = Offset.zero;
  double joystickAngle = 0.0;
  bool isJoystickActive = false;

  // Buttons state
  bool isSprintPressed = false;
  bool isPassPressed = false;
  bool isShootPressed = false;
  bool isPowerPressed = false;

  // Event callbacks for single taps (useful for passing/shooting)
  VoidCallback? onPassTap;
  VoidCallback? onShootTap;
  VoidCallback? onPowerTap;

  void reset() {
    joystickDelta = Offset.zero;
    joystickAngle = 0.0;
    isJoystickActive = false;
    isSprintPressed = false;
    isPassPressed = false;
    isShootPressed = false;
    isPowerPressed = false;
    onPassTap = null;
    onShootTap = null;
    onPowerTap = null;
  }
}
