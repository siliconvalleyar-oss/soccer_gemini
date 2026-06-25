import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../../game/managers/match.dart';
import '../../models/match_config.dart';
import '../widgets/hud_score.dart';
import '../widgets/hud_timer.dart';
import '../widgets/joystick.dart';
import '../widgets/action_buttons.dart';
import '../widgets/power_indicator.dart';
import '../widgets/minimap.dart';
import '../widgets/custom_dialog.dart';
import 'main_menu.dart';
import 'settings.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';

class GameScreen extends StatefulWidget {
  final MatchConfig config;

  const GameScreen({super.key, required this.config});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late PixelKickGame _game;

  @override
  void initState() {
    super.initState();
    _game = PixelKickGame(matchConfig: widget.config);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // The Game Widget itself
          GameWidget<PixelKickGame>(
            game: _game,
            overlayBuilderMap: {
              'PauseMenu': (context, game) => _buildPauseOverlay(context, game),
              'GoalAlert': (context, game) => _buildGoalAlertOverlay(context, game),
              'HalftimeScreen': (context, game) => _buildHalftimeOverlay(context, game),
              'MatchResultScreen': (context, game) => _buildMatchResultOverlay(context, game),
            },
          ),
          
          // HUD Layout Overlay (Drawn directly on top, listening to game updates via custom widget builders)
          _buildHUDOverlay(),
        ],
      ),
    );
  }

  Widget _buildHUDOverlay() {
    return StreamBuilder<void>(
      stream: Stream.periodic(const Duration(milliseconds: 100)), // Periodic refresh for HUD states
      builder: (context, snapshot) {
        // Safe check if game loaded
        if (!_game.isLoaded) return const SizedBox.shrink();

        final isPaused = _game.paused;
        final phase = _game.matchManager.phase;

        // Don't show controls when paused or match ended
        if (isPaused || phase == MatchPhase.fullTime || phase == MatchPhase.penalties) {
          return const SizedBox.shrink();
        }

        // Overlay builders based on phase state
        if (phase == MatchPhase.goalScored) {
          if (!_game.overlays.contains('GoalAlert')) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _game.overlays.add('GoalAlert');
            });
          }
        } else {
          if (_game.overlays.contains('GoalAlert')) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _game.overlays.remove('GoalAlert');
            });
          }
        }

        if (phase == MatchPhase.fullTime || phase == MatchPhase.penalties) {
          if (!_game.overlays.contains('MatchResultScreen')) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _game.overlays.add('MatchResultScreen');
            });
          }
        }

        return Positioned.fill(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Stack(
                children: [
                  // 1. Top HUD: Score & Time & Pause button
                  Align(
                    alignment: Alignment.topCenter,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        HudScore(game: _game),
                        HudTimer(game: _game),
                        IconButton(
                          icon: const Icon(Icons.pause_circle_filled, color: Colors.white, size: 36),
                          onPressed: () {
                            _game.pauseEngine();
                            _game.overlays.add('PauseMenu');
                          },
                        ),
                      ],
                    ),
                  ),

                  // 2. Bottom HUD: Controls & Indicators
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Left: Joystick & Power Bar
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PowerIndicator(game: _game),
                            const SizedBox(height: 12),
                            const VirtualJoystick(),
                          ],
                        ),

                        // Center: Tactical Minimap radar
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Minimap(game: _game),
                        ),

                        // Right: Action Buttons (Pass/Shoot/Tackle)
                        const ActionButtons(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- OVERLAYS DEFINITIONS ---

  Widget _buildPauseOverlay(BuildContext context, PixelKickGame game) {
    return Container(
      color: Colors.black70,
      child: Center(
        child: CustomDialog(
          title: 'Partido Pausado',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                '¿Deseas reanudar el juego o volver al menú principal?',
                style: TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white24),
              onPressed: () {
                game.overlays.remove('PauseMenu');
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const MainMenuScreen()),
                );
              },
              child: const Text('SALIR'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentNeonGreen),
              onPressed: () {
                game.overlays.remove('PauseMenu');
                game.resumeEngine();
              },
              child: const Text('REANUDAR'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalAlertOverlay(BuildContext context, PixelKickGame game) {
    // Determine who scored
    final bool isGoalA = game.ball.position.x > GameConstants.fieldWidth;
    final String scoringTeam = isGoalA ? game.matchConfig.teamA.name : game.matchConfig.teamB.name;
    final Color accentColor = isGoalA ? game.matchConfig.teamA.primaryColor : game.matchConfig.teamB.primaryColor;

    return Container(
      color: Colors.black45,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
              decoration: BoxDecoration(
                color: AppTheme.cardBg.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentColor, width: 3.5),
                boxShadow: [
                  BoxShadow(color: accentColor.withOpacity(0.4), blurRadius: 30, spreadRadius: 3),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '¡GOOOOL!',
                    style: AppTypography.titleHuge.copyWith(
                      fontSize: 48,
                      fontStyle: FontStyle.italic,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    scoringTeam.toUpperCase(),
                    style: AppTypography.headerSport.copyWith(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHalftimeOverlay(BuildContext context, PixelKickGame game) {
    return const SizedBox.shrink(); // Left empty as halftime handles transitions procedurally
  }

  Widget _buildMatchResultOverlay(BuildContext context, PixelKickGame game) {
    final scoreA = game.matchManager.scoreA;
    final scoreB = game.matchManager.scoreB;
    final won = scoreA > scoreB;

    return Container(
      color: Colors.black87,
      child: Center(
        child: CustomDialog(
          title: won ? '¡Victoria!' : 'Fin del Partido',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Marcador Final\n${game.matchConfig.teamA.name} $scoreA - $scoreB ${game.matchConfig.teamB.name}',
                style: AppTypography.titleMedium.copyWith(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const Divider(color: Colors.white24),
              const SizedBox(height: 10),
              
              // Simple Stats summary comparison display
              _buildResultStatRow('Disparos', '${game.statsManager.shotsA}', '${game.statsManager.shotsB}'),
              _buildResultStatRow('Pases Totales', '${game.statsManager.passesA}', '${game.statsManager.passesB}'),
              _buildResultStatRow('Precisión de pase', '${game.statsManager.getPassAccuracyA().toInt()}%', '${game.statsManager.getPassAccuracyB().toInt()}%'),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white24),
              onPressed: () {
                game.overlays.remove('MatchResultScreen');
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const MainMenuScreen()),
                );
              },
              child: const Text('MENÚ PRINCIPAL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentNeonGreen),
              onPressed: () {
                game.overlays.remove('MatchResultScreen');
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => GameScreen(config: widget.config)),
                );
              },
              child: const Text('REPETIR'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultStatRow(String label, String valA, String valB) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(valA, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          Text(valB, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
