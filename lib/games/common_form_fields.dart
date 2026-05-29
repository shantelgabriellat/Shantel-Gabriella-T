import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class CommonFormFields extends StatelessWidget {
  final TextEditingController fullNameController;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? division;
  final String? house;
  final VoidCallback onSelectDate;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String?> onDivisionChanged;
  final ValueChanged<String?> onHouseChanged;

  const CommonFormFields({
    super.key,
    required this.fullNameController,
    required this.dateOfBirth,
    required this.gender,
    required this.division,
    required this.house,
    required this.onSelectDate,
    required this.onGenderChanged,
    required this.onDivisionChanged,
    required this.onHouseChanged,
  });

  static const List<String> genders = ['Male', 'Female', 'Other'];
  static const List<String> divisions = [
    'Under-14',
    'Under-16',
    'Under-18',
    'Open'
  ];
  static const List<String> houses = ['Red', 'Blue', 'Green', 'Yellow'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Personal Information'),
        const SizedBox(height: 12),
        TextFormField(
          controller: fullNameController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(Icons.person),
          ),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Name is required' : null,
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onSelectDate,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Date of Birth',
              prefixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              dateOfBirth != null
                  ? DateFormat('dd MMM yyyy').format(dateOfBirth!)
                  : 'Select date',
              style: TextStyle(
                color: dateOfBirth != null ? Colors.white : Colors.white38,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: gender,
          dropdownColor: AppTheme.cardDark,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Gender',
            prefixIcon: Icon(Icons.wc),
          ),
          items: genders
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: onGenderChanged,
          validator: (v) => v == null ? 'Gender is required' : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: division,
          dropdownColor: AppTheme.cardDark,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Division',
            prefixIcon: Icon(Icons.category),
          ),
          items: divisions
              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
              .toList(),
          onChanged: onDivisionChanged,
          validator: (v) => v == null ? 'Division is required' : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: house,
          dropdownColor: AppTheme.cardDark,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'House',
            prefixIcon: Icon(Icons.home),
          ),
          items: houses
              .map((h) => DropdownMenuItem(value: h, child: Text(h)))
              .toList(),
          onChanged: onHouseChanged,
          validator: (v) => v == null ? 'House is required' : null,
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.accentYellow,
      ),
    );
  }
}
