enum PlayerRole {
  goalkeeper,
  defender,
  midfielder,
  forward,
}

class PlayerModel {
  final String id;
  final String name;
  final int number;
  final String teamId;
  final PlayerRole role;
  
  // Custom stats modifier (multiplier from 0.8 to 1.2)
  final double speedStat;
  final double shootStat;
  final double defenseStat;

  // Starting coordinate ratio on their half of the pitch (0.0 is center, 1.0 is goal line)
  // And Y ratio (0.0 is top line, 1.0 is bottom line)
  final double startXRatio; 
  final double startYRatio;

  PlayerModel({
    required this.id,
    required this.name,
    required this.number,
    required this.teamId,
    required this.role,
    this.speedStat = 1.0,
    this.shootStat = 1.0,
    this.defenseStat = 1.0,
    required this.startXRatio,
    required this.startYRatio,
  });
}
