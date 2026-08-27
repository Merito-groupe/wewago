import 'package:supabase_flutter/supabase_flutter.dart';

class MaintenanceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Clôture une intervention de maintenance en mettant à jour l'actif ciblé dans Supabase
  Future<void> closeIntervention({
    required dynamic assetId,
    required String operationalStatus,
    required String physicalCondition,
    required String diagnostic,
    required String workDone,
    required DateTime nextMaintenanceDate,
  }) async {
    await _supabase.from('assets').update({
      'status': operationalStatus,
      'physical_condition': physicalCondition,
      'last_diagnostic': diagnostic,
      'last_work_done': workDone,
      'assets_maintenace_date': nextMaintenanceDate.toIso8601String(),
    }).eq('id', assetId);
  }
}