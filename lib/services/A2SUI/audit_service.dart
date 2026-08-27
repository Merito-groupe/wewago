import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuditService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String bucketName = 'audit_images';

  /// Récupère les informations de l'actif par son QR code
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

  /// Soumet un audit complet : upload des images sur Supabase Storage + insertion en DB
  Future<void> submitAuditFull({
    required int organizationId,
    required int agentId,
    required String assetQrCode,
    required String observation,
    required double score,
    required List<File> imageFiles,
  }) async {
    try {
      // 1. Récupérer l'ID (UUID) de l'actif à partir de son QR code
      final assetResponse = await _supabase
          .from('assets')
          .select('id')
          .eq('qr_code', assetQrCode)
          .maybeSingle();

      if (assetResponse == null || assetResponse['id'] == null) {
        throw Exception("Actif non trouvé via QR code : $assetQrCode");
      }

      final String assetId = assetResponse['id'];

      // 2. Uploader les images vers Supabase Storage
      List<String> imageUrls = [];
      for (var file in imageFiles) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
        final filePath = 'org_$organizationId/agent_$agentId/$fileName';

        await _supabase.storage.from(bucketName).upload(filePath, file);

        final publicUrl = _supabase.storage.from(bucketName).getPublicUrl(filePath);
        imageUrls.add(publicUrl);
      }

      // 3. Insertion de l'audit dans la table 'audits'
      await _supabase.from('audits').insert({
        'organization_id': organizationId,
        'agent_id': agentId,
        'asset_id': assetId,
        'images': imageUrls,
        'observation': observation,
        'score': score,
        'status': 'validated',
        'validated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception("Erreur lors de la soumission de l'audit : $e");
    }
  }
}