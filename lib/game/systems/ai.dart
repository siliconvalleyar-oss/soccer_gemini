import 'package:flame/components.dart';
import 'dart:math';
import '../components/player.dart';
import '../components/ball.dart';
import '../../config/constants.dart';
import '../managers/match.dart';
import '../../models/player_model.dart';

class AISystem {
  final MatchManager matchManager;
  final Random _random = Random();

  AISystem({required this.matchManager});

  void update(double dt, List<PlayerComponent> players, BallComponent ball) {
    if (matchManager.phase != MatchPhase.playing) {
      // In non-play states (goal scored, kickoff), players celebrate or stand idle
      for (final player in players) {
        if (player.isUserControlled) continue;
        if (matchManager.phase == MatchPhase.goalScored) {
          player.velocity = Vector2.zero();
          player.state = PlayerState.celebrating;
        } else {
          player.velocity = Vector2.zero();
          player.state = PlayerState.idle;
        }
      }
      return;
    }

    final double speed = GameConstants.playerBaseSpeed;

    // Find who currently has the ball
    PlayerComponent? ballPossessor;
    if (ball.isPossessed && ball.possessorId != null) {
      for (final p in players) {
        if (p.model.id == ball.possessorId) {
          ballPossessor = p;
          break;
        }
      }
    }

    for (final player in players) {
      // Skip user-controlled player and disabled states
      if (player.isUserControlled) continue;
      if (player.state == PlayerState.falling || player.state == PlayerState.frozen || player.state == PlayerState.tackling) {
        continue;
      }

      // Special Goalkeeper AI
      if (player.model.role == PlayerRole.goalkeeper) {
        _updateGoalkeeperAI(player, ball, speed);
        continue;
      }

      // Check if this player has the ball
      if (ballPossessor == player) {
        _updateBallCarrierAI(player, ball, speed, players);
        continue;
      }

      // If teammate has the ball, run forward to support
      if (ballPossessor != null && ballPossessor.isTeamA == player.isTeamA) {
        _updateAttackingSupportAI(player, ballPossessor, speed);
        continue;
      }

      // If opponent has the ball or ball is loose, determine if we should press or mark
      _updateDefensiveAI(player, ball, ballPossessor, players, speed);
    }
  }

  void _updateGoalkeeperAI(PlayerComponent keeper, BallComponent ball, double speed) {
    // Goalkeeper stays near their goal line
    final double goalLineX = keeper.isTeamA ? 35.0 : GameConstants.fieldWidth - 35.0;
    final double targetY = ball.position.y.clamp(
      (GameConstants.fieldHeight - GameConstants.goalHeight) / 2 + 10,
      (GameConstants.fieldHeight + GameConstants.goalHeight) / 2 - 10,
    );

    // If ball is very close in the box, GK rushes out
    final double distToBall = keeper.position.distanceTo(ball.position);
    final bool ballInBox = keeper.isTeamA 
        ? (ball.position.x < GameConstants.fieldWidth * 0.18) 
        : (ball.position.x > GameConstants.fieldWidth * 0.82);

    if (ballInBox && distToBall < 140.0 && !ball.isPossessed) {
      // Rush ball!
      final dir = (ball.position - keeper.position).normalized();
      keeper.velocity = dir * speed * 1.2;
    } else {
      // Track back to goal line and align with ball Y
      final Vector2 targetPos = Vector2(goalLineX, targetY);
      final Vector2 toTarget = targetPos - keeper.position;
      if (toTarget.length > 5.0) {
        keeper.velocity = toTarget.normalized() * speed * 0.9;
      } else {
        keeper.velocity = Vector2.zero();
      }
    }
  }

  void _updateBallCarrierAI(PlayerComponent carrier, BallComponent ball, double speed, List<PlayerComponent> allPlayers) {
    // Determine attacking goal target
    final double goalX = carrier.isTeamA ? GameConstants.fieldWidth : 0.0;
    final Vector2 goalCenter = Vector2(goalX, GameConstants.fieldHeight / 2);

    final double distToGoal = carrier.position.distanceTo(goalCenter);

    // 1. If close enough, SHOOT!
    if (distToGoal < 300.0) {
      carrier.state = PlayerState.shooting;
      
      // Calculate shoot vector slightly randomized
      final double randYOffset = (_random.nextDouble() - 0.5) * GameConstants.goalHeight * 0.7;
      final Vector2 target = Vector2(goalX, GameConstants.fieldHeight / 2 + randYOffset);
      final Vector2 dir = (target - carrier.position).normalized();
      
      // Kick the ball
      ball.kick(dir, 450.0, 40.0);
      carrier.velocity = Vector2.zero();
      return;
    }

    // 2. Otherwise dribble towards goal, unless blocked
    final Vector2 runDir = (goalCenter - carrier.position).normalized();
    
    // Check if opponent is directly in front
    bool opponentBlocking = false;
    for (final p in allPlayers) {
      if (p.isTeamA != carrier.isTeamA && p.state != PlayerState.falling && p.state != PlayerState.frozen) {
        final double dist = p.position.distanceTo(carrier.position);
        if (dist < 100.0) {
          // Check if opponent is forward in dribbling direction
          final Vector2 toOpponent = p.position - carrier.position;
          if (toOpponent.dot(runDir) > 0) {
            opponentBlocking = true;
            break;
          }
        }
      }
    }

    if (opponentBlocking && _random.nextDouble() < 0.4) {
      // Find teammate to pass to
      PlayerComponent? bestTeammate;
      double bestX = carrier.isTeamA ? -1.0 : 99999.0;

      for (final p in allPlayers) {
        if (p == carrier || p.isTeamA != carrier.isTeamA || p.model.role == PlayerRole.goalkeeper || p.state == PlayerState.falling) {
          continue;
        }
        // Teammate should be forward or open
        final double tx = p.position.x;
        final bool isMoreForward = carrier.isTeamA ? (tx > carrier.position.x) : (tx < carrier.position.x);
        if (isMoreForward) {
          bestTeammate = p;
          break;
        }
      }

      if (bestTeammate != null) {
        // Pass!
        final Vector2 passDir = (bestTeammate.position - carrier.position).normalized();
        ball.kick(passDir, 320.0, 20.0);
        carrier.velocity = Vector2.zero();
        return;
      }
    }

    // Default: dribble forward
    carrier.velocity = runDir * speed * carrier.model.speedStat;
  }

  void _updateAttackingSupportAI(PlayerComponent player, PlayerComponent carrier, double speed) {
    // Position ourselves slightly ahead and wider than the carrier
    final double targetX = carrier.isTeamA 
        ? min(carrier.position.x + 120.0, GameConstants.fieldWidth - 100.0)
        : max(carrier.position.x - 120.0, 100.0);
    
    // Spread vertically
    final double targetY = player.model.startYRatio * GameConstants.fieldHeight;
    final Vector2 targetPos = Vector2(targetX, targetY);

    final Vector2 toTarget = targetPos - player.position;
    if (toTarget.length > 20.0) {
      player.velocity = toTarget.normalized() * speed * player.model.speedStat;
    } else {
      player.velocity = Vector2.zero();
    }
  }

  void _updateDefensiveAI(PlayerComponent player, BallComponent ball, PlayerComponent? ballCarrier, List<PlayerComponent> allPlayers, double speed) {
    // If we are defensive/midfielder, check if we are the closest defender to the ball
    double minDistance = 99999.0;
    PlayerComponent? closestDefender;

    for (final p in allPlayers) {
      if (p.isTeamA == player.isTeamA && p.model.role != PlayerRole.goalkeeper && p.state != PlayerState.falling && p.state != PlayerState.frozen) {
        final double d = p.position.distanceTo(ball.position);
        if (d < minDistance) {
          minDistance = d;
          closestDefender = p;
        }
      }
    }

    if (closestDefender == player) {
      // Press the ball!
      final Vector2 dir = (ball.position - player.position).normalized();
      player.velocity = dir * speed * player.model.speedStat;

      // If very close to the ball carrier, slide tackle sometimes!
      if (ballCarrier != null && ballCarrier.isTeamA != player.isTeamA) {
        final double carrierDist = player.position.distanceTo(ballCarrier.position);
        if (carrierDist < 60.0 && _random.nextDouble() < 0.15) {
          player.tackle();
        }
      }
    } else {
      // Mark space: drift back towards defensive formation relative to ball position
      final double formationX = player.isTeamA 
          ? (GameConstants.fieldWidth / 2) * player.model.startXRatio
          : GameConstants.fieldWidth - (GameConstants.fieldWidth / 2) * player.model.startXRatio;
      
      // Shift slightly to follow ball Y
      final double targetY = (player.model.startYRatio * GameConstants.fieldHeight + ball.position.y) / 2;
      final Vector2 formationPos = Vector2(formationX, targetY);

      final Vector2 toFormation = formationPos - player.position;
      if (toFormation.length > 20.0) {
        player.velocity = toFormation.normalized() * speed * 0.85;
      } else {
        player.velocity = Vector2.zero();
      }
    }
  }
}
