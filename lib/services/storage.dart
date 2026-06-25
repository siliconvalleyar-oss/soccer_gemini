import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // Fallback in case of environments where it might fail
    }
  }

  // Audio settings
  static bool get soundEnabled => _prefs?.getBool('sound_enabled') ?? true;
  static set soundEnabled(bool value) => _prefs?.setBool('sound_enabled', value);

  static bool get musicEnabled => _prefs?.getBool('music_enabled') ?? true;
  static set musicEnabled(bool value) => _prefs?.setBool('music_enabled', value);

  static double get soundVolume => _prefs?.getDouble('sound_volume') ?? 0.8;
  static set soundVolume(double value) => _prefs?.setDouble('sound_volume', value);

  static double get musicVolume => _prefs?.getDouble('music_volume') ?? 0.5;
  static set musicVolume(double value) => _prefs?.setDouble('music_volume', value);

  // Graphics rendering setting (Procedural vs Low-poly Sprites)
  static bool get useSprites => _prefs?.getBool('use_sprites') ?? false;
  static set useSprites(bool value) => _prefs?.setBool('use_sprites', value);

  // Tournament stats
  static int get tournamentStage => _prefs?.getInt('tournament_stage') ?? 0; // 0 = Quarter, 1 = Semi, 2 = Final, 3 = Won
  static set tournamentStage(int value) => _prefs?.setInt('tournament_stage', value);

  static String get userTeamId => _prefs?.getString('user_team_id') ?? 'arg';
  static set userTeamId(String value) => _prefs?.setString('user_team_id', value);

  // General achievements
  static int get matchesPlayed => _prefs?.getInt('matches_played') ?? 0;
  static set matchesPlayed(int value) => _prefs?.setInt('matches_played', value);

  static int get matchesWon => _prefs?.getInt('matches_won') ?? 0;
  static set matchesWon(int value) => _prefs?.setInt('matches_won', value);

  static int get totalGoalsScored => _prefs?.getInt('total_goals_scored') ?? 0;
  static set totalGoalsScored(int value) => _prefs?.setInt('total_goals_scored', value);
}
