import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wewago/services/auth_service.dart';
import 'package:wewago/screens/login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final AuthService _authService = AuthService();

  static const Color primaryBlue = Color(0xFF0B3C8A);
  static const Color textDark = Color(0xFF2D3748);
  static const Color bgLight = Color(0xFFF6F7F9);

  // Boîte de dialogue pour confirmer la déconnexion
  Future<void> _showLogoutDialog() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "Déconnexion",
            style: TextStyle(fontWeight: FontWeight.bold, color: textDark),
          ),
          content: const Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626), // Rouge
                minimumSize: const Size(100, 40),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await _authService.signOut();
                if (!mounted) return;
                
                // Redirection vers l'écran de connexion en nettoyant la pile
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text("Déconnexion"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUser = Supabase.instance.client.auth.currentUser;
    final metadata = authUser?.userMetadata ?? {};

    final fullName = metadata['full_name'] ?? 'Utilisateur Wewa GO';
    final email = authUser?.email ?? 'Non renseigné';

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        title: const Text("Mon Compte"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ==========================================
            // EN-TÊTE DU PROFIL
            // ==========================================
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: primaryBlue.withOpacity(0.1),
                    child: const Icon(Icons.person, size: 36, color: primaryBlue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName.toString(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email.toString(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: primaryBlue),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ==========================================
            // LISTE DES OPTIONS DU COMPTE
            // ==========================================
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildAccountTile(
                    icon: Icons.person_outline_rounded,
                    title: "Informations personnelles",
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildAccountTile(
                    icon: Icons.history_rounded,
                    title: "Historique des courses",
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildAccountTile(
                    icon: Icons.payment_rounded,
                    title: "Moyens de paiement",
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildAccountTile(
                    icon: Icons.security_rounded,
                    title: "Sécurité & Mot de passe",
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildAccountTile(
                    icon: Icons.notifications_none_rounded,
                    title: "Notifications",
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildAccountTile(
                    icon: Icons.help_outline_rounded,
                    title: "Aide & Support",
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ==========================================
            // BOUTON DE DÉCONNEXION
            // ==========================================
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFEE2E2), // Rouge très clair
                foregroundColor: const Color(0xFFDC2626), // Text rouge
                elevation: 0,
                side: const BorderSide(color: Color(0xFFFECACA)),
              ),
              onPressed: _showLogoutDialog,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
                  SizedBox(width: 8),
                  Text("Se déconnecter"),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Élement d'option réutilisable
  Widget _buildAccountTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: primaryBlue),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textDark,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF94A3B8)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}