import 'package:flutter/material.dart';

class Team {
  final String id;
  final String name;
  final String shortName;
  final Color primaryColor;
  final Color secondaryColor;
  final Color textColor;
  
  // Attributes (0-100)
  final int speed;
  final int shoot;
  final int defense;
  
  // Custom roster players (optional)
  final List<dynamic>? players;

  Team({
    required this.id,
    required this.name,
    required this.shortName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.textColor,
    required this.speed,
    required this.shoot,
    required this.defense,
    this.players,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
      primaryColor: Color(json['primaryColor']),
      secondaryColor: Color(json['secondaryColor']),
      textColor: Color(json['textColor']),
      speed: json['speed'] ?? 80,
      shoot: json['shoot'] ?? 80,
      defense: json['defense'] ?? 80,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'primaryColor': primaryColor.value,
      'secondaryColor': secondaryColor.value,
      'textColor': textColor.value,
      'speed': speed,
      'shoot': shoot,
      'defense': defense,
    };
  }
}
