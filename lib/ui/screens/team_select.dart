import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import 'match_setup.dart';
import '../../config/game_config.dart';
import '../../models/team.dart';
import '../../models/match_config.dart';

class TeamSelectScreen extends StatefulWidget {
  final MatchMode selectedMode;

  const TeamSelectScreen({super.key, required this.selectedMode});

  @override
  State<TeamSelectScreen> createState() => _TeamSelectScreenState();
}

class _TeamSelectScreenState extends State<TeamSelectScreen> {
  int _teamAIndex = 0; // User Team
  int _teamBIndex = 1; // Opponent Team

  @override
  Widget build(BuildContext context) {
    final teams = GameConfig.teams;
    final teamA = teams[_teamAIndex];
    final teamB = teams[_teamBIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('SELECCIONA EQUIPOS', style: AppTypography.headerSport),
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
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Side by side selection cards
              Expanded(
                child: Row(
                  children: [
                    // Team A (USER) Select
                    Expanded(
                      child: _buildTeamSelectColumn(
                        title: 'TU EQUIPO',
                        currentTeam: teamA,
                        onPrev: () {
                          setState(() {
                            _teamAIndex = (_teamAIndex - 1 + teams.length) % teams.length;
                            if (_teamAIndex == _teamBIndex) {
                              _teamAIndex = (_teamAIndex - 1 + teams.length) % teams.length;
                            }
                          });
                        },
                        onNext: () {
                          setState(() {
                            _teamAIndex = (_teamAIndex + 1) % teams.length;
                            if (_teamAIndex == _teamBIndex) {
                              _teamAIndex = (_teamAIndex + 1) % teams.length;
                            }
                          });
                        },
                      ),
                    ),
                    
                    const VerticalDivider(color: Colors.white24, width: 1),

                    // Team B (RIVAL) Select
                    Expanded(
                      child: _buildTeamSelectColumn(
                        title: 'RIVAL',
                        currentTeam: teamB,
                        onPrev: () {
                          setState(() {
                            _teamBIndex = (_teamBIndex - 1 + teams.length) % teams.length;
                            if (_teamBIndex == _teamAIndex) {
                              _teamBIndex = (_teamBIndex - 1 + teams.length) % teams.length;
                            }
                          });
                        },
                        onNext: () {
                          setState(() {
                            _teamBIndex = (_teamBIndex + 1) % teams.length;
                            if (_teamBIndex == _teamAIndex) {
                              _teamBIndex = (_teamBIndex + 1) % teams.length;
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              
              // stats compare panel
              _buildStatsCompare(teamA, teamB),

              const SizedBox(height: 20),

              // Action button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppTheme.accentNeonGreen,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => MatchSetupScreen(
                            mode: widget.selectedMode,
                            teamA: teamA,
                            teamB: teamB,
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'CONFIGURAR PARTIDO',
                      style: AppTypography.headerSport.copyWith(letterSpacing: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamSelectColumn({
    required String title,
    required Team currentTeam,
    required VoidCallback onPrev,
    required VoidCallback onNext,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          
          // Uniform Color Blob Mock
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: currentTeam.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: currentTeam.primaryColor.withOpacity(0.4),
                  blurRadius: 16,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Center(
              child: Text(
                currentTeam.shortName,
                style: TextStyle(
                  color: currentTeam.textColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),

          // Selector Arrows
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: onPrev,
              ),
              Expanded(
                child: Text(
                  currentTeam.name,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium.copyWith(fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                onPressed: onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCompare(Team a, Team b) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          _buildStatCompareRow('VELOCIDAD', a.speed, b.speed),
          const SizedBox(height: 12),
          _buildStatCompareRow('DISPARO', a.shoot, b.shoot),
          const SizedBox(height: 12),
          _buildStatCompareRow('DEFENSA', a.defense, b.defense),
        ],
      ),
    );
  }

  Widget _buildStatCompareRow(String label, int valA, int valB) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$valA', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
            Text('$valB', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            // Left progress bar
            Expanded(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: LinearProgressIndicator(
                  value: valA / 100.0,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentNeonGreen),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Right progress bar
            Expanded(
              child: LinearProgressIndicator(
                value: valB / 100.0,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.activeOrange),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
