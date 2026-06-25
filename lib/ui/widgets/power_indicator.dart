import 'package:flutter/material.dart';
import '../../game/pixel_kick_game.dart';
import '../../models/power.dart';
import '../themes/app_theme.dart';

class PowerIndicator extends StatelessWidget {
  final PixelKickGame game;

  const PowerIndicator({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final manager = game.matchManager;
    final energy = manager.energyA;
    final activePowerName = manager.activePowerA;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Energy Meter label
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 18),
            const SizedBox(width: 4),
            Text(
              'ENERGÍA: ${energy.toInt()}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Glowing progress bar
        Container(
          width: 200,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.white12,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white24),
          ),
          child: Stack(
            children: [
              // Progress Fill
              FractionallySizedBox(
                widthFactor: energy / 100.0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(
                      colors: [Colors.amber, Colors.orangeAccent],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.5),
                        blurRadius: 4,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Active Power status overlay
        if (activePowerName != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purpleAccent.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flash_on, color: Colors.purpleAccent, size: 14),
                const SizedBox(width: 4),
                Text(
                  'ACTIVO: $activePowerName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
        else
          // Show quick activate buttons if energy >= 40
          Row(
            children: Power.list.map((p) {
              final bool canActivate = energy >= 40.0;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: InkWell(
                  onTap: canActivate
                      ? () => game.powerManager.activatePower(true, p.type)
                      : null,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: canActivate ? p.color.withOpacity(0.8) : Colors.white12,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: canActivate ? Colors.white : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      p.icon,
                      color: canActivate ? Colors.white : Colors.white24,
                      size: 16,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
