import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import '../widgets/custom_dialog.dart';
import 'main_menu.dart';

class PauseOverlay extends StatelessWidget {
  final PixelKickGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: CustomDialog(
          title: 'JUEGO EN PAUSA',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'El partido ha sido detenido temporalmente.',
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
}
