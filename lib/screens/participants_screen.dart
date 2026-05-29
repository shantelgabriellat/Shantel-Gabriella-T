import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/sport_config.dart';
import '../models/registration.dart';
import '../services/supabase_service.dart';
import 'registration_form_screen.dart';

class ParticipantsScreen extends StatefulWidget {
  const ParticipantsScreen({super.key});

  @override
  State<ParticipantsScreen> createState() => _ParticipantsScreenState();
}

class _ParticipantsScreenState extends State<ParticipantsScreen> {
  final _supabaseService = SupabaseService();
  final _searchController = TextEditingController();
  String? _selectedSportFilter;
  List<Registration> _registrations = [];
  bool _isLoading = true;
  String? _errorMessage;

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
      _errorMessage = null;
    });

    try {
      final registrations = await _supabaseService.getRegistrations(
        sportFilter: _selectedSportFilter,
        searchQuery: _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _registrations = registrations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteRegistration(Registration reg) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Registration'),
        content: Text('Delete ${reg.fullName}\'s ${reg.sportType} registration?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && reg.id != null) {
      try {
        await _supabaseService.deleteRegistration(reg.id!);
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
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editRegistration(Registration reg) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => RegistrationFormScreen(
          sportName: reg.sportType,
          existingRegistration: reg,
        ),
      ),
    );
    if (result == true) _loadRegistrations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registered Participants',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadRegistrations();
                      },
                    )
                  : null,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onSubmitted: (_) => _loadRegistrations(),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', null),
                const SizedBox(width: 8),
                ...SportConfig.sports.map((sport) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildFilterChip(
                      '${sport.emoji} ${sport.name}',
                      sport.name,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? sportName) {
    final isSelected = _selectedSportFilter == sportName;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() => _selectedSportFilter = sportName);
        _loadRegistrations();
      },
      selectedColor: Colors.blue[100],
      checkmarkColor: Colors.blue[800],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error loading data',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500]),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadRegistrations,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_registrations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No registrations found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Registrations will appear here',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRegistrations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _registrations.length,
        itemBuilder: (context, index) {
          return _buildRegistrationCard(_registrations[index]);
        },
      ),
    );
  }

  Widget _buildRegistrationCard(Registration reg) {
    final sport = SportConfig.getByName(reg.sportType);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: sport.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${sport.emoji} ${sport.name}',
                    style: TextStyle(
                      color: sport.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  color: Colors.blue,
                  onPressed: () => _editRegistration(reg),
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  color: Colors.red,
                  onPressed: () => _deleteRegistration(reg),
                  tooltip: 'Delete',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              reg.fullName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _buildInfoChip(
                  Icons.cake,
                  DateFormat('dd MMM yyyy').format(reg.dateOfBirth),
                ),
                _buildInfoChip(Icons.wc, reg.gender),
                _buildInfoChip(Icons.category, reg.division),
                _buildInfoChip(Icons.home, '${reg.house} House'),
              ],
            ),
            if (reg.sportSpecificData.isNotEmpty) ...[
              const Divider(height: 24),
              _buildSportSpecificInfo(reg),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
      ],
    );
  }

  Widget _buildSportSpecificInfo(Registration reg) {
    final data = reg.sportSpecificData;
    final List<Widget> items = [];

    switch (reg.sportType) {
      case 'Basketball':
      case 'Volleyball':
        if (data['team_name'] != null) {
          items.add(_buildInfoChip(Icons.group, 'Team: ${data['team_name']}'));
        }
        if (data['number_of_players'] != null) {
          items.add(
              _buildInfoChip(Icons.numbers, '${data['number_of_players']} players'));
        }
        if (data['captain_name'] != null) {
          items.add(
              _buildInfoChip(Icons.star, 'Captain: ${data['captain_name']}'));
        }
        break;
      case 'Chess':
        if (data['rating'] != null) {
          items.add(
              _buildInfoChip(Icons.leaderboard, 'Rating: ${data['rating']}'));
        } else {
          items.add(_buildInfoChip(Icons.leaderboard, 'Unrated'));
        }
        break;
      case 'Table Tennis':
        items.add(_buildInfoChip(Icons.sports_tennis, '${data['mode']}'));
        if (data['mode'] == 'Doubles' && data['partner_name'] != null) {
          items.add(
              _buildInfoChip(Icons.person_add, 'Partner: ${data['partner_name']}'));
        }
        break;
    }

    return Wrap(spacing: 16, runSpacing: 4, children: items);
  }
}
