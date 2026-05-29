import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/games_service.dart';
import 'common_form_fields.dart';

class ChessForm extends StatefulWidget {
  const ChessForm({super.key});

  @override
  State<ChessForm> createState() => _ChessFormState();
}

class _ChessFormState extends State<ChessForm> {
  final _formKey = GlobalKey<FormState>();
  final _gamesService = GamesService();
  bool _isLoading = false;

  final _fullNameController = TextEditingController();
  final _ratingController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  String? _division;
  String? _house;

  @override
  void dispose() {
    _fullNameController.dispose();
    _ratingController.dispose();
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
      final formData = <String, dynamic>{
        'full_name': _fullNameController.text.trim(),
        'date_of_birth': _dateOfBirth!.toIso8601String().split('T').first,
        'gender': _gender,
        'division': _division,
        'house': _house,
        'mode': 'Individual',
      };

      final ratingText = _ratingController.text.trim();
      if (ratingText.isNotEmpty) {
        formData['rating'] = int.tryParse(ratingText);
      }

      await _gamesService.createRegistration(
        sportType: 'Chess',
        formData: formData,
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
        title: const Text('♟️ Chess'),
        backgroundColor: const Color(0xFF2E7D32),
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
                'Game Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentYellow,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D2137),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentYellow.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person, color: AppTheme.accentYellow),
                    const SizedBox(width: 12),
                    const Text(
                      'Individual Participant',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ratingController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rating (Optional)',
                  prefixIcon: Icon(Icons.trending_up),
                  hintText: 'e.g. 1200',
                  hintStyle: TextStyle(color: Colors.white24),
                ),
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
