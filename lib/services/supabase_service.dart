import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/registration.dart';

class SupabaseService {
  static const String _tableName = 'registrations';

  SupabaseClient get _client => Supabase.instance.client;

  Future<Registration> createRegistration(Registration registration) async {
    final response = await _client
        .from(_tableName)
        .insert(registration.toJson())
        .select()
        .single();
    return Registration.fromJson(response);
  }

  Future<List<Registration>> getRegistrations({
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

    final response = await query.order('created_at', ascending: false);
    return (response as List)
        .map((json) => Registration.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Registration> updateRegistration(
      String id, Registration registration) async {
    final response = await _client
        .from(_tableName)
        .update(registration.toJson())
        .eq('id', id)
        .select()
        .single();
    return Registration.fromJson(response);
  }

  Future<void> deleteRegistration(String id) async {
    await _client.from(_tableName).delete().eq('id', id);
  }
}
