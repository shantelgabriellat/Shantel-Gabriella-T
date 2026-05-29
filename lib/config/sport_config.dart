import 'package:flutter/material.dart';

class SportConfig {
  final String name;
  final String emoji;
  final IconData icon;
  final Color color;
  final String description;

  const SportConfig({
    required this.name,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.description,
  });

  static const List<SportConfig> sports = [
    SportConfig(
      name: 'Basketball',
      emoji: '🏀',
      icon: Icons.sports_basketball,
      color: Color(0xFFE65100),
      description: 'Team sport • 5-12 players',
    ),
    SportConfig(
      name: 'Volleyball',
      emoji: '🏐',
      icon: Icons.sports_volleyball,
      color: Color(0xFF1565C0),
      description: 'Team sport • 6-12 players',
    ),
    SportConfig(
      name: 'Chess',
      emoji: '♟️',
      icon: Icons.psychology,
      color: Color(0xFF2E7D32),
      description: 'Individual • Strategic game',
    ),
    SportConfig(
      name: 'Table Tennis',
      emoji: '🏓',
      icon: Icons.sports_tennis,
      color: Color(0xFF6A1B9A),
      description: 'Individual or Doubles',
    ),
  ];

  static SportConfig getByName(String name) {
    return sports.firstWhere(
      (s) => s.name == name,
      orElse: () => sports.first,
    );
  }
}
