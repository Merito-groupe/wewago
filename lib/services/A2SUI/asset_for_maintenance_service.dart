import 'package:supabase_flutter/supabase_flutter.dart';

class AssetMaintenanceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère la liste des actifs nécessitant une maintenance (simule la logique SQL d'origine)
  Future<List<Map<String, dynamic>>> getMaintenanceRequired({
    required int siteId,
    required String organizationId,
    required String userId,
  }) async {
    try {
      final parsedOrgId = int.tryParse(organizationId);
      final parsedUserId = int.tryParse(userId);

      if (parsedOrgId == null || parsedUserId == null) {
        throw Exception("Identifiants organisation ou utilisateur invalides.");
      }

      // 1. Récupérer le nom du site (location) à partir de son ID
      final siteRes = await _supabase
          .from('locations')
          .select('name')
          .eq('id', siteId)
          .eq('organization_id', parsedOrgId)
          .maybeSingle();

      final String? siteName = siteRes?['name'];

      // 2. Récupérer les actifs de l'organisation pour ce site
      var assetsQuery = _supabase
          .from('assets')
          .select('*, maintenances(scheduled_date, assigned_agent_id)')
          .eq('organization_id', parsedOrgId);

      if (siteName != null) {
        assetsQuery = assetsQuery.eq('location', siteName);
      }

      final List<dynamic> assetsList = await assetsQuery;

      // 3. Filtrer en mémoire selon la règle métier : 
      // (next_maintenance_date <= CURRENT_DATE ou assigné à l'agent)
      final DateTime today = DateTime.now();
      final String todayStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

      List<Map<String, dynamic>> filteredAssets = [];

      for (var asset in assetsList) {
        final String? nextMaintDate = asset['next_maintenance_date']?.toString().split('T')[0];
        
        // Vérifier si une maintenance est liée et assignée à l'agent
        final List<dynamic> maintenances = asset['maintenances'] ?? [];
        bool isAssignedToAgent = maintenances.any((m) => m['assigned_agent_id'] == parsedUserId);
        
        bool isDateReached = nextMaintDate != null && nextMaintDate.compareTo(todayStr) <= 0;

        if (isDateReached || isAssignedToAgent) {
          // Extraire la date programmée de la maintenance si elle existe pour l'affichage
          if (maintenances.isNotEmpty && maintenances.first['scheduled_date'] != null) {
            asset['scheduled_date'] = maintenances.first['scheduled_date'];
          }
          filteredAssets.add(Map<String, dynamic>.from(asset));
        }
      }

      // Trier par date de maintenance croissante
      filteredAssets.sort((a, b) {
        final dateA = a['next_maintenance_date'] ?? '';
        final dateB = b['next_maintenance_date'] ?? '';
        return dateA.compareTo(dateB);
      });

      return filteredAssets;
    } catch (e) {
      throw Exception("Erreur lors de la récupération des maintenances : $e");
    }
  }

  /// Clôture une intervention et met à jour l'actif
  Future<void> closeIntervention({
    required int assetId,
    required String operationalStatus,
    required String physicalCondition,
    required String diagnostic,
    required String workDone,
    required String nextMaintenanceDate,
  }) async {
    try {
      await _supabase.from('assets').update({
        'status': operationalStatus,
        'physical_condition': physicalCondition,
        'last_diagnostic': diagnostic,
        'last_work_done': workDone,
        'assets_maintenace_date': nextMaintenanceDate,
      }).eq('id', assetId);
    } catch (e) {
      throw Exception("Erreur lors de la mise à jour de la maintenance : $e");
    }
  }
}