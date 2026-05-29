import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/sport_config.dart';
import '../models/registration.dart';
import '../services/supabase_service.dart';

class RegistrationFormScreen extends StatefulWidget {
  final String sportName;
  final Registration? existingRegistration;

  const RegistrationFormScreen({
    super.key,
    required this.sportName,
    this.existingRegistration,
  });

  @override
  State<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabaseService = SupabaseService();
  bool _isLoading = false;

  // Common fields
  final _fullNameController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  String? _division;
  String? _house;

  // Basketball / Volleyball fields
  final _teamNameController = TextEditingController();
  final _numberOfPlayersController = TextEditingController();
  final _captainNameController = TextEditingController();

  // Chess fields
  final _ratingController = TextEditingController();

  // Table Tennis fields
  String _tableTennisMode = 'Individual';
  final _partnerNameController = TextEditingController();

  static const List<String> _genders = ['Male', 'Female', 'Other'];
  static const List<String> _divisions = [
    'Under-14',
    'Under-16',
    'Under-18',
    'Open'
  ];
  static const List<String> _houses = ['Red', 'Blue', 'Green', 'Yellow'];

  @override
  void initState() {
    super.initState();
    if (widget.existingRegistration != null) {
      _populateFields(widget.existingRegistration!);
    }
  }

  void _populateFields(Registration reg) {
    _fullNameController.text = reg.fullName;
    _dateOfBirth = reg.dateOfBirth;
    _gender = reg.gender;
    _division = reg.division;
    _house = reg.house;

    final data = reg.sportSpecificData;
    switch (widget.sportName) {
      case 'Basketball':
      case 'Volleyball':
        _teamNameController.text = (data['team_name'] as String?) ?? '';
        _numberOfPlayersController.text =
            (data['number_of_players']?.toString()) ?? '';
        _captainNameController.text = (data['captain_name'] as String?) ?? '';
        break;
      case 'Chess':
        _ratingController.text = (data['rating']?.toString()) ?? '';
        break;
      case 'Table Tennis':
        _tableTennisMode = (data['mode'] as String?) ?? 'Individual';
        _partnerNameController.text = (data['partner_name'] as String?) ?? '';
        break;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _teamNameController.dispose();
    _numberOfPlayersController.dispose();
    _captainNameController.dispose();
    _ratingController.dispose();
    _partnerNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2005, 1, 1),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Map<String, dynamic> _getSportSpecificData() {
    switch (widget.sportName) {
      case 'Basketball':
        return {
          'team_name': _teamNameController.text.trim(),
          'number_of_players':
              int.tryParse(_numberOfPlayersController.text) ?? 0,
          'captain_name': _captainNameController.text.trim(),
        };
      case 'Volleyball':
        return {
          'team_name': _teamNameController.text.trim(),
          'number_of_players':
              int.tryParse(_numberOfPlayersController.text) ?? 0,
          'captain_name': _captainNameController.text.trim(),
        };
      case 'Chess':
        return {
          'rating': _ratingController.text.isNotEmpty
              ? int.tryParse(_ratingController.text)
              : null,
        };
      case 'Table Tennis':
        return {
          'mode': _tableTennisMode,
          'partner_name': _tableTennisMode == 'Doubles'
              ? _partnerNameController.text.trim()
              : null,
        };
      default:
        return {};
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date of birth'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final registration = Registration(
        sportType: widget.sportName,
        fullName: _fullNameController.text.trim(),
        dateOfBirth: _dateOfBirth!,
        gender: _gender!,
        division: _division!,
        house: _house!,
        sportSpecificData: _getSportSpecificData(),
      );

      if (widget.existingRegistration != null) {
        await _supabaseService.updateRegistration(
          widget.existingRegistration!.id!,
          registration,
        );
      } else {
        await _supabaseService.createRegistration(registration);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingRegistration != null
                ? 'Registration updated successfully!'
                : 'Registration submitted successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sport = SportConfig.getByName(widget.sportName);
    final isEditing = widget.existingRegistration != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${isEditing ? "Edit" : ""} ${sport.emoji} ${sport.name}'),
        backgroundColor: sport.color,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionHeader('Personal Information'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                icon: Icons.person,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              _buildDatePicker(),
              const SizedBox(height: 12),
              _buildDropdown(
                value: _gender,
                label: 'Gender',
                icon: Icons.wc,
                items: _genders,
                onChanged: (v) => setState(() => _gender = v),
                validator: (v) => v == null ? 'Gender is required' : null,
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                value: _division,
                label: 'Division',
                icon: Icons.category,
                items: _divisions,
                onChanged: (v) => setState(() => _division = v),
                validator: (v) => v == null ? 'Division is required' : null,
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                value: _house,
                label: 'House',
                icon: Icons.home,
                items: _houses,
                onChanged: (v) => setState(() => _house = v),
                validator: (v) => v == null ? 'House is required' : null,
              ),
              const SizedBox(height: 24),
              _buildSportSpecificFields(),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sport.color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isEditing
                              ? 'Update Registration'
                              : 'Submit Registration',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool isOptional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: isOptional ? '$label (optional)' : label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: validator,
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _selectDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          prefixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[50],
          errorText: null,
        ),
        child: Text(
          _dateOfBirth != null
              ? DateFormat('dd MMM yyyy').format(_dateOfBirth!)
              : 'Select date',
          style: TextStyle(
            color: _dateOfBirth != null ? Colors.black : Colors.grey,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildSportSpecificFields() {
    switch (widget.sportName) {
      case 'Basketball':
        return _buildTeamFields(minPlayers: 5, maxPlayers: 12);
      case 'Volleyball':
        return _buildTeamFields(minPlayers: 6, maxPlayers: 12);
      case 'Chess':
        return _buildChessFields();
      case 'Table Tennis':
        return _buildTableTennisFields();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTeamFields({required int minPlayers, required int maxPlayers}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('Team Information'),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _teamNameController,
          label: 'Team Name',
          icon: Icons.group,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Team name is required' : null,
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _numberOfPlayersController,
          label: 'Number of Players ($minPlayers-$maxPlayers)',
          icon: Icons.numbers,
          keyboardType: TextInputType.number,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Required';
            final n = int.tryParse(v);
            if (n == null) return 'Enter a valid number';
            if (n < minPlayers || n > maxPlayers) {
              return 'Must be between $minPlayers and $maxPlayers';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _captainNameController,
          label: 'Captain Name',
          icon: Icons.star,
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Captain name is required'
              : null,
        ),
      ],
    );
  }

  Widget _buildChessFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('Chess Details'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.green),
              SizedBox(width: 8),
              Text('Individual participation only'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _ratingController,
          label: 'Rating',
          icon: Icons.leaderboard,
          keyboardType: TextInputType.number,
          isOptional: true,
          validator: (v) {
            if (v != null && v.isNotEmpty) {
              final n = int.tryParse(v);
              if (n == null) return 'Enter a valid number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTableTennisFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('Table Tennis Details'),
        const SizedBox(height: 12),
        RadioGroup<String>(
          groupValue: _tableTennisMode,
          onChanged: (v) => setState(() => _tableTennisMode = v ?? 'Individual'),
          child: Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Individual'),
                  value: 'Individual',
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: _tableTennisMode == 'Individual'
                      ? Colors.purple[50]
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Doubles'),
                  value: 'Doubles',
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor:
                      _tableTennisMode == 'Doubles' ? Colors.purple[50] : null,
                ),
              ),
            ],
          ),
        ),
        if (_tableTennisMode == 'Doubles') ...[
          const SizedBox(height: 12),
          _buildTextField(
            controller: _partnerNameController,
            label: 'Partner Name',
            icon: Icons.person_add,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Partner name is required for doubles'
                : null,
          ),
        ],
      ],
    );
  }
}
