import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../../config/constants.dart';
import '../themes/app_theme.dart';

class Minimap extends StatelessWidget {
  final PixelKickGame game;
  final double width;
  final double height;

  const Minimap({
    super.key,
    required this.game,
    this.width = 160.0,
    this.height = 100.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.8), // slate 800
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24, width: 1.5),
      ),
      child: CustomPaint(
        painter: _MinimapPainter(game: game),
      ),
    );
  }
}

class _MinimapPainter extends CustomPainter {
  final PixelKickGame game;

  _MinimapPainter({required this.game});

  @override
  void paint(Canvas canvas, Size size) {
    final double fieldW = GameConstants.fieldWidth;
    final double fieldH = GameConstants.fieldHeight;

    // Draw field boundary line
    final linePaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), linePaint);
    
    // Draw center circle and line
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), linePaint);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.height * 0.15, linePaint);

    // Scaling helpers
    double scaleX(double x) => (x / fieldW) * size.width;
    double scaleY(double y) => (y / fieldH) * size.height;

    // Draw Players
    for (final player in game.players) {
      final Color color = player.isTeamA ? game.matchConfig.teamA.primaryColor : game.matchConfig.teamB.primaryColor;
      
      final playerPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(scaleX(player.position.x), scaleY(player.position.y)),
        2.5,
        playerPaint,
      );
    }

    // Draw Ball (White pulsing dot)
    final ballPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(scaleX(game.ball.position.x), scaleY(game.ball.position.y)),
      3.0,
      ballPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
