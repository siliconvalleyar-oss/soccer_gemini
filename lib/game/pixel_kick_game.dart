import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../models/match_config.dart';
import '../models/player_model.dart';
import 'components/field.dart';
import 'components/stadium.dart';
import 'components/goal.dart';
import 'components/ball.dart';
import 'components/player.dart';
import 'managers/match.dart';
import 'managers/power.dart';
import 'managers/scene.dart';
import 'managers/stats.dart';
import 'systems/physics.dart';
import 'systems/collision.dart';
import 'systems/ai.dart';
import 'systems/particle.dart';
import 'systems/audio.dart';
import '../services/input.dart';
import '../services/audio.dart';
import '../config/constants.dart';
import '../models/power.dart';

class PixelKickGame extends FlameGame with KeyboardEvents {
  final MatchConfig matchConfig;

  // Game Managers
  late MatchManager matchManager;
  late PowerManager powerManager;
  late SceneManager sceneManager;
  late StatsManager statsManager;

  // Systems
  late PhysicsSystem physicsSystem;
  late CollisionSystem collisionSystem;
  late AISystem aiSystem;
  late AudioSystem audioSystem;

  // Core Components
  late FieldComponent field;
  late StadiumComponent stadium;
  late GoalComponent goalLeft;
  late GoalComponent goalRight;
  late BallComponent ball;
  late ParticleSystemComponent particleSystem;

  final List<PlayerComponent> players = [];
  PlayerComponent? activeUserPlayer;

  double _postGoalTimer = 0.0;
  bool _initialized = false;

  PixelKickGame({required this.matchConfig}) {
    matchManager = MatchManager(config: matchConfig);
    powerManager = PowerManager(matchManager: matchManager);
    sceneManager = SceneManager();
    statsManager = StatsManager();

    physicsSystem = PhysicsSystem(matchManager: matchManager);
    collisionSystem = CollisionSystem(matchManager: matchManager);
    aiSystem = AISystem(matchManager: matchManager);
    audioSystem = AudioSystem(matchManager: matchManager);
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // 1. Add Stadium
    stadium = StadiumComponent();
    await add(stadium);

    // 2. Add Pitch Field
    field = FieldComponent();
    await add(field);

    // 3. Add Goals
    goalLeft = GoalComponent(isLeft: true);
    goalRight = GoalComponent(isLeft: false);
    await add(goalLeft);
    await add(goalRight);

    // 4. Add Ball
    ball = BallComponent();
    await add(ball);

    // 5. Add Particle System
    particleSystem = ParticleSystemComponent();
    await add(particleSystem);

    // 6. Spawn Teams
    _spawnPlayers();

    // 7. Setup camera
    camera.viewfinder.anchor = Anchor.center;
    camera.viewfinder.zoom = 1.0;

    _initialized = true;
    _setupInitialKickoff();
  }

  void _spawnPlayers() {
    // 6 vs 6 positions configuration
    final List<Map<String, dynamic>> formations = [
      {'role': PlayerRole.goalkeeper, 'number': 1, 'x': 0.93, 'y': 0.5},
      {'role': PlayerRole.defender, 'number': 2, 'x': 0.72, 'y': 0.3},
      {'role': PlayerRole.defender, 'number': 4, 'x': 0.72, 'y': 0.7},
      {'role': PlayerRole.midfielder, 'number': 8, 'x': 0.45, 'y': 0.5},
      {'role': PlayerRole.forward, 'number': 10, 'x': 0.20, 'y': 0.3},
      {'role': PlayerRole.forward, 'number': 9, 'x': 0.20, 'y': 0.7},
    ];

    // Spawn Team A (User side: starts on the left)
    for (int i = 0; i < formations.length; i++) {
      final form = formations[i];
      final roster = matchConfig.teamA.players;
      final PlayerModel? pModel = (roster != null && roster.length > i) ? (roster[i] as PlayerModel) : null;

      final model = PlayerModel(
        id: 'teamA_$i',
        name: pModel?.name ?? 'Player A$i',
        number: pModel?.number ?? form['number'],
        teamId: matchConfig.teamA.id,
        role: form['role'],
        speedStat: pModel?.speedStat ?? (0.9 + (i * 0.05)),
        startXRatio: form['x'],
        startYRatio: form['y'],
      );
      final player = PlayerComponent(
        model: model,
        team: matchConfig.teamA,
        isTeamA: true,
      );
      players.add(player);
      add(player);
    }

    // Spawn Team B (CPU side: starts on the right)
    for (int i = 0; i < formations.length; i++) {
      final form = formations[i];
      final roster = matchConfig.teamB.players;
      final PlayerModel? pModel = (roster != null && roster.length > i) ? (roster[i] as PlayerModel) : null;

      final model = PlayerModel(
        id: 'teamB_$i',
        name: pModel?.name ?? 'Player B$i',
        number: pModel?.number ?? form['number'],
        teamId: matchConfig.teamB.id,
        role: form['role'],
        speedStat: pModel?.speedStat ?? (0.9 + (i * 0.05)),
        startXRatio: form['x'],
        startYRatio: form['y'],
      );
      final player = PlayerComponent(
        model: model,
        team: matchConfig.teamB,
        isTeamA: false,
      );
      players.add(player);
      add(player);
    }

    _selectClosestPlayerToBall();
  }

  void _setupInitialKickoff() {
    ball.resetPosition();
    for (final player in players) {
      player.resetToStart(GameConstants.fieldWidth, GameConstants.fieldHeight);
    }
    matchManager.resetKickoff();
    _selectClosestPlayerToBall();
  }

  void _selectClosestPlayerToBall() {
    // Select closest Team A outfield player to the ball to be controlled by the user
    PlayerComponent? closest;
    double minDist = double.infinity;

    for (final p in players) {
      if (p.isTeamA && p.model.role != PlayerRole.goalkeeper && p.state != PlayerState.falling && p.state != PlayerState.frozen) {
        p.isUserControlled = false;
        final d = p.position.distanceTo(ball.position);
        if (d < minDist) {
          minDist = d;
          closest = p;
        }
      }
    }

    if (closest != null) {
      activeUserPlayer = closest;
      closest.isUserControlled = true;
    }
  }

  @override
  void update(double dt) {
    if (!_initialized) return;

    super.update(dt);
    
    // Update managers
    matchManager.update(dt);
    sceneManager.update(dt);

    // Apply power effects to active components
    _applyPowerUpModifiers();

    // Check state transitions
    if (matchManager.phase == MatchPhase.goalScored) {
      _postGoalTimer += dt;
      
      // Spawn confetti particles at goal scorer
      if (_postGoalTimer < 1.5) {
        final double goalX = ball.position.x < GameConstants.fieldWidth / 2 ? 0.0 : GameConstants.fieldWidth;
        particleSystem.spawnConfetti(Vector2(goalX, GameConstants.fieldHeight / 2), 5);
      }

      if (_postGoalTimer >= 3.0) {
        _postGoalTimer = 0.0;
        _setupInitialKickoff();
      }
      return;
    }

    // Run active gameplay systems
    physicsSystem.update(dt, players, ball);
    collisionSystem.update(dt, players, ball);
    aiSystem.update(dt, players, ball);
    audioSystem.update(dt);

    // Auto switch user control to teammate closest to ball if not possessing
    if (!ball.isPossessed && activeUserPlayer?.state != PlayerState.tackling) {
      _selectClosestPlayerToBall();
    }

    // Apply speed particles when sprinting
    for (final p in players) {
      if (p.state == PlayerState.sprinting) {
        particleSystem.spawnSpeedLines(p.position, p.facingDir, 1);
      }
    }

    // Check custom UI input trigger actions
    _handleButtonInputs();

    // Track possession times
    if (ball.isPossessed) {
      statsManager.updatePossession(dt, matchManager.isTeamAPossession);
    }

    // Dynamic Camera following the ball
    _updateCamera(dt);
  }

  void _applyPowerUpModifiers() {
    // Sync power modifications to components
    // Power Type modifiers
    final isPowerAActive = matchManager.activePowerA != null;
    final isPowerBActive = matchManager.activePowerB != null;

    for (final p in players) {
      if (p.isTeamA) {
        p.speedBoost = isPowerAActive && matchManager.activePowerA == PowerType.speedBoost.name;
        p.hasShield = isPowerAActive && matchManager.activePowerA == PowerType.shield.name;
        
        // Freeze teammates of opponent if power is freeze
        if (isPowerBActive && matchManager.activePowerB == PowerType.freeze.name) {
          if (p.model.role != PlayerRole.goalkeeper) {
            p.freeze(4.0);
          }
        }
      } else {
        p.speedBoost = isPowerBActive && matchManager.activePowerB == PowerType.speedBoost.name;
        p.hasShield = isPowerBActive && matchManager.activePowerB == PowerType.shield.name;

        if (isPowerAActive && matchManager.activePowerA == PowerType.freeze.name) {
          if (p.model.role != PlayerRole.goalkeeper) {
            p.freeze(4.0);
          }
        }
      }
    }

    // Super shot visual trace
    if (ball.velocity.length > 380.0) {
      final Color traceColor = matchManager.isTeamAPossession ? matchConfig.teamA.primaryColor : matchConfig.teamB.primaryColor;
      particleSystem.spawnFireTrail(ball.position, traceColor, 2);
    }
  }

  void _handleButtonInputs() {
    final input = InputService.instance;
    final user = activeUserPlayer;
    if (user == null || user.state == PlayerState.falling || user.state == PlayerState.frozen) return;

    // Kicking / Shooting controls
    if (ball.isPossessed && ball.possessorId == user.model.id) {
      if (input.isPassPressed) {
        input.isPassPressed = false; // Reset trigger
        _executePass(user);
      } else if (input.isShootPressed) {
        input.isShootPressed = false; // Reset trigger
        _executeShot(user);
      }
    }
  }

  void _executePass(PlayerComponent user) {
    // Find closest teammate forward or in direction of joystick
    PlayerComponent? targetTeammate;
    double minAngle = double.infinity;

    for (final p in players) {
      if (p == user || !p.isTeamA || p.model.role == PlayerRole.goalkeeper || p.state == PlayerState.falling) continue;
      
      final Vector2 toTeammate = p.position - user.position;
      final double angle = user.facingDir.angleTo(toTeammate);
      if (angle < minAngle && angle < pi / 3) { // 60 degrees cone
        minAngle = angle;
        targetTeammate = p;
      }
    }

    final Vector2 dir = targetTeammate != null 
        ? (targetTeammate.position - user.position).normalized()
        : user.facingDir.normalized();

    final double speed = targetTeammate != null ? user.position.distanceTo(targetTeammate.position) * 1.5 : 280.0;
    
    ball.kick(dir, speed.clamp(180.0, 350.0), 10.0);
    statsManager.trackPass(true, targetTeammate != null);
  }

  void _executeShot(PlayerComponent user) {
    // Shoot towards the opponent's goal center (x = GameConstants.fieldWidth)
    final double targetX = GameConstants.fieldWidth;
    
    // Add small random vertical deviation for goalkeeper challenge
    final double targetY = GameConstants.fieldHeight / 2 + (Random().nextDouble() - 0.5) * GameConstants.goalHeight * 0.7;
    final Vector2 target = Vector2(targetX, targetY);
    
    final Vector2 dir = (target - user.position).normalized();
    
    double shotSpeed = 440.0;
    double lobHeight = 35.0;

    // Apply super shot modifier
    if (matchManager.activePowerA == PowerType.superShot.name) {
      shotSpeed = 680.0;
      lobHeight = 70.0;
    }

    ball.kick(dir, shotSpeed, lobHeight);
    statsManager.trackShot(true);
  }

  void _updateCamera(double dt) {
    final Vector2 targetCameraPos = ball.position;
    
    // Keep camera bounded within stadium size
    final double minCamX = 0;
    final double maxCamX = GameConstants.fieldWidth;
    final double minCamY = 0;
    final double maxCamY = GameConstants.fieldHeight;

    final double targetX = targetCameraPos.x.clamp(minCamX, maxCamX);
    final double targetY = targetCameraPos.y.clamp(minCamY, maxCamY);

    camera.viewfinder.position = Vector2(
      camera.viewfinder.position.x + (targetX - camera.viewfinder.position.x) * 4 * dt,
      camera.viewfinder.position.y + (targetY - camera.viewfinder.position.y) * 4 * dt,
    );

    // Dynamic zoom based on ball's proximity to goal areas
    final double goalZoneSize = GameConstants.fieldWidth * 0.25;
    if (ball.position.x < goalZoneSize || ball.position.x > GameConstants.fieldWidth - goalZoneSize) {
      sceneManager.targetZoom = 1.25; // Zoom in for details
    } else {
      sceneManager.targetZoom = 0.95; // Zoom out to see broad play
    }

    camera.viewfinder.zoom = sceneManager.currentZoom;
  }

  // Keyboard mapping for PC / Web play
  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (!_initialized) return KeyEventResult.ignored;

    final isKeyDown = event is KeyDownEvent;
    
    // Reset joystick state
    Offset delta = Offset.zero;
    if (keysPressed.contains(LogicalKeyboardKey.arrowUp) || keysPressed.contains(LogicalKeyboardKey.keyW)) {
      delta = Offset(delta.dx, -1.0);
    }
    if (keysPressed.contains(LogicalKeyboardKey.arrowDown) || keysPressed.contains(LogicalKeyboardKey.keyS)) {
      delta = Offset(delta.dx, 1.0);
    }
    if (keysPressed.contains(LogicalKeyboardKey.arrowLeft) || keysPressed.contains(LogicalKeyboardKey.keyA)) {
      delta = Offset(-1.0, delta.dy);
    }
    if (keysPressed.contains(LogicalKeyboardKey.arrowRight) || keysPressed.contains(LogicalKeyboardKey.keyD)) {
      delta = Offset(1.0, delta.dy);
    }

    if (delta != Offset.zero) {
      InputService.instance.joystickDelta = delta.normalize();
      InputService.instance.isJoystickActive = true;
    } else {
      InputService.instance.joystickDelta = Offset.zero;
      InputService.instance.isJoystickActive = false;
    }

    // Sprint key (Shift)
    InputService.instance.isSprintPressed = keysPressed.contains(LogicalKeyboardKey.shiftLeft) || keysPressed.contains(LogicalKeyboardKey.shiftRight);

    // Kicking keys (Space = Pass, Enter = Shoot, Control = Power/Tackle)
    if (isKeyDown) {
      if (event.logicalKey == LogicalKeyboardKey.space) {
        InputService.instance.isPassPressed = true;
      } else if (event.logicalKey == LogicalKeyboardKey.keyF || event.logicalKey == LogicalKeyboardKey.enter) {
        InputService.instance.isShootPressed = true;
      } else if (event.logicalKey == LogicalKeyboardKey.keyQ) {
        InputService.instance.isPowerPressed = true;
      }
    } else if (event is KeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space) {
        InputService.instance.isPassPressed = false;
      } else if (event.logicalKey == LogicalKeyboardKey.keyF || event.logicalKey == LogicalKeyboardKey.enter) {
        InputService.instance.isShootPressed = false;
      } else if (event.logicalKey == LogicalKeyboardKey.keyQ) {
        InputService.instance.isPowerPressed = false;
      }
    }

    return KeyEventResult.handled;
  }
}

extension OffsetNormalize on Offset {
  Offset normalize() {
    final double len = sqrt(dx * dx + dy * dy);
    if (len == 0) return Offset.zero;
    return Offset(dx / len, dy / len);
  }
}
