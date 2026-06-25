import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../services/audio.dart';
import '../../services/storage.dart';
import '../../config/assets_paths.dart';

class BallComponent extends PositionComponent {
  Vector2 velocity = Vector2.zero();
  
  // 2.5D Height dynamics
  double z = 0.0;
  double zSpeed = 0.0;
  
  static const double ballRadius = 9.0;
  bool isPossessed = false;
  String? possessorId;

  // Visual effects
  double rollAngle = 0.0;
  Color ballColor = Colors.white;
  Sprite? _sprite;

  BallComponent() {
    size = Vector2.all(ballRadius * 2);
    anchor = Anchor.center;
    resetPosition();
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    try {
      _sprite = await Sprite.load('ball.png');
    } catch (_) {}
  }

  void resetPosition() {
    position = Vector2(GameConstants.fieldWidth / 2, GameConstants.fieldHeight / 2);
    velocity = Vector2.zero();
    z = 0.0;
    zSpeed = 0.0;
    isPossessed = false;
    possessorId = null;
  }

  void kick(Vector2 direction, double speed, double lobForce) {
    isPossessed = false;
    possessorId = null;
    velocity = direction.normalized() * speed;
    zSpeed = lobForce;
    AudioService.instance.playSfx(AssetPaths.kick);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPossessed) {
      z = 0.0;
      zSpeed = 0.0;
      return;
    }

    // Apply physics
    // Height (Z) update
    if (z > 0 || zSpeed != 0) {
      zSpeed -= GameConstants.gravity * dt;
      z += zSpeed * dt;

      if (z <= 0) {
        z = 0;
        if (zSpeed.abs() > 40.0) {
          zSpeed = -zSpeed * 0.55; // Restitution bounce
          velocity *= 0.9; // Friction loss on bounce
          AudioService.instance.playSfx(AssetPaths.bounce);
        } else {
          zSpeed = 0.0;
        }
      }
    }

    // Horizontal velocity updates
    if (velocity.length > 0) {
      final double friction = (z > 0) ? GameConstants.airFriction : GameConstants.ballFriction;
      
      // Decelerate over time
      velocity -= velocity * (1 - friction) * dt * 10;
      
      if (velocity.length < 5.0) {
        velocity = Vector2.zero();
      }

      // Add movement
      position += velocity * dt;
      
      // Rotate the ball visually
      rollAngle += velocity.length * 0.03 * dt;
    }

    // Keep ball within pitch outer boundaries (bounce off boundaries)
    final double padding = 20.0;
    final double minX = -padding;
    final double maxX = GameConstants.fieldWidth + padding;
    final double minY = 0.0;
    final double maxY = GameConstants.fieldHeight;

    // Bounce off top and bottom pitch walls
    if (position.y < minY) {
      position.y = minY;
      velocity.y = -velocity.y * 0.6;
      AudioService.instance.playSfx(AssetPaths.bounce);
    } else if (position.y > maxY) {
      position.y = maxY;
      velocity.y = -velocity.y * 0.6;
      AudioService.instance.playSfx(AssetPaths.bounce);
    }

    // Goal zones are on the left (x < 0) and right (x > fieldWidth)
    // If it's not vertically in the goal posts height, it bounces off the goal lines
    final double goalTop = (GameConstants.fieldHeight - GameConstants.goalHeight) / 2;
    final double goalBottom = (GameConstants.fieldHeight + GameConstants.goalHeight) / 2;

    if (position.y < goalTop || position.y > goalBottom) {
      if (position.x < 0) {
        position.x = 0;
        velocity.x = -velocity.x * 0.6;
        AudioService.instance.playSfx(AssetPaths.bounce);
      } else if (position.x > GameConstants.fieldWidth) {
        position.x = GameConstants.fieldWidth;
        velocity.x = -velocity.x * 0.6;
        AudioService.instance.playSfx(AssetPaths.bounce);
      }
    } else {
      // Check net boundary limits (behind the line)
      if (position.x < -GameConstants.goalWidth) {
        position.x = -GameConstants.goalWidth;
        velocity = Vector2.zero();
      } else if (position.x > GameConstants.fieldWidth + GameConstants.goalWidth) {
        position.x = GameConstants.fieldWidth + GameConstants.goalWidth;
        velocity = Vector2.zero();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw shadow first
    final double shadowRadius = ballRadius * (1.0 - (z / 250.0).clamp(0.0, 0.6));
    final shadowPaint = Paint()
      ..color = const Color(0x55000000)
      ..style = PaintingStyle.fill;
    
    // Draw shadow offset down based on vertical lighting angle
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(ballRadius, ballRadius + z), // Draw at ground y relative to ball position
        width: shadowRadius * 2.5,
        height: shadowRadius * 1.2,
      ),
      shadowPaint,
    );

    // Draw Ball (drawn at height Z: visual y position is offset by -z)
    canvas.save();
    canvas.translate(ballRadius, ballRadius - z);
    canvas.rotate(rollAngle);

    if (StorageService.useSprites && _sprite != null) {
      _sprite!.render(
        canvas,
        position: Vector2(-ballRadius, -ballRadius),
        size: Vector2(ballRadius * 2, ballRadius * 2),
      );
    } else {
      final ballPaint = Paint()
        ..color = ballColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset.zero, ballRadius, ballPaint);

      // Procedural lines on ball to show spin/rotation
      final linePaint = Paint()
        ..color = Colors.black38
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: ballRadius),
        0,
        3.14,
        false,
        linePaint,
      );
      canvas.drawLine(Offset(-ballRadius, 0), Offset(ballRadius, 0), linePaint);
    }
    canvas.restore();
  }
}
