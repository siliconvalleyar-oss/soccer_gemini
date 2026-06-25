import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import 'game_screen.dart';
import '../../models/match_config.dart';
import '../../models/team.dart';

class MatchSetupScreen extends StatefulWidget {
  final MatchMode mode;
  final Team teamA;
  final Team teamB;

  const MatchSetupScreen({
    super.key,
    required this.mode,
    required this.teamA,
    required this.teamB,
  });

  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  int _durationSeconds = 120; // Default 2 minutes
  Difficulty _difficulty = Difficulty.medium;
  StadiumStyle _stadiumStyle = StadiumStyle.warmAfternoon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CONFIGURAR AJUSTES', style: AppTypography.headerSport),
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // 1. Duration Selection
                _buildSectionHeader('DURACIÓN DEL PARTIDO'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildOptionButton<int>(
                      label: '2 Minutos',
                      value: 120,
                      groupValue: _durationSeconds,
                      onTap: (v) => setState(() => _durationSeconds = v),
                    ),
                    const SizedBox(width: 10),
                    _buildOptionButton<int>(
                      label: '3 Minutos',
                      value: 180,
                      groupValue: _durationSeconds,
                      onTap: (v) => setState(() => _durationSeconds = v),
                    ),
                    const SizedBox(width: 10),
                    _buildOptionButton<int>(
                      label: '5 Minutos',
                      value: 300,
                      groupValue: _durationSeconds,
                      onTap: (v) => setState(() => _durationSeconds = v),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 2. Difficulty Selection
                _buildSectionHeader('DIFICULTAD DE LA IA'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildOptionButton<Difficulty>(
                      label: 'Fácil',
                      value: Difficulty.easy,
                      groupValue: _difficulty,
                      onTap: (v) => setState(() => _difficulty = v),
                    ),
                    const SizedBox(width: 10),
                    _buildOptionButton<Difficulty>(
                      label: 'Medio',
                      value: Difficulty.medium,
                      groupValue: _difficulty,
                      onTap: (v) => setState(() => _difficulty = v),
                    ),
                    const SizedBox(width: 10),
                    _buildOptionButton<Difficulty>(
                      label: 'Difícil',
                      value: Difficulty.hard,
                      groupValue: _difficulty,
                      onTap: (v) => setState(() => _difficulty = v),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 3. Stadium lighting style
                _buildSectionHeader('ENTORNO / ILUMINACIÓN'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildOptionButton<StadiumStyle>(
                      label: 'Atardecer cálido',
                      value: StadiumStyle.warmAfternoon,
                      groupValue: _stadiumStyle,
                      onTap: (v) => setState(() => _stadiumStyle = v),
                    ),
                    const SizedBox(width: 10),
                    _buildOptionButton<StadiumStyle>(
                      label: 'Noche (Reflectores)',
                      value: StadiumStyle.night,
                      groupValue: _stadiumStyle,
                      onTap: (v) => setState(() => _stadiumStyle = v),
                    ),
                  ],
                ),

                const Spacer(),

                // Launch Match
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      backgroundColor: AppTheme.accentNeonGreen,
                    ),
                    onPressed: () {
                      final config = MatchConfig(
                        mode: widget.mode,
                        durationSeconds: _durationSeconds,
                        teamA: widget.teamA,
                        teamB: widget.teamB,
                        difficulty: _difficulty,
                        stadiumStyle: _stadiumStyle,
                      );
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => GameScreen(config: config),
                        ),
                      );
                    },
                    child: Text(
                      '¡COMENZAR PARTIDO!',
                      style: AppTypography.headerSport.copyWith(letterSpacing: 1.5, fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.accentNeonCyan,
        fontWeight: FontWeight.bold,
        fontSize: 12,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildOptionButton<T>({
    required String label,
    required T value,
    required T groupValue,
    required ValueChanged<T> onTap,
  }) {
    final bool isSelected = value == groupValue;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accentNeonCyan.withOpacity(0.15) : AppTheme.cardBg.withOpacity(0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.accentNeonCyan : Colors.white12,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textMuted,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
