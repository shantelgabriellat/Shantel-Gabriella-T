import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'basketball_form.dart';
import 'volleyball_form.dart';
import 'chess_form.dart';
import 'table_tennis_form.dart';
import 'my_registrations.dart';

class GamesHome extends StatelessWidget {
  const GamesHome({super.key});

  static const List<_SportItem> _sports = [
    _SportItem(
      name: 'Basketball',
      emoji: '🏀',
      icon: Icons.sports_basketball,
      color: Color(0xFFE65100),
      description: 'Team sport • 5–12 players',
    ),
    _SportItem(
      name: 'Volleyball',
      emoji: '🏐',
      icon: Icons.sports_volleyball,
      color: Color(0xFF1565C0),
      description: 'Team sport • 6–12 players',
    ),
    _SportItem(
      name: 'Chess',
      emoji: '♟️',
      icon: Icons.psychology,
      color: Color(0xFF2E7D32),
      description: 'Individual • Strategic game',
    ),
    _SportItem(
      name: 'Table Tennis',
      emoji: '🏓',
      icon: Icons.sports_tennis,
      color: Color(0xFF6A1B9A),
      description: 'Single or Doubles',
    ),
  ];

  void _navigateToForm(BuildContext context, String sportName) {
    Widget screen;
    switch (sportName) {
      case 'Basketball':
        screen = const BasketballForm();
        break;
      case 'Volleyball':
        screen = const VolleyballForm();
        break;
      case 'Chess':
        screen = const ChessForm();
        break;
      case 'Table Tennis':
        screen = const TableTennisForm();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Games Registration',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'My Registrations',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyRegistrations()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a Game',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentYellow,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Select a sport to register',
                style: TextStyle(fontSize: 14, color: Colors.white60),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _sports.length,
                  itemBuilder: (context, index) {
                    final sport = _sports[index];
                    return _GameCard(
                      sport: sport,
                      onTap: () => _navigateToForm(context, sport.name),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SportItem {
  final String name;
  final String emoji;
  final IconData icon;
  final Color color;
  final String description;

  const _SportItem({
    required this.name,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.description,
  });
}

class _GameCard extends StatelessWidget {
  final _SportItem sport;
  final VoidCallback onTap;

  const _GameCard({required this.sport, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [sport.color, sport.color.withValues(alpha: 0.6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(sport.emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                sport.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sport.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
