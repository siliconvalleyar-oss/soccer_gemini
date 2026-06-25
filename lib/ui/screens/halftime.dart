import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import '../widgets/custom_dialog.dart';

class HalftimeOverlay extends StatelessWidget {
  final PixelKickGame game;

  const HalftimeOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: CustomDialog(
          title: 'ENTRETIEMPO',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Resumen de Estadísticas de la primera mitad.',
                style: TextStyle(color: AppTheme.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _buildHalftimeStatRow('Posesión', '${game.statsManager.getPossessionPercentageA().toInt()}%', '${(100 - game.statsManager.getPossessionPercentageA()).toInt()}%'),
              _buildHalftimeStatRow('Disparos', '${game.statsManager.shotsA}', '${game.statsManager.shotsB}'),
              _buildHalftimeStatRow('Pases', '${game.statsManager.passesA}', '${game.statsManager.passesB}'),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentNeonGreen),
              onPressed: () {
                game.overlays.remove('HalftimeScreen');
                game.resumeEngine();
              },
              child: const Text('SEGUNDO TIEMPO'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHalftimeStatRow(String label, String valA, String valB) {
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
