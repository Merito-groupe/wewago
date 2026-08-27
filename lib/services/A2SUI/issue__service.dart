import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class IssueService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Enregistre un signalement d'incident avec une image optionnelle
  Future<void> reportIssue({
    required String assetId,
    required String description,
    required String priority,
    File? image,
  }) async {
    String? imageUrl;

    // 1. Upload de l'image vers Supabase Storage si elle existe
    if (image != null) {
      final fileName = 'issue_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = 'uploads/$fileName';

      await _supabase.storage.from('asset-issues').upload(
            filePath,
            image,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      imageUrl = _supabase.storage.from('asset-issues').getPublicUrl(filePath);
    }

    // 2. Insertion de l'incident dans la table asset_issues
    await _supabase.from('asset_issues').insert({
      'asset_id': assetId,
      'description': description.trim(),
      'priority': priority,
      'image_url': imageUrl,
    });
  }
}