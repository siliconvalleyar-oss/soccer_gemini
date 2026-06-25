import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

class GoalComponent extends PositionComponent {
  final bool isLeft;

  GoalComponent({required this.isLeft}) {
    size = Vector2(GameConstants.goalWidth, GameConstants.goalHeight);
    
    // Position goal behind the endline
    final double yPos = (GameConstants.fieldHeight - GameConstants.goalHeight) / 2;
    if (isLeft) {
      position = Vector2(-GameConstants.goalWidth, yPos);
    } else {
      position = Vector2(GameConstants.fieldWidth, yPos);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final postPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    final netPaint = Paint()
      ..color = Colors.white30
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final double w = size.x;
    final double h = size.y;

    // Draw nets grid procedurally
    if (isLeft) {
      // Top post, bottom post, back post
      canvas.drawLine(Offset(0, 0), Offset(w, 0), postPaint); // top border line
      canvas.drawLine(Offset(0, h), Offset(w, h), postPaint); // bottom border line
      canvas.drawLine(Offset(0, 0), Offset(0, h), postPaint); // back line

      // Net grid
      for (double i = 0; i <= h; i += 15) {
        canvas.drawLine(Offset(0, i), Offset(w, i), netPaint);
      }
      for (double i = 0; i <= w; i += 15) {
        canvas.drawLine(Offset(i, 0), Offset(i, h), netPaint);
      }
    } else {
      // Top post, bottom post, back post
      canvas.drawLine(Offset(0, 0), Offset(w, 0), postPaint); // top border
      canvas.drawLine(Offset(0, h), Offset(w, h), postPaint); // bottom border
      canvas.drawLine(Offset(w, 0), Offset(w, h), postPaint); // back border

      // Net grid
      for (double i = 0; i <= h; i += 15) {
        canvas.drawLine(Offset(0, i), Offset(w, i), netPaint);
      }
      for (double i = 0; i <= w; i += 15) {
        canvas.drawLine(Offset(i, 0), Offset(i, h), netPaint);
      }
    }
  }
}
