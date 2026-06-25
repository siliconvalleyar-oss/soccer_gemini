import '../../services/audio.dart';
import '../../config/assets_paths.dart';
import '../managers/match.dart';

class AudioSystem {
  final MatchManager matchManager;
  MatchPhase _lastPhase = MatchPhase.preMatch;

  AudioSystem({required this.matchManager});

  void update(double dt) {
    // Detect phase changes to play game sound cues
    if (matchManager.phase != _lastPhase) {
      _handlePhaseChange(matchManager.phase);
      _lastPhase = matchManager.phase;
    }
  }

  void _handlePhaseChange(MatchPhase newPhase) {
    switch (newPhase) {
      case MatchPhase.kickOff:
        // Play start whistle
        AudioService.instance.playSfx(AssetPaths.whistle);
        AudioService.instance.playMusic(AssetPaths.bgMusic);
        break;
      case MatchPhase.goalScored:
        // Play cheer and whistle
        AudioService.instance.playSfx(AssetPaths.cheer);
        AudioService.instance.playSfx(AssetPaths.whistle);
        break;
      case MatchPhase.fullTime:
        // Long double whistle
        AudioService.instance.playSfx(AssetPaths.whistle);
        Future.delayed(const Duration(milliseconds: 400), () {
          AudioService.instance.playSfx(AssetPaths.whistle);
        });
        break;
      default:
        break;
    }
  }

  void playKick() {
    AudioService.instance.playSfx(AssetPaths.kick);
  }

  void playTackle() {
    AudioService.instance.playSfx(AssetPaths.tackle);
  }
}
