import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

class FieldComponent extends PositionComponent {
  FieldComponent() {
    size = Vector2(GameConstants.fieldWidth, GameConstants.fieldHeight);
    position = Vector2(0, 0);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw grass stripes (vertical or horizontal stripes)
    final double stripeWidth = size.x / 16;
    for (int i = 0; i < 16; i++) {
      final paint = Paint()
        ..color = (i % 2 == 0) ? GameConstants.grassDark : GameConstants.grassLight
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(i * stripeWidth, 0, stripeWidth, size.y),
        paint,
      );
    }

    // Boundary lines paint
    final linePaint = Paint()
      ..color = GameConstants.linesColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    // Draw main pitch rectangle (with padding)
    final Rect boundary = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRect(boundary, linePaint);

    // Center line
    final double midX = size.x / 2;
    canvas.drawLine(Offset(midX, 0), Offset(midX, size.y), linePaint);

    // Center circle
    canvas.drawCircle(Offset(midX, size.y / 2), 120.0, linePaint);
    
    // Center spot
    final spotPaint = Paint()
      ..color = GameConstants.linesColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(midX, size.y / 2), 6.0, spotPaint);

    // Penalty Areas (Left and Right)
    // Left
    final double penAreaHeight = size.y * 0.5;
    final double penAreaTop = (size.y - penAreaHeight) / 2;
    final double penAreaWidth = size.x * 0.12;
    canvas.drawRect(
      Rect.fromLTWH(0, penAreaTop, penAreaWidth, penAreaHeight),
      linePaint,
    );
    // Goal area left
    final double goalAreaHeight = size.y * 0.25;
    final double goalAreaTop = (size.y - goalAreaHeight) / 2;
    final double goalAreaWidth = size.x * 0.04;
    canvas.drawRect(
      Rect.fromLTWH(0, goalAreaTop, goalAreaWidth, goalAreaHeight),
      linePaint,
    );
    // Penalty spot left
    canvas.drawCircle(Offset(size.x * 0.09, size.y / 2), 5.0, spotPaint);

    // Right
    canvas.drawRect(
      Rect.fromLTWH(size.x - penAreaWidth, penAreaTop, penAreaWidth, penAreaHeight),
      linePaint,
    );
    // Goal area right
    canvas.drawRect(
      Rect.fromLTWH(size.x - goalAreaWidth, goalAreaTop, goalAreaWidth, goalAreaHeight),
      linePaint,
    );
    // Penalty spot right
    canvas.drawCircle(Offset(size.x - (size.x * 0.09), size.y / 2), 5.0, spotPaint);
  }
}
