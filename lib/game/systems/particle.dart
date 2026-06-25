import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class GameParticle {
  Vector2 position;
  Vector2 velocity;
  Color color;
  double size;
  double lifeTime;
  double maxLifeTime;
  double angle = 0.0;
  double angularSpeed = 0.0;

  GameParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.maxLifeTime,
  })  : lifeTime = maxLifeTime,
        angle = Random().nextDouble() * pi * 2,
        angularSpeed = (Random().nextDouble() - 0.5) * 10.0;

  void update(double dt) {
    position += velocity * dt;
    lifeTime -= dt;
    angle += angularSpeed * dt;
  }

  bool get isDead => lifeTime <= 0;
}

class ParticleSystemComponent extends Component {
  final List<GameParticle> _particles = [];
  final Random _random = Random();

  void spawnConfetti(Vector2 origin, int count) {
    final List<Color> colors = [Colors.red, Colors.yellow, Colors.blue, Colors.green, Colors.pink, Colors.orange];
    for (int i = 0; i < count; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final speed = 80.0 + _random.nextDouble() * 220.0;
      _particles.add(
        GameParticle(
          position: origin.clone(),
          velocity: Vector2(cos(angle), sin(angle)) * speed,
          color: colors[_random.nextInt(colors.length)],
          size: 4.0 + _random.nextDouble() * 5.0,
          maxLifeTime: 1.5 + _random.nextDouble() * 1.5,
        ),
      );
    }
  }

  void spawnFireTrail(Vector2 origin, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final angle = pi + (Random().nextDouble() - 0.5) * 0.8; // backward direction approx
      final speed = 30.0 + _random.nextDouble() * 100.0;
      _particles.add(
        GameParticle(
          position: origin.clone(),
          velocity: Vector2(cos(angle), sin(angle)) * speed,
          color: color.withOpacity(0.9),
          size: 3.0 + _random.nextDouble() * 4.0,
          maxLifeTime: 0.4 + _random.nextDouble() * 0.5,
        ),
      );
    }
  }

  void spawnSpeedLines(Vector2 origin, Vector2 direction, int count) {
    for (int i = 0; i < count; i++) {
      final backDir = -direction.normalized();
      final angle = atan2(backDir.y, backDir.x) + (Random().nextDouble() - 0.5) * 0.4;
      final speed = 100.0 + _random.nextDouble() * 100.0;
      _particles.add(
        GameParticle(
          position: origin.clone() + Vector2((_random.nextDouble() - 0.5) * 10, (_random.nextDouble() - 0.5) * 10),
          velocity: Vector2(cos(angle), sin(angle)) * speed,
          color: Colors.white.withOpacity(0.6),
          size: 2.0 + _random.nextDouble() * 2.0,
          maxLifeTime: 0.3 + _random.nextDouble() * 0.3,
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Update and prune
    for (int i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.update(dt);
      if (p.isDead) {
        _particles.removeAt(i);
      }
    }
  }

  void render(Canvas canvas) {
    for (final p in _particles) {
      final opacity = (p.lifeTime / p.maxLifeTime).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(p.position.x, p.position.y);
      canvas.rotate(p.angle);
      
      // Draw rectangular confetti or round particles
      final sizeHalf = p.size / 2;
      canvas.drawRect(
        Rect.fromLTRB(-sizeHalf, -sizeHalf, sizeHalf, sizeHalf),
        paint,
      );
      canvas.restore();
    }
  }
}
