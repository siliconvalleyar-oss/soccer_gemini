import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import 'team_select.dart';
import 'settings.dart';
import '../../models/match_config.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.darkBackground, Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30),
              // Header title
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sports_soccer, color: AppTheme.accentNeonGreen, size: 36),
                  const SizedBox(width: 8),
                  Text(
                    'PIXEL KICK',
                    style: AppTypography.titleHuge.copyWith(
                      fontSize: 36,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const Text(
                'ARCADE CHAMPIONS',
                style: TextStyle(
                  color: AppTheme.accentNeonCyan,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 40),

              // Game mode grid options
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    children: [
                      _buildModeCard(
                        context,
                        title: 'Amistoso',
                        subtitle: 'Partido rápido 6v6',
                        icon: Icons.flash_on,
                        color: AppTheme.accentNeonGreen,
                        mode: MatchMode.friendly,
                      ),
                      _buildModeCard(
                        context,
                        title: 'Torneo',
                        subtitle: 'Copa de 8 equipos',
                        icon: Icons.emoji_events,
                        color: Colors.amber,
                        mode: MatchMode.tournament,
                      ),
                      _buildModeCard(
                        context,
                        title: 'Desafíos',
                        subtitle: 'Escenarios tácticos',
                        icon: Icons.extension,
                        color: AppTheme.accentNeonCyan,
                        mode: MatchMode.challenges,
                      ),
                      _buildModeCard(
                        context,
                        title: 'Penales',
                        subtitle: 'Muerte súbita',
                        icon: Icons.ads_click,
                        color: AppTheme.activeOrange,
                        mode: MatchMode.penaltyKick,
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom buttons
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Settings button
                    _buildIconTextButton(
                      icon: Icons.settings,
                      label: 'AJUSTES',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const SettingsScreen()),
                        );
                      },
                    ),
                    // Credit/Info
                    const Text(
                      'v1.0.0 (Procedural)',
                      style: TextStyle(color: Colors.white24, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required MatchMode mode,
  }) {
    return Card(
      elevation: 6,
      color: AppTheme.cardBg.withOpacity(0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TeamSelectScreen(selectedMode: mode),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppTypography.headerSport.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.bodyMuted.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconTextButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.08),
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
