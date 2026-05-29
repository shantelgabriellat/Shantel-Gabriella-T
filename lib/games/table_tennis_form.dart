import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/games_service.dart';
import 'common_form_fields.dart';

class TableTennisForm extends StatefulWidget {
  const TableTennisForm({super.key});

  @override
  State<TableTennisForm> createState() => _TableTennisFormState();
}

class _TableTennisFormState extends State<TableTennisForm> {
  final _formKey = GlobalKey<FormState>();
  final _gamesService = GamesService();
  bool _isLoading = false;

  final _fullNameController = TextEditingController();
  final _partnerNameController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  String? _division;
  String? _house;
  String _mode = 'Single';

  @override
  void dispose() {
    _fullNameController.dispose();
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
        'mode': _mode,
      };

      if (_mode == 'Doubles') {
        formData['partner_name'] = _partnerNameController.text.trim();
      }

      await _gamesService.createRegistration(
        sportType: 'Table Tennis',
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
        title: const Text('🏓 Table Tennis'),
        backgroundColor: const Color(0xFF6A1B9A),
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
                'Game Mode',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentYellow,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0D2137),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: RadioGroup<String>(
                  groupValue: _mode,
                  onChanged: (v) => setState(() => _mode = v ?? 'Single'),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: const Text('Single',
                            style: TextStyle(color: Colors.white)),
                        value: 'Single',
                        activeColor: AppTheme.accentYellow,
                      ),
                      Divider(height: 1, color: Colors.white12),
                      RadioListTile<String>(
                        title: const Text('Doubles',
                            style: TextStyle(color: Colors.white)),
                        value: 'Doubles',
                        activeColor: AppTheme.accentYellow,
                      ),
                    ],
                  ),
                ),
              ),
              if (_mode == 'Doubles') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _partnerNameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Partner Name',
                    prefixIcon: Icon(Icons.person_add),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Partner name is required for doubles'
                      : null,
                ),
              ],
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
