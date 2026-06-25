import 'package:flutter/material.dart';

enum PowerType {
  superShot,
  speedBoost,
  shield,
  freeze,
  tornado,
}

class Power {
  final PowerType type;
  final String name;
  final String description;
  final double duration; // in seconds
  final Color color;
  final IconData icon;

  Power({
    required this.type,
    required this.name,
    required this.description,
    required this.duration,
    required this.color,
    required this.icon,
  });

  static final List<Power> list = [
    Power(
      type: PowerType.superShot,
      name: 'Super Tiro',
      description: 'El balón viaja a velocidad de la luz quemando la red.',
      duration: 5.0,
      color: Colors.deepOrange,
      icon: Icons.local_fire_department,
    ),
    Power(
      type: PowerType.speedBoost,
      name: 'Super Velocidad',
      description: 'Aumenta un 100% tu velocidad corriendo.',
      duration: 7.0,
      color: Colors.cyan,
      icon: Icons.bolt,
    ),
    Power(
      type: PowerType.shield,
      name: 'Escudo protector',
      description: 'Nadie puede quitarte el balón de los pies.',
      duration: 6.0,
      color: Colors.purpleAccent,
      icon: Icons.shield,
    ),
    Power(
      type: PowerType.freeze,
      name: 'Congelar',
      description: 'Congela a los oponentes cercanos temporalmente.',
      duration: 4.0,
      color: Colors.blueAccent,
      icon: Icons.ac_unit,
    ),
    Power(
      type: PowerType.tornado,
      name: 'Tornado',
      description: 'Crea una ráfaga que aleja a los defensores.',
      duration: 5.0,
      color: Colors.tealAccent,
      icon: Icons.cyclone,
    ),
  ];
}
