import '../../models/match_config.dart';
import '../../models/team.dart';

enum MatchPhase {
  preMatch,
  kickOff,
  playing,
  goalScored,
  replay,
  halfTime,
  fullTime,
  penalties,
}

class MatchManager {
  final MatchConfig config;
  
  int scoreA = 0;
  int scoreB = 0;
  
  double matchTimeRemaining = 0.0;
  MatchPhase phase = MatchPhase.preMatch;
  
  // Power energy levels (0 to 100)
  double energyA = 0.0;
  double energyB = 0.0;
  
  // Possession tracking
  String? possessingPlayerId;
  bool isTeamAPossession = true;

  // Active power states
  String? activePowerA;
  double activePowerAProgress = 0.0; // 0.0 to 1.0
  String? activePowerB;
  double activePowerBProgress = 0.0; // 0.0 to 1.0

  MatchManager({required this.config}) {
    matchTimeRemaining = config.durationSeconds.toDouble();
    phase = MatchPhase.kickOff;
  }

  void update(double dt) {
    if (phase == MatchPhase.playing) {
      // Decrease time
      matchTimeRemaining -= dt;
      if (matchTimeRemaining <= 0) {
        matchTimeRemaining = 0;
        if (scoreA == scoreB && config.mode == MatchMode.tournament) {
          // If tournament draw, go to penalties
          phase = MatchPhase.penalties;
        } else {
          phase = MatchPhase.fullTime;
        }
      }

      // Regenerate energy
      energyA = (energyA + 8.0 * dt).clamp(0.0, 100.0);
      energyB = (energyB + 8.0 * dt).clamp(0.0, 100.0);

      // Decrement active powers
      if (activePowerA != null) {
        activePowerAProgress -= dt / 8.0; // Assuming 8s duration
        if (activePowerAProgress <= 0) {
          activePowerA = null;
          activePowerAProgress = 0.0;
        }
      }
      if (activePowerB != null) {
        activePowerBProgress -= dt / 8.0;
        if (activePowerBProgress <= 0) {
          activePowerB = null;
          activePowerBProgress = 0.0;
        }
      }
    }
  }

  void scoreGoalForA() {
    scoreA++;
    phase = MatchPhase.goalScored;
  }

  void scoreGoalForB() {
    scoreB++;
    phase = MatchPhase.goalScored;
  }

  void resetKickoff() {
    phase = MatchPhase.playing;
  }
}
