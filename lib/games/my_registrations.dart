import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/games_service.dart';

class MyRegistrations extends StatefulWidget {
  const MyRegistrations({super.key});

  @override
  State<MyRegistrations> createState() => _MyRegistrationsState();
}

class _MyRegistrationsState extends State<MyRegistrations> {
  final _gamesService = GamesService();
  final _searchController = TextEditingController();
  String? _sportFilter;
  List<Map<String, dynamic>> _registrations = [];
  bool _isLoading = false;
  String? _error;

  static const _sportTypes = [
    'Basketball',
    'Volleyball',
    'Chess',
    'Table Tennis',
  ];

  @override
  void initState() {
    super.initState();
    _loadRegistrations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRegistrations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _gamesService.getRegistrations(
        sportFilter: _sportFilter,
        searchQuery: _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _registrations = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteRegistration(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Delete Registration',
            style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to delete this registration?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _gamesService.deleteRegistration(id);
      _loadRegistrations();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration deleted'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  IconData _sportIcon(String sport) {
    switch (sport) {
      case 'Basketball':
        return Icons.sports_basketball;
      case 'Volleyball':
        return Icons.sports_volleyball;
      case 'Chess':
        return Icons.psychology;
      case 'Table Tennis':
        return Icons.sports_tennis;
      default:
        return Icons.sports;
    }
  }

  Color _sportColor(String sport) {
    switch (sport) {
      case 'Basketball':
        return const Color(0xFFE65100);
      case 'Volleyball':
        return const Color(0xFF1565C0);
      case 'Chess':
        return const Color(0xFF2E7D32);
      case 'Table Tennis':
        return const Color(0xFF6A1B9A);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Registrations'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by name...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon:
                    const Icon(Icons.search, color: AppTheme.accentYellow),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white54),
                  onPressed: () {
                    _searchController.clear();
                    _loadRegistrations();
                  },
                ),
              ),
              onSubmitted: (_) => _loadRegistrations(),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _sportFilter == null,
                    selectedColor: AppTheme.accentYellow,
                    onSelected: (_) {
                      setState(() => _sportFilter = null);
                      _loadRegistrations();
                    },
                  ),
                ),
                ..._sportTypes.map((sport) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(sport),
                        selected: _sportFilter == sport,
                        selectedColor: AppTheme.accentYellow,
                        onSelected: (_) {
                          setState(() => _sportFilter = sport);
                          _loadRegistrations();
                        },
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadRegistrations,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_registrations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, color: Colors.white38, size: 64),
            SizedBox(height: 12),
            Text('No registrations found',
                style: TextStyle(color: Colors.white54, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRegistrations,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _registrations.length,
        itemBuilder: (context, index) {
          final reg = _registrations[index];
          final sportType = reg['sport_type'] as String? ?? 'Unknown';
          final formData =
              reg['form_data'] as Map<String, dynamic>? ?? {};
          final name = formData['full_name'] as String? ??
              reg['full_name'] as String? ??
              'Unknown';
          final createdAt = reg['created_at'] as String?;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _sportColor(sportType),
                child: Icon(_sportIcon(sportType),
                    color: Colors.white, size: 22),
              ),
              title: Text(name,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sportType,
                      style: TextStyle(color: _sportColor(sportType))),
                  if (createdAt != null)
                    Text(
                      DateFormat('dd MMM yyyy')
                          .format(DateTime.parse(createdAt)),
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 12),
                    ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () {
                  final id = reg['id']?.toString();
                  if (id != null) _deleteRegistration(id);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
