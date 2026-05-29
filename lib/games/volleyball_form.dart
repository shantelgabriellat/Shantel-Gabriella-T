import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/games_service.dart';
import 'common_form_fields.dart';

class VolleyballForm extends StatefulWidget {
  const VolleyballForm({super.key});

  @override
  State<VolleyballForm> createState() => _VolleyballFormState();
}

class _VolleyballFormState extends State<VolleyballForm> {
  final _formKey = GlobalKey<FormState>();
  final _gamesService = GamesService();
  bool _isLoading = false;

  final _fullNameController = TextEditingController();
  final _teamNameController = TextEditingController();
  final _playersController = TextEditingController();
  final _captainController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  String? _division;
  String? _house;

  @override
  void dispose() {
    _fullNameController.dispose();
    _teamNameController.dispose();
    _playersController.dispose();
    _captainController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2005, 1, 1),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      _showError('Please select date of birth');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _gamesService.createRegistration(
        sportType: 'Volleyball',
        formData: {
          'full_name': _fullNameController.text.trim(),
          'date_of_birth': _dateOfBirth!.toIso8601String().split('T').first,
          'gender': _gender,
          'division': _division,
          'house': _house,
          'team_name': _teamNameController.text.trim(),
          'number_of_players': int.tryParse(_playersController.text) ?? 0,
          'captain_name': _captainController.text.trim(),
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration Successful'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏐 Volleyball'),
        backgroundColor: const Color(0xFF1565C0),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CommonFormFields(
                fullNameController: _fullNameController,
                dateOfBirth: _dateOfBirth,
                gender: _gender,
                division: _division,
                house: _house,
                onSelectDate: _selectDate,
                onGenderChanged: (v) => setState(() => _gender = v),
                onDivisionChanged: (v) => setState(() => _division = v),
                onHouseChanged: (v) => setState(() => _house = v),
              ),
              const SizedBox(height: 24),
              Text(
                'Team Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentYellow,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _teamNameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Team Name',
                  prefixIcon: Icon(Icons.group),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Team name is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _playersController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of Players (6–12)',
                  prefixIcon: Icon(Icons.numbers),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final n = int.tryParse(v);
                  if (n == null) return 'Enter a valid number';
                  if (n < 6 || n > 12) return 'Must be between 6 and 12';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _captainController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Captain Name',
                  prefixIcon: Icon(Icons.star),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Captain name is required'
                    : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit Registration'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
