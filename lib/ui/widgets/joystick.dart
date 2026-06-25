import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/input.dart';
import '../themes/app_theme.dart';

class VirtualJoystick extends StatefulWidget {
  final double radius;

  const VirtualJoystick({super.key, this.radius = 65.0});

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  Offset _stickPosition = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) => _onDragUpdate(details.localPosition),
      onPanUpdate: (details) => _onDragUpdate(details.localPosition),
      onPanEnd: (_) => _onDragEnd(),
      child: Container(
        width: widget.radius * 2,
        height: widget.radius * 2,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24, width: 2.0),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center tracking dot
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white30,
                shape: BoxShape.circle,
              ),
            ),
            // Floating Joystick thumb
            Transform.translate(
              offset: _stickPosition,
              child: Container(
                width: widget.radius * 0.7,
                height: widget.radius * 0.7,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    colors: [AppTheme.accentNeonCyan, Color(0xFF0284C7)],
                    radius: 0.65,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentNeonCyan.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onDragUpdate(Offset localPos) {
    final center = Offset(widget.radius, widget.radius);
    final offset = localPos - center;
    final double dist = offset.distance;
    
    // Clamp handle inside maximum boundaries
    final double maxDrag = widget.radius - (widget.radius * 0.35);
    final double angle = atan2(offset.dy, offset.dx);

    Offset finalPos;
    if (dist > maxDrag) {
      finalPos = Offset(cos(angle) * maxDrag, sin(angle) * maxDrag);
    } else {
      finalPos = offset;
    }

    setState(() {
      _stickPosition = finalPos;
    });

    // Update global input services
    final normalizedDelta = Offset(finalPos.dx / maxDrag, finalPos.dy / maxDrag);
    InputService.instance.joystickDelta = normalizedDelta;
    InputService.instance.isJoystickActive = true;
    InputService.instance.joystickAngle = angle;
  }

  void _onDragEnd() {
    setState(() {
      _stickPosition = Offset.zero;
    });
    InputService.instance.joystickDelta = Offset.zero;
    InputService.instance.isJoystickActive = false;
    InputService.instance.joystickAngle = 0.0;
  }
}
