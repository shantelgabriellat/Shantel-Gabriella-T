import 'package:supabase_flutter/supabase_flutter.dart';

class GamesService {
  static const String _tableName = 'registrations';

  SupabaseClient get _client => Supabase.instance.client;

  String? get _currentUserId => _client.auth.currentUser?.id;

  Future<Map<String, dynamic>> createRegistration({
    required String sportType,
    required Map<String, dynamic> formData,
  }) async {
    final payload = {
      'sport_type': sportType,
      'form_data': formData,
      'full_name': formData['full_name'],
      'date_of_birth': formData['date_of_birth'],
      'gender': formData['gender'],
      'division': formData['division'],
      'house': formData['house'],
      if (_currentUserId != null) 'user_id': _currentUserId,
    };

    final response =
        await _client.from(_tableName).insert(payload).select().single();
    return response;
  }

  Future<List<Map<String, dynamic>>> getRegistrations({
    String? sportFilter,
    String? searchQuery,
  }) async {
    var query = _client.from(_tableName).select();

    if (sportFilter != null && sportFilter.isNotEmpty) {
      query = query.eq('sport_type', sportFilter);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('full_name', '%$searchQuery%');
    }

    if (_currentUserId != null) {
      query = query.eq('user_id', _currentUserId!);
    }

    final response = await query.order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> deleteRegistration(String id) async {
    await _client.from(_tableName).delete().eq('id', id);
  }

  Future<bool> checkDuplicateRegistration(String sportType) async {
    if (_currentUserId == null) return false;

    final response = await _client
        .from(_tableName)
        .select('id')
        .eq('sport_type', sportType)
        .eq('user_id', _currentUserId!)
        .limit(1);

    return (response as List).isNotEmpty;
  }
}
