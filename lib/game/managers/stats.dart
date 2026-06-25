class StatsManager {
  int shotsA = 0;
  int shotsB = 0;

  int passesA = 0;
  int passesB = 0;

  int passesCompletedA = 0;
  int passesCompletedB = 0;

  int tacklesA = 0;
  int tacklesB = 0;

  double possessionTimeA = 0.0;
  double possessionTimeB = 0.0;

  void trackShot(bool isTeamA) {
    if (isTeamA) {
      shotsA++;
    } else {
      shotsB++;
    }
  }

  void trackPass(bool isTeamA, bool completed) {
    if (isTeamA) {
      passesA++;
      if (completed) passesCompletedA++;
    } else {
      passesB++;
      if (completed) passesCompletedB++;
    }
  }

  void trackTackle(bool isTeamA) {
    if (isTeamA) {
      tacklesA++;
    } else {
      tacklesB++;
    }
  }

  void updatePossession(double dt, bool isTeamA) {
    if (isTeamA) {
      possessionTimeA += dt;
    } else {
      possessionTimeB += dt;
    }
  }

  double getPossessionPercentageA() {
    final total = possessionTimeA + possessionTimeB;
    if (total == 0.0) return 50.0;
    return (possessionTimeA / total) * 100.0;
  }

  double getPassAccuracyA() {
    if (passesA == 0) return 0.0;
    return (passesCompletedA / passesA) * 100.0;
  }

  double getPassAccuracyB() {
    if (passesB == 0) return 0.0;
    return (passesCompletedB / passesB) * 100.0;
  }

  void reset() {
    shotsA = 0;
    shotsB = 0;
    passesA = 0;
    passesB = 0;
    passesCompletedA = 0;
    passesCompletedB = 0;
    tacklesA = 0;
    tacklesB = 0;
    possessionTimeA = 0.0;
    possessionTimeB = 0.0;
  }
}
