import 'team.dart';

enum MatchMode {
  friendly,
  tournament,
  challenges,
  penaltyKick,
}

enum Difficulty {
  easy,
  medium,
  hard,
}

enum StadiumStyle {
  classic,
  warmAfternoon,
  night,
}

class MatchConfig {
  final MatchMode mode;
  final int durationSeconds;
  final Team teamA;
  final Team teamB;
  final Difficulty difficulty;
  final StadiumStyle stadiumStyle;

  MatchConfig({
    required this.mode,
    required this.durationSeconds,
    required this.teamA,
    required this.teamB,
    required this.difficulty,
    required this.stadiumStyle,
  });

  MatchConfig copyWith({
    MatchMode? mode,
    int? durationSeconds,
    Team? teamA,
    Team? teamB,
    Difficulty? difficulty,
    StadiumStyle? stadiumStyle,
  }) {
    return MatchConfig(
      mode: mode ?? this.mode,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      teamA: teamA ?? this.teamA,
      teamB: teamB ?? this.teamB,
      difficulty: difficulty ?? this.difficulty,
      stadiumStyle: stadiumStyle ?? this.stadiumStyle,
    );
  }
}
