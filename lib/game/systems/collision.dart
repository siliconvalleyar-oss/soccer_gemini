import 'package:flame/components.dart';
import 'dart:math';
import '../components/player.dart';
import '../components/ball.dart';
import '../../config/constants.dart';
import '../managers/match.dart';
import '../../services/audio.dart';
import '../../config/assets_paths.dart';

class CollisionSystem {
  final MatchManager matchManager;

  CollisionSystem({required this.matchManager});

  void update(double dt, List<PlayerComponent> players, BallComponent ball) {
    if (matchManager.phase != MatchPhase.playing) return;

    // 1. Tackle Collisions (Sliding player hitting ball possessor)
    if (ball.isPossessed && ball.possessorId != null) {
      final PlayerComponent? possessor = _getPlayerById(players, ball.possessorId);
      if (possessor != null) {
        for (final attacker in players) {
          if (attacker.isTeamA == possessor.isTeamA) continue; // Same team
          if (attacker.state != PlayerState.tackling) continue; // Must be sliding/tackling

          final double dist = attacker.position.distanceTo(possessor.position);
          if (dist < 26.0) {
            // Collision! Attacker successfully tackles possessor.
            possessor.fall(); // Possessor falls
            
            // Release ball
            ball.isPossessed = false;
            ball.possessorId = null;

            // Roll ball away in tackle direction with a bit of height
            final Vector2 randomDir = Vector2(
              attacker.facingDir.x + (Random().nextDouble() - 0.5) * 0.4,
              attacker.facingDir.y + (Random().nextDouble() - 0.5) * 0.4,
            ).normalized();
            
            ball.velocity = randomDir * 180.0;
            ball.zSpeed = 60.0; // lob slightly
            
            AudioService.instance.playSfx(AssetPaths.tackle);
            break;
          }
        }
      }
    }

    // 2. Goal scoring collision checks
    _checkGoals(ball);
  }

  void _checkGoals(BallComponent ball) {
    final double halfHeight = GameConstants.fieldHeight / 2;
    final double goalTop = halfHeight - GameConstants.goalHeight / 2;
    final double goalBottom = halfHeight + GameConstants.goalHeight / 2;

    // Left Goal
    if (ball.position.x < 0 && ball.position.y > goalTop && ball.position.y < goalBottom) {
      // Goal for Team B (Right team scoring on left goal)
      matchManager.scoreGoalForB();
      AudioService.instance.playSfx(AssetPaths.goal);
    }
    // Right Goal
    else if (ball.position.x > GameConstants.fieldWidth && ball.position.y > goalTop && ball.position.y < goalBottom) {
      // Goal for Team A (Left team scoring on right goal)
      matchManager.scoreGoalForA();
      AudioService.instance.playSfx(AssetPaths.goal);
    }
  }

  PlayerComponent? _getPlayerById(List<PlayerComponent> players, String? id) {
    if (id == null) return null;
    for (final player in players) {
      if (player.model.id == id) return player;
    }
    return null;
  }
}
