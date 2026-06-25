import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import '../widgets/custom_dialog.dart';
import 'main_menu.dart';
import 'game_screen.dart';

class MatchResultOverlay extends StatelessWidget {
  final PixelKickGame game;

  const MatchResultOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final scoreA = game.matchManager.scoreA;
    final scoreB = game.matchManager.scoreB;
    final won = scoreA > scoreB;

    return Container(
      color: Colors.black87,
      child: Center(
        child: CustomDialog(
          title: won ? '¡VICTORIA!' : 'FIN DEL PARTIDO',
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
              
              // Stats breakdown comparison
              _buildResultStatRow('Posesión', '${game.statsManager.getPossessionPercentageA().toInt()}%', '${(100 - game.statsManager.getPossessionPercentageA()).toInt()}%'),
              _buildResultStatRow('Disparos', '${game.statsManager.shotsA}', '${game.statsManager.shotsB}'),
              _buildResultStatRow('Pases Completos', '${game.statsManager.passesCompletedA} / ${game.statsManager.passesA}', '${game.statsManager.passesCompletedB} / ${game.statsManager.passesB}'),
              _buildResultStatRow('Precisión de Pase', '${game.statsManager.getPassAccuracyA().toInt()}%', '${game.statsManager.getPassAccuracyB().toInt()}%'),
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
              child: const Text('MENÚ'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentNeonGreen),
              onPressed: () {
                game.overlays.remove('MatchResultScreen');
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => GameScreen(config: game.matchConfig)),
                );
              },
              child: const Text('VOLVER A JUGAR'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultStatRow(String label, String valA, String valB) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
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
