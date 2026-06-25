import 'package:flame/components.dart';
import '../components/player.dart';
import '../components/ball.dart';
import '../../config/constants.dart';
import '../managers/match.dart';

class PhysicsSystem {
  final MatchManager matchManager;

  PhysicsSystem({required this.matchManager});

  void update(double dt, List<PlayerComponent> players, BallComponent ball) {
    if (matchManager.phase != MatchPhase.playing) return;

    // Check possession capture
    if (!ball.isPossessed) {
      for (final player in players) {
        if (player.state == PlayerState.falling || player.state == PlayerState.frozen) continue;

        // Ball must be near ground to be controlled
        if (ball.z < 18.0) {
          final double dist = player.position.distanceTo(ball.position);
          if (dist < 22.0) {
            // Take possession
            ball.isPossessed = true;
            ball.possessorId = player.model.id;
            matchManager.possessingPlayerId = player.model.id;
            matchManager.isTeamAPossession = player.isTeamA;
            break;
          }
        }
      }
    } else {
      // Ball is possessed. Align it to the front of the possessing player
      final PlayerComponent? possessor = _getPlayerById(players, ball.possessorId);
      if (possessor != null) {
        if (possessor.state == PlayerState.falling || possessor.state == PlayerState.frozen) {
          // Lose possession if player fell or froze
          ball.isPossessed = false;
          ball.possessorId = null;
        } else {
          // Keep ball positioned in front of player
          final Vector2 offset = possessor.facingDir.normalized() * 16.0;
          ball.position = possessor.position + offset;
          ball.velocity = possessor.velocity;
          ball.z = 0.0;
        }
      }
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
