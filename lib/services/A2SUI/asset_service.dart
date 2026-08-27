import 'package:supabase_flutter/supabase_flutter.dart';

class AssetService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère la liste des actifs filtrés par organisation et par nom de site (location)
  Future<List<dynamic>> getAssetsBySite({
    required String organizationId,
    required String siteName,
    int? siteId,
  }) async {
    try {
      // Base de la requête : filtrer par organisation
      var query = _supabase
          .from('assets')
          .select()
          .eq('organization_id', organizationId);

      // Si ce n'est pas "Tous les actifs", on affine la recherche par site / location
      if (siteName != 'Tous les actifs' && siteName.isNotEmpty) {
        String targetLocation = siteName;

        // Si un siteId est fourni, on cherche dynamiquement le nom du site dans la table 'locations'
        if (siteId != null && siteId > 0) {
          final siteQuery = await _supabase
              .from('locations')
              .select('name')
              .eq('id', siteId)
              .eq('organization_id', organizationId)
              .maybeSingle();

          if (siteQuery != null && siteQuery['name'] != null) {
            targetLocation = siteQuery['name'];
          }
        }

        query = query.eq('location', targetLocation);
      }

      // Exécution de la requête avec tri par désignation
      final response = await query.order('designation', ascending: true);

      return response as List<dynamic>;
    } catch (e) {
      throw Exception("Erreur lors de la récupération des actifs : $e");
    }
  }
}
