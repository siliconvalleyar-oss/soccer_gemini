import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import '../../config/constants.dart';

class GoalReplayOverlay extends StatelessWidget {
  final PixelKickGame game;

  const GoalReplayOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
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
                color: AppTheme.cardBg.withOpacity(0.95),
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
}
