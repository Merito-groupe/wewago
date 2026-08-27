import 'package:supabase_flutter/supabase_flutter.dart';

class AssetDetailService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère un actif par son QR code depuis Supabase
  Future<Map<String, dynamic>?> getAssetByQrCode(String qrCode) async {
    try {
      final response = await _supabase
          .from('assets')
          .select()
          .eq('qr_code', qrCode)
          .maybeSingle();

      return response;
    } catch (e) {
      throw Exception("Erreur lors de la récupération de l'actif : $e");
    }
  }

  /// Récupère un actif soit par son ID (UUID), soit par son QR code
   Future<Map<String, dynamic>?> getAssetByIdOrQr(String identifier, {bool isId = false}) async {
    try {
      final query = _supabase.from('assets').select();
      
      if (isId) {
        query.eq('id', identifier);
      } else {
        query.eq('qr_code', identifier);
      }

      // On récupère une liste (limitée à 1) au lieu d'exiger un objet unique strict (.maybeSingle)
      final response = await query.limit(1);
      
      if (response.isNotEmpty) {
        return response.first;
      }
      return null;
    } catch (e) {
      throw Exception("Erreur lors de la récupération de l'actif : $e");
    }
  }
}