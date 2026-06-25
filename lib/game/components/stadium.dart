import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

class StadiumComponent extends PositionComponent {
  final double padding = GameConstants.fieldPadding;
  final Random _random = Random(42); // Seeded random for static layout
  final List<Offset> _crowdDots = [];
  final List<Color> _crowdColors = [];
  
  double _time = 0.0;

  StadiumComponent() {
    // Stadium size is field plus margins
    size = Vector2(
      GameConstants.fieldWidth + padding * 2,
      GameConstants.fieldHeight + padding * 2,
    );
    position = Vector2(-padding, -padding);
    _generateCrowd();
  }

  void _generateCrowd() {
    // Generate positions for spectators in the stands (top and bottom rows)
    // Top stands (from x: 0 to size.x, y: 0 to padding - 10)
    for (double x = 20; x < size.x - 20; x += 12) {
      for (double y = 15; y < padding - 15; y += 12) {
        _crowdDots.add(Offset(x, y));
        _crowdColors.add(_getRandomColor());
      }
    }
    // Bottom stands (from x: 0 to size.x, y: size.y - padding + 15 to size.y - 15)
    for (double x = 20; x < size.x - 20; x += 12) {
      for (double y = size.y - padding + 20; y < size.y - 15; y += 12) {
        _crowdDots.add(Offset(x, y));
        _crowdColors.add(_getRandomColor());
      }
    }
  }

  Color _getRandomColor() {
    final val = _random.nextInt(3);
    if (val == 0) return GameConstants.publicDotColor1;
    if (val == 1) return GameConstants.publicDotColor2;
    return GameConstants.publicDotColor3;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw stands background (concrete color)
    final standsPaint = Paint()..color = const Color(0xFF334155); // Slate 700
    // Top stand
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, padding - 10), standsPaint);
    // Bottom stand
    canvas.drawRect(Rect.fromLTWH(0, size.y - padding + 10, size.x, padding), standsPaint);

    // Draw crowd dots (flashing/moving slightly to look alive)
    for (int i = 0; i < _crowdDots.length; i++) {
      final offset = _crowdDots[i];
      final color = _crowdColors[i];
      
      // Calculate dynamic breathing/cheering offset
      final double cheerOffset = sin(_time * 5 + i) * 1.5;

      final crowdPaint = Paint()
        ..color = color.withOpacity(0.7 + sin(_time * 2 + i).abs() * 0.3)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(offset.dx, offset.dy + cheerOffset),
        3.5,
        crowdPaint,
      );
    }

    // Draw advertising boards (billboards) along the field borders
    final billboardPaint = Paint()..color = const Color(0xFF1E293B);
    final textPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Place billboards at top boundary
    for (double x = padding; x < size.x - padding; x += 150) {
      final board = Rect.fromLTWH(x, padding - 8, 140, 6);
      canvas.drawRect(board, billboardPaint);
      canvas.drawRect(board, textPaint);
    }
  }
}
