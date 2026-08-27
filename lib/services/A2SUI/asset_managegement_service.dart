import 'package:supabase_flutter/supabase_flutter.dart';

class AssetService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère la liste des actifs pour une organisation donnée
  Future<List<Map<String, dynamic>>> getAssets(int organizationId) async {
    try {
      final response = await _supabase
          .from('assets')
          .select()
          .eq('organization_id', organizationId)
          .order('designation', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception("Erreur lors de la récupération des actifs : $e");
    }
  }

  /// Ajoute un nouvel actif pour l'organisation
  Future<void> createAsset({
    required int organizationId,
    required String designation,
  }) async {
    try {
      await _supabase.from('assets').insert({
        'organization_id': organizationId,
        'designation': designation,
        'status': 'actif',
      });
    } catch (e) {
      throw Exception("Erreur lors de l'ajout de l'actif : $e");
    }
  }
}