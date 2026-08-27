import 'package:supabase_flutter/supabase_flutter.dart';

class IssueService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère la liste des incidents/alertes liés aux actifs d'une organisation donnée
  Future<List<Map<String, dynamic>>> getIssuesByOrg(String organizationId) async {
    try {
      final orgIdParsed = int.tryParse(organizationId) ?? organizationId;

      final response = await _supabase
          .from('asset_issues')
          .select('*, assets!inner(designation, organization_id)')
          .eq('assets.organization_id', orgIdParsed)
          .order('created_at', ascending: false);

      return (response as List).map((issue) {
        final Map<String, dynamic> issueMap = Map<String, dynamic>.from(issue);
        final assetData = issueMap['assets'] as Map<String, dynamic>?;
        
        return {
          ...issueMap,
          'designation': assetData?['designation'] ?? 'Actif',
        };
      }).toList();
    } catch (e) {
      throw Exception("Erreur lors du chargement des alertes : $e");
    }
  }
}