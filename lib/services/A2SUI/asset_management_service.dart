import 'package:supabase_flutter/supabase_flutter.dart';

class AssetManagementService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère tous les actifs, les maintenances en retard/dues et les incidents pour une organisation
  Future<Map<String, List<dynamic>>> fetchOverviewData(int organizationId) async {
    try {
      // 1. Récupérer tous les actifs de l'organisation
      final assetsRes = await _supabase
          .from('assets')
          .select()
          .eq('organization_id', organizationId)
          .order('designation', ascending: true);

      // 2. Récupérer les maintenances dues (basé sur la date du jour ou le statut)
      final todayStr = DateTime.now().toIso8601String().split('T')[0];
      final maintenanceRes = await _supabase
          .from('assets')
          .select()
          .eq('organization_id', organizationId)
          .lte('next_maintenance_date', todayStr);

      // 3. Récupérer les incidents ou interventions signalées
      final issuesRes = await _supabase
          .from('interventions')
          .select()
          .eq('organization_id', organizationId);

      return {
        'allAssets': List<dynamic>.from(assetsRes),
        'dueMaintenance': List<dynamic>.from(maintenanceRes),
        'reportedIssues': List<dynamic>.from(issuesRes),
      };
    } catch (e) {
      throw Exception("Erreur lors de la récupération des données : $e");
    }
  }
}