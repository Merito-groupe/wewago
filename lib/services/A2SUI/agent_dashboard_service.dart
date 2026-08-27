import 'package:supabase_flutter/supabase_flutter.dart';

class AgentDashboardService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère toutes les statistiques du tableau de bord de l'agent depuis Supabase
  Future<Map<String, dynamic>> getAgentDashboardStats(String agentId, String organizationId) async {
    try {
      final parsedAgentId = int.tryParse(agentId);
      final parsedOrgId = int.tryParse(organizationId);

      if (parsedAgentId == null || parsedOrgId == null) {
        throw Exception("Identifiants d'agent ou d'organisation invalides.");
      }

      // 1. Nombre d'audits réalisés par l'agent
      final auditsCount = await _supabase
          .from('audits')
          .count(CountOption.exact)
          .eq('agent_id', parsedAgentId);

      // 2. Nombre total d'actifs de l'organisation
      final assetsCount = await _supabase
          .from('assets')
          .count(CountOption.exact)
          .eq('organization_id', parsedOrgId);

      // 3. Nombre d'interventions 'pending' (en cours) pour l'agent
      final interventionsCount = await _supabase
          .from('interventions')
          .count(CountOption.exact)
          .eq('agent_id', parsedAgentId)
          .eq('status', 'pending');

      // 4. Nombre d'actifs en maintenance pour l'organisation
      final maintenanceCount = await _supabase
          .from('assets')
          .count(CountOption.exact)
          .eq('organization_id', parsedOrgId)
          .eq('status', 'maintenance');

      // 5. Nombre d'alertes ouvertes ('ouvert') liées aux actifs de l'organisation
      // Récupération des IDs d'actifs de l'organisation
      final assetsRes = await _supabase
          .from('assets')
          .select('id')
          .eq('organization_id', parsedOrgId);

      final assetIds = (assetsRes as List).map((e) => e['id'].toString()).toList();

      int alertsCount = 0;
      if (assetIds.isNotEmpty) {
        alertsCount = await _supabase
            .from('asset_issues')
            .count(CountOption.exact)
            .eq('status', 'ouvert')
            .inFilter('asset_id', assetIds);
      }

      return {
        "audits": auditsCount.toString(),
        "assets": assetsCount.toString(),
        "interventions": interventionsCount.toString(),
        "maintenance": maintenanceCount.toString(),
        "alerts": alertsCount.toString(),
      };
    } catch (e) {
      throw Exception("Erreur lors du chargement des statistiques : $e");
    }
  }
}