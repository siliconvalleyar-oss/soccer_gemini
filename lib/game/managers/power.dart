import '../../models/power.dart';
import '../../services/audio.dart';
import '../../config/assets_paths.dart';
import 'match.dart';

class PowerManager {
  final MatchManager matchManager;

  PowerManager({required this.matchManager});

  bool canActivatePower(bool isTeamA) {
    final double energy = isTeamA ? matchManager.energyA : matchManager.energyB;
    return energy >= 40.0 && (isTeamA ? matchManager.activePowerA == null : matchManager.activePowerB == null);
  }

  void activatePower(bool isTeamA, PowerType type) {
    if (!canActivatePower(isTeamA)) return;

    if (isTeamA) {
      matchManager.energyA -= 40.0;
      matchManager.activePowerA = type.name;
      matchManager.activePowerAProgress = 1.0;
    } else {
      matchManager.energyB -= 40.0;
      matchManager.activePowerB = type.name;
      matchManager.activePowerBProgress = 1.0;
    }

    // Play SFX
    AudioService.instance.playSfx(AssetPaths.powerUp);

    // Dynamic execution triggers based on type
    if (type == PowerType.freeze) {
      // Freeze logic handled inside the AI/Player component update loop by checking this state
    }
  }
}
