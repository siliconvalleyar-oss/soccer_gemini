import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';
import '../../services/storage.dart';
import '../../services/audio.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sfxEnabled = StorageService.soundEnabled;
  bool _musicEnabled = StorageService.musicEnabled;
  double _sfxVolume = StorageService.soundVolume;
  double _musicVolume = StorageService.musicVolume;
  bool _useSprites = StorageService.useSprites;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AJUSTES', style: AppTypography.headerSport),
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                
                // Sound Effects section
                _buildSectionHeader('EFECTOS DE SONIDO (SFX)'),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  label: 'Activar SFX',
                  value: _sfxEnabled,
                  onChanged: (val) {
                    setState(() {
                      _sfxEnabled = val;
                      StorageService.soundEnabled = val;
                    });
                  },
                ),
                if (_sfxEnabled) ...[
                  const SizedBox(height: 8),
                  _buildVolumeSlider(
                    value: _sfxVolume,
                    onChanged: (val) {
                      setState(() {
                        _sfxVolume = val;
                        StorageService.soundVolume = val;
                      });
                      AudioService.instance.updateVolumes();
                    },
                  ),
                ],

                const SizedBox(height: 30),

                // Music section
                _buildSectionHeader('MÚSICA DE FONDO'),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  label: 'Activar Música',
                  value: _musicEnabled,
                  onChanged: (val) {
                    setState(() {
                      _musicEnabled = val;
                      StorageService.musicEnabled = val;
                    });
                    if (val) {
                      AudioService.instance.playMusic('bg_music.mp3');
                    } else {
                      AudioService.instance.stopMusic();
                    }
                  },
                ),
                if (_musicEnabled) ...[
                  const SizedBox(height: 8),
                  _buildVolumeSlider(
                    value: _musicVolume,
                    onChanged: (val) {
                      setState(() {
                        _musicVolume = val;
                        StorageService.musicVolume = val;
                      });
                      AudioService.instance.updateVolumes();
                    },
                  ),
                ],

                const SizedBox(height: 30),

                // Graphics section
                _buildSectionHeader('ESTILO GRÁFICO'),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  label: 'Usar Texturas Low-Poly (.png)',
                  value: _useSprites,
                  onChanged: (val) {
                    setState(() {
                      _useSprites = val;
                      StorageService.useSprites = val;
                    });
                  },
                ),

                const Spacer(),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppTheme.accentNeonGreen,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'GUARDAR Y SALIR',
                      style: AppTypography.headerSport.copyWith(letterSpacing: 1.2),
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

  Widget _buildSwitchTile({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          Switch(
            value: value,
            activeColor: AppTheme.accentNeonGreen,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildVolumeSlider({
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.volume_down, color: AppTheme.textMuted, size: 18),
          Expanded(
            child: Slider(
              value: value,
              min: 0.0,
              max: 1.0,
              activeColor: AppTheme.accentNeonCyan,
              inactiveColor: Colors.white10,
              onChanged: onChanged,
            ),
          ),
          const Icon(Icons.volume_up, color: AppTheme.textMuted, size: 18),
        ],
      ),
    );
  }
}
