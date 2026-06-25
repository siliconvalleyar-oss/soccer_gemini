import 'package:flutter/material.dart';
import '../../services/input.dart';
import '../themes/app_theme.dart';

class ActionButtons extends StatelessWidget {
  final VoidCallback? onPowerTap;

  const ActionButtons({super.key, this.onPowerTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        children: [
          // 1. Sprint Button (Top left of the cluster)
          Positioned(
            left: 20,
            top: 10,
            child: _buildActionBtn(
              label: 'CORRE',
              color: AppTheme.accentNeonCyan,
              icon: Icons.bolt,
              size: 56.0,
              onDown: () => InputService.instance.isSprintPressed = true,
              onUp: () => InputService.instance.isSprintPressed = false,
            ),
          ),
          
          // 2. Power / Tackle Button (Top right of the cluster)
          Positioned(
            right: 10,
            top: 20,
            child: _buildActionBtn(
              label: 'PODER',
              color: Colors.purpleAccent,
              icon: Icons.cyclone,
              size: 56.0,
              onDown: () {
                InputService.instance.isPowerPressed = true;
                if (onPowerTap != null) onPowerTap!();
              },
              onUp: () => InputService.instance.isPowerPressed = false,
            ),
          ),

          // 3. Pass Button (Bottom left of the cluster)
          Positioned(
            left: 10,
            bottom: 20,
            child: _buildActionBtn(
              label: 'PASE',
              color: AppTheme.accentNeonGreen,
              icon: Icons.swap_horiz,
              size: 72.0,
              onDown: () => InputService.instance.isPassPressed = true,
              onUp: () => InputService.instance.isPassPressed = false,
            ),
          ),

          // 4. Shoot Button (Bottom right of the cluster)
          Positioned(
            right: 20,
            bottom: 10,
            child: _buildActionBtn(
              label: 'TIRO',
              color: AppTheme.activeOrange,
              icon: Icons.sports_volleyball,
              size: 72.0,
              onDown: () => InputService.instance.isShootPressed = true,
              onUp: () => InputService.instance.isShootPressed = false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({
    required String label,
    required Color color,
    required IconData icon,
    required double size,
    required VoidCallback onDown,
    required VoidCallback onUp,
  }) {
    return GestureDetector(
      onTapDown: (_) => onDown(),
      onTapUp: (_) => onUp(),
      onTapCancel: () => onUp(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [color, color.withOpacity(0.6)],
                radius: 0.85,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 6,
                  spreadRadius: 1,
                )
              ],
            ),
            child: Icon(icon, color: Colors.white, size: size * 0.45),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: size * 0.16,
              color: Colors.white70,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              shadows: const [
                Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1.5)),
              ]
            ),
          )
        ],
      ),
    );
  }
}
