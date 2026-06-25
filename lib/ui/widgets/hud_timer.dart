import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';

class HudTimer extends StatelessWidget {
  final PixelKickGame game;

  const HudTimer({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final double remaining = game.matchManager.matchTimeRemaining;
    final int minutes = (remaining / 60).floor();
    final int seconds = (remaining % 60).floor();
    final String timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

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
          const Icon(Icons.timer_sharp, color: AppTheme.accentNeonCyan, size: 18),
          const SizedBox(width: 8),
          Text(
            timeStr,
            style: AppTypography.digitMedium.copyWith(
              color: AppTheme.accentNeonCyan,
              shadows: [
                Shadow(color: AppTheme.accentNeonCyan.withOpacity(0.4), blurRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
