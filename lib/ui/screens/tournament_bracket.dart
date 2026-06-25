import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import '../../services/storage.dart';

class TournamentBracketScreen extends StatelessWidget {
  const TournamentBracketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final int currentStage = StorageService.tournamentStage; // 0: Quarter, 1: Semi, 2: Final, 3: Winner!

    return Scaffold(
      appBar: AppBar(
        title: Text('TORNEO COPA PIXEL', style: AppTypography.headerSport),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.darkBackground, Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                // Heading Info
                Text(
                  currentStage == 3 ? '¡CAMPEÓN DE LA COPA!' : 'PROGRESIÓN DEL TORNEO',
                  style: AppTypography.titleMedium.copyWith(color: Colors.amber),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Bracket Layout Structure
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Column 1: Quarterfinals
                        _buildBracketRound(
                          title: 'Cuartos de final',
                          teams: [
                            ['ARG', 'BRA'],
                            ['GER', 'ESP'],
                            ['ITA', 'FRA'],
                            ['ENG', 'JPN'],
                          ],
                          activeMatchIndex: currentStage == 0 ? 0 : -1,
                          stagePassed: currentStage > 0,
                        ),
                        
                        _buildConnectorLine(),

                        // Column 2: Semifinals
                        _buildBracketRound(
                          title: 'Semifinal',
                          teams: [
                            ['ARG', 'GER'],
                            ['ITA', 'ENG'],
                          ],
                          activeMatchIndex: currentStage == 1 ? 0 : -1,
                          stagePassed: currentStage > 1,
                        ),

                        _buildConnectorLine(),

                        // Column 3: Final
                        _buildBracketRound(
                          title: 'Gran Final',
                          teams: [
                            ['ARG', 'ITA'],
                          ],
                          activeMatchIndex: currentStage == 2 ? 0 : -1,
                          stagePassed: currentStage > 2,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Play next button
                if (currentStage < 3)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentNeonGreen,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: () {
                        // Triggers returning to match/setup or starting next game
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'JUGAR SIGUIENTE PARTIDO',
                        style: AppTypography.headerSport,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: () {
                        StorageService.tournamentStage = 0; // Reset
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'REINICIAR TORNEO',
                        style: AppTypography.headerSport.copyWith(color: Colors.black),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBracketRound({
    required String title,
    required List<List<String>> teams,
    required int activeMatchIndex,
    required bool stagePassed,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: AppTheme.accentNeonCyan,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(teams.length, (idx) {
          final pair = teams[idx];
          final bool isCurrent = idx == activeMatchIndex;

          return Container(
            width: 110,
            margin: const EdgeInsets.symmetric(vertical: 24),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isCurrent ? AppTheme.accentNeonGreen.withOpacity(0.1) : AppTheme.cardBg.withOpacity(0.8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isCurrent ? AppTheme.accentNeonGreen : Colors.white12,
                width: 1.5,
              ),
              boxShadow: isCurrent ? [
                BoxShadow(
                  color: AppTheme.accentNeonGreen.withOpacity(0.2),
                  blurRadius: 10,
                )
              ] : null,
            ),
            child: Column(
              children: [
                _buildTeamRow(pair[0], idx == 0 || stagePassed),
                const Divider(color: Colors.white24, height: 8),
                _buildTeamRow(pair[1], idx == 1 && stagePassed),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTeamRow(String shortName, bool wins) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          shortName,
          style: TextStyle(
            fontSize: 13,
            fontWeight: wins ? FontWeight.bold : FontWeight.normal,
            color: wins ? Colors.white : AppTheme.textMuted,
          ),
        ),
        if (wins)
          const Icon(Icons.check_circle, color: AppTheme.accentNeonGreen, size: 14)
        else
          const SizedBox(width: 14, height: 14),
      ],
    );
  }

  Widget _buildConnectorLine() {
    return Container(
      width: 25,
      height: 2.0,
      color: Colors.white12,
    );
  }
}
