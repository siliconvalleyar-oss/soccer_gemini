import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../models/player_model.dart';
import '../../models/team.dart';
import '../../services/input.dart';
import '../../services/audio.dart';
import '../../services/storage.dart';
import '../../config/assets_paths.dart';

enum PlayerState {
  idle,
  running,
  sprinting,
  passing,
  shooting,
  tackling,
  celebrating,
  falling,
  defending,
  recovering,
  frozen,
}

class PlayerComponent extends PositionComponent {
  final PlayerModel model;
  final Team team;
  final bool isTeamA;
  
  bool isUserControlled = false;
  PlayerState state = PlayerState.idle;
  
  Vector2 velocity = Vector2.zero();
  Vector2 facingDir = Vector2(1, 0);

  double stateTimer = 0.0;
  double tackleCooldown = 0.0;
  double freezeTimer = 0.0;
  double animationTime = 0.0;
  
  // Power flags
  bool hasShield = false;
  bool speedBoost = false;
  Sprite? _sprite;

  PlayerComponent({
    required this.model,
    required this.team,
    required this.isTeamA,
  }) {
    size = Vector2(36.0, 48.0);
    anchor = Anchor.center;
    // Set initial facing direction
    facingDir = isTeamA ? Vector2(1, 0) : Vector2(-1, 0);
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    try {
      _sprite = await Sprite.load('player.png');
    } catch (_) {}
  }

  void resetToStart(double pitchWidth, double pitchHeight) {
    state = PlayerState.idle;
    velocity = Vector2.zero();
    facingDir = isTeamA ? Vector2(1, 0) : Vector2(-1, 0);
    stateTimer = 0.0;
    tackleCooldown = 0.0;
    freezeTimer = 0.0;
    hasShield = false;
    speedBoost = false;

    // Place player based on their starting ratios
    // Team A on left, Team B on right
    final double startX = isTeamA 
        ? (pitchWidth / 2) * (1.0 - model.startXRatio)
        : (pitchWidth / 2) + (pitchWidth / 2) * model.startXRatio;
    final double startY = pitchHeight * model.startYRatio;
    
    position = Vector2(startX, startY);
  }

  void freeze(double duration) {
    state = PlayerState.frozen;
    freezeTimer = duration;
    velocity = Vector2.zero();
  }

  void tackle() {
    if (tackleCooldown > 0 || state == PlayerState.falling || state == PlayerState.frozen) return;
    state = PlayerState.tackling;
    stateTimer = 0.5; // tackle duration
    tackleCooldown = 2.0; // cooldown
    velocity = facingDir.normalized() * (GameConstants.playerBaseSpeed * 2.2);
    AudioService.instance.playSfx(AssetPaths.tackle);
  }

  void fall() {
    if (hasShield) return; // Protected!
    state = PlayerState.falling;
    stateTimer = 1.0;
    velocity = facingDir.normalized() * -80.0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    animationTime += dt;

    if (tackleCooldown > 0) tackleCooldown -= dt;

    // Handle timers
    if (state == PlayerState.frozen) {
      freezeTimer -= dt;
      if (freezeTimer <= 0) {
        state = PlayerState.idle;
      }
      return;
    }

    if (state == PlayerState.tackling || state == PlayerState.falling || state == PlayerState.recovering) {
      stateTimer -= dt;
      if (stateTimer <= 0) {
        state = PlayerState.idle;
      }
      // Apply momentum friction
      velocity -= velocity * 4.0 * dt;
      position += velocity * dt;
      _clampPosition();
      return;
    }

    if (isUserControlled) {
      _updateUserControls(dt);
    } else {
      // AI logic updates velocity
      _updateAI(dt);
    }

    // Apply movement
    if (velocity.lengthSq > 0) {
      facingDir = velocity.normalized();
      position += velocity * dt;
      _clampPosition();
    }
  }

  void _updateUserControls(double dt) {
    final input = InputService.instance;
    final double speedMultiplier = input.isSprintPressed ? GameConstants.playerSprintSpeedMultiplier : 1.0;
    final double finalSpeedMultiplier = speedBoost ? 1.8 : speedMultiplier;

    if (input.isJoystickActive && input.joystickDelta != Offset.zero) {
      final inputVec = Vector2(input.joystickDelta.dx, input.joystickDelta.dy);
      velocity = inputVec * (GameConstants.playerBaseSpeed * finalSpeedMultiplier * model.speedStat);
      state = input.isSprintPressed ? PlayerState.sprinting : PlayerState.running;
    } else {
      velocity = Vector2.zero();
      state = PlayerState.idle;
    }

    // Slide tackle button
    if (input.isPowerPressed && state != PlayerState.tackling && tackleCooldown <= 0) {
      tackle();
    }
  }

  void _updateAI(double dt) {
    // Basic AI drift behavior if not controlled.
    // In systems/ai.dart we will write a structured manager for coordinates,
    // here we just outline a defensive/supportive stance.
    if (velocity.length == 0) {
      state = PlayerState.idle;
    } else {
      state = PlayerState.running;
    }
  }

  void _clampPosition() {
    position.x = position.x.clamp(0.0, GameConstants.fieldWidth);
    position.y = position.y.clamp(0.0, GameConstants.fieldHeight);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // 1. Draw player selection highlight circle if user-controlled
    if (isUserControlled) {
      final selectPaint = Paint()
        ..color = Colors.greenAccent.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      canvas.drawCircle(Offset(size.x / 2, size.y - 4), 16.0, selectPaint);

      // Draw direction arrow
      final arrowPaint = Paint()
        ..color = Colors.greenAccent
        ..style = PaintingStyle.fill;
      final arrowPath = Path();
      arrowPath.moveTo(size.x / 2, -10);
      arrowPath.lineTo(size.x / 2 - 6, -4);
      arrowPath.lineTo(size.x / 2 + 6, -4);
      arrowPath.close();

      canvas.save();
      canvas.translate(size.x / 2, size.y / 2);
      final angle = atan2(facingDir.y, facingDir.x);
      canvas.rotate(angle + pi / 2);
      canvas.translate(-size.x / 2, -size.y / 2);
      canvas.drawPath(arrowPath, arrowPaint);
      canvas.restore();
    }

    // 2. Draw ground shadow
    final shadowPaint = Paint()..color = const Color(0x3B000000);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - 2),
        width: 26.0,
        height: 8.0,
      ),
      shadowPaint,
    );

    // 3. Setup running bobbing animation
    double bob = 0.0;
    if (state == PlayerState.running || state == PlayerState.sprinting) {
      bob = sin(animationTime * 14.0) * 3.5;
    } else if (state == PlayerState.celebrating) {
      bob = sin(animationTime * 10.0) * 6.0 - 4.0; // Jump up and down
    } else if (state == PlayerState.falling) {
      bob = 14.0; // Laying on the ground
    } else if (state == PlayerState.frozen) {
      bob = 0.0;
    }

    canvas.save();
    canvas.translate(0, bob);

    // --- RENDER CHIBI PIECES ---
    if (StorageService.useSprites && _sprite != null) {
      // Rotate if falling
      final Paint spritePaint = Paint();
      if (state == PlayerState.frozen) {
        spritePaint.colorFilter = const ColorFilter.mode(Colors.cyanAccent, BlendMode.modulate);
      } else {
        // Blend team color into jersey
        spritePaint.colorFilter = ColorFilter.mode(team.primaryColor.withOpacity(0.7), BlendMode.color);
      }
      
      _sprite!.render(
        canvas,
        position: Vector2.zero(),
        size: size,
        overridePaint: spritePaint,
      );
    } else {
      // (Sizes: Head ≈ 55% of height, Body ≈ 35%, Feet ≈ 10%)
      final double headSize = 22.0;
      final double bodyW = 20.0;
      final double bodyH = 16.0;

      final double centerX = size.x / 2;
      
      // Fall animation rotation
      if (state == PlayerState.falling) {
        canvas.translate(centerX, size.y / 2);
        canvas.rotate(pi / 2);
        canvas.translate(-centerX, -size.y / 2);
      }

      // Draw active power aura (Shield/Speed)
      if (hasShield) {
        final shieldPaint = Paint()
          ..color = Colors.purple.withOpacity(0.3)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(centerX, 20), 24.0, shieldPaint);
      }

      // Frozen visual tint
      Paint bodyPaint = Paint()..color = team.primaryColor;
      Paint skinPaint = Paint()..color = const Color(0xFFFDBA74); // Peach skin
      Paint feetPaint = Paint()..color = team.secondaryColor;
      Paint hairPaint = Paint()..color = Colors.brown;

      if (state == PlayerState.frozen) {
        bodyPaint = Paint()..color = Colors.cyanAccent.withOpacity(0.8);
        skinPaint = Paint()..color = Colors.blue.shade100;
        feetPaint = Paint()..color = Colors.cyan.shade800;
        hairPaint = Paint()..color = Colors.blue;
      }

      // 4. Draw Feet
      if (state != PlayerState.falling) {
        final double footOffset = (state == PlayerState.running || state == PlayerState.sprinting)
            ? sin(animationTime * 14.0) * 6.0
            : 0.0;
        // Left foot
        canvas.drawCircle(Offset(centerX - 6, size.y - 6 + footOffset), 4.5, feetPaint);
        // Right foot
        canvas.drawCircle(Offset(centerX + 6, size.y - 6 - footOffset), 4.5, feetPaint);
      }

      // 5. Draw Body (Jersey)
      final Rect bodyRect = Rect.fromCenter(
        center: Offset(centerX, 28),
        width: bodyW,
        height: bodyH,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)), bodyPaint);

      // Draw secondary collar/details on shirt
      final detailPaint = Paint()..color = team.secondaryColor;
      canvas.drawRect(Rect.fromLTWH(centerX - 4, 20, 8, 4), detailPaint);

      // Draw jersey number (behind or center depending on orientation)
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${model.number}',
          style: TextStyle(
            color: team.textColor,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(centerX - textPainter.width / 2, 24 - textPainter.height / 2),
      );

      // 6. Draw Head (large)
      final double headY = 12.0;
      canvas.drawCircle(Offset(centerX, headY), headSize / 2, skinPaint);
      
      // Draw Hair
      final Rect hairRect = Rect.fromLTWH(centerX - headSize/2, headY - headSize/2, headSize, 6);
      canvas.drawRRect(RRect.fromRectAndRadius(hairRect, const Radius.circular(3)), hairPaint);

      // Eyes looking towards facing direction
      final eyePaint = Paint()..color = Colors.black;
      final double lookX = facingDir.x.sign * 3;
      final double lookY = facingDir.y.sign * 1.5;
      if (facingDir.x >= 0) {
        // Draw right-facing eyes
        canvas.drawCircle(Offset(centerX + 3 + lookX, headY + lookY), 1.8, eyePaint);
        canvas.drawCircle(Offset(centerX + 8 + lookX, headY + lookY), 1.8, eyePaint);
      } else {
        // Draw left-facing eyes
        canvas.drawCircle(Offset(centerX - 8 + lookX, headY + lookY), 1.8, eyePaint);
        canvas.drawCircle(Offset(centerX - 3 + lookX, headY + lookY), 1.8, eyePaint);
      }
    }
    canvas.restore();
  }
}
