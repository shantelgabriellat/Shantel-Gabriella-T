class Registration {
  final String? id;
  final String sportType;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String division;
  final String house;
  final Map<String, dynamic> sportSpecificData;
  final DateTime? createdAt;

  Registration({
    this.id,
    required this.sportType,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.division,
    required this.house,
    required this.sportSpecificData,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'sport_type': sportType,
      'full_name': fullName,
      'date_of_birth': dateOfBirth.toIso8601String().split('T').first,
      'gender': gender,
      'division': division,
      'house': house,
      'sport_specific_data': sportSpecificData,
    };
  }

  factory Registration.fromJson(Map<String, dynamic> json) {
    return Registration(
      id: json['id']?.toString(),
      sportType: json['sport_type'] as String,
      fullName: json['full_name'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'] as String,
      division: json['division'] as String,
      house: json['house'] as String,
      sportSpecificData:
          Map<String, dynamic>.from(json['sport_specific_data'] as Map),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Registration copyWith({
    String? id,
    String? sportType,
    String? fullName,
    DateTime? dateOfBirth,
    String? gender,
    String? division,
    String? house,
    Map<String, dynamic>? sportSpecificData,
    DateTime? createdAt,
  }) {
    return Registration(
      id: id ?? this.id,
      sportType: sportType ?? this.sportType,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      division: division ?? this.division,
      house: house ?? this.house,
      sportSpecificData: sportSpecificData ?? this.sportSpecificData,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
