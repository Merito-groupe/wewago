import 'package:supabase_flutter/supabase_flutter.dart';

class SuperAdminService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère la liste de toutes les organisations avec les informations de leur plan associé
  Future<List<Map<String, dynamic>>> fetchOrganizations() async {
    final response = await _supabase.from('organizations').select('''
          id,
          name,
          status,
          created_at,
          plan_expires_at,
          plans (
            name,
            max_assets,
            max_users
          )
        ''').order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}