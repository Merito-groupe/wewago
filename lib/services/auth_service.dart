import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Inscription ultra-simplifiée (délègue la création du profil au Trigger SQL)
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String country,
    required String city,
  }) async {
    // Les métadonnées utilisateur sont envoyées directement dans 'data'
    // Le Trigger SQL dans Supabase lira ces valeurs pour alimenter public.profiles
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone': phone,
        'country': country,
        'city': city,
      },
    );

    if (response.user == null) {
      throw Exception("Échec de la création du compte.");
    }
  }

  /// Connexion classique via Email et Mot de passe
 
/// Connexion classique via Email et Mot de passe
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return {
          'status': 'success',
          'message': 'Connexion réussie',
          'user': response.user,
        };
      } else {
        return {
          'status': 'error',
          'message': 'Échec de la connexion',
        };
      }
    } on AuthException catch (e) {
      return {
        'status': 'error',
        'message': e.message,
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Impossible de contacter le serveur. Veuillez vérifier votre connexion Internet.',
      };
    }
  }
  /// Mettre à jour les informations du profil de l'utilisateur connecté
  Future<void> updateUserProfile({
    required String email,
    required String fullName,
    required String phone,
    required String country,
    required String city,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception("Utilisateur non authentifié.");

    await _supabase.from('profiles').upsert({
      'id': user.id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'country': country,
      'city': city,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  /// Récupérer le profil de l'utilisateur actuellement connecté
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }

  /// Déconnexion
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}