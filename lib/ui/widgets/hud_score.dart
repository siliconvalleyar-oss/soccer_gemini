import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';

class HudScore extends StatelessWidget {
  final PixelKickGame game;

  const HudScore({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final manager = game.matchManager;
    final teamA = manager.config.teamA;
    final teamB = manager.config.teamB;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBg.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Team A Color box + Name
          _buildTeamBadge(teamA, true),
          
          const SizedBox(width: 12),
          
          // Score area
          Text(
            '${manager.scoreA}',
            style: AppTypography.digitLarge.copyWith(
              color: teamA.primaryColor,
              shadows: [
                Shadow(color: teamA.primaryColor.withOpacity(0.5), blurRadius: 8),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              ':',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          
          Text(
            '${manager.scoreB}',
            style: AppTypography.digitLarge.copyWith(
              color: teamB.primaryColor,
              shadows: [
                Shadow(color: teamB.primaryColor.withOpacity(0.5), blurRadius: 8),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Team B Badge
          _buildTeamBadge(teamB, false),
        ],
      ),
    );
  }

  Widget _buildTeamBadge(dynamic team, bool isLeft) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isLeft) const SizedBox(width: 8),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: team.primaryColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
        if (isLeft) const SizedBox(width: 8),
        Text(
          team.shortName,
          style: AppTypography.headerSport,
        ),
      ],
    );
  }
}
