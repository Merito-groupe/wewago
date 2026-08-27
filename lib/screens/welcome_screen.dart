import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'package:flutter/gestures.dart'; 
import 'package:url_launcher/url_launcher.dart';
import 'package:lottie/lottie.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  bool isAccepted = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PageView(
        controller: _pageController,
        children: [
          _buildSplashScreen(),
          _buildTermsScreen(context),
        ],
      ),
    );
  }

  Widget _buildSplashScreen() {
    return SafeArea(
      child: Column(
        children: [
          const Spacer(),
          // Logo Wewa Go + Slogan
          Image.asset('assets/images/logo_a2s.png', height: 200),
          
          const Text(
            "Vos déplacements, livraisons et repas en un clic.", 
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF2D3748), fontSize: 13, fontWeight: FontWeight.w500),
          ),
          
          SizedBox(
            height: 220,
            width: double.infinity,
            child: Lottie.asset(
              'assets/animations/city_delivery.json', 
              fit: BoxFit.contain,
            ),
          ),
          
          const SizedBox(height: 20),
          
          const Text("Glissez vers la gauche pour continuer", style: TextStyle(color: Color(0xFF0B3C8A), fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 5),
          Container(
            width: 100, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            child: Align(alignment: Alignment.centerLeft, child: Container(width: 50, color: const Color(0xFF0B3C8A))),
          ),
          
          const SizedBox(height: 20),
          const Text(
            "Taxi • Moto • Livraison • Restauration", 
            textAlign: TextAlign.center, 
            style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTermsScreen(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          // Logo Wewa Go
          Image.asset('assets/images/logo_a2s.png', height: 200),
          const SizedBox(height: 25),
          
          const Text(
            "Bienvenue sur Wewa Go", 
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0B3C8A)),
          ),
          const SizedBox(height: 15),
          
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, height: 1.5),
              children: [
                const TextSpan(
                  text: "Votre solution rapide pour commander un taxi, une moto, livrer un colis ou réserver vos repas au restaurant. Avant de commencer, veuillez consulter notre ",
                ),
                _buildLinkText("contrat d'utilisation", "https://wewa-go.com/contrat_utilisation"),
                const TextSpan(text: " et notre "),
                _buildLinkText("politique de confidentialité", "https://wewa-go.com/politique_confidentialite"),
                const TextSpan(
                  text: ".\n\nEn poursuivant, vous acceptez l'ensemble de nos conditions de service.",
                ),
              ],
            ),
          ),
          
          const Spacer(),

          // Case à cocher
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: const Color(0xFFF6F7F9), borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Checkbox(
                  value: isAccepted,
                  activeColor: const Color(0xFF22C55E), // Vert au cocher
                  onChanged: (v) => setState(() => isAccepted = v!),
                ),
                const Expanded(
                  child: Text(
                    "J'accepte les conditions d'utilisation", 
                    style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2D3748)),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Bouton Suivant Vert
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: isAccepted 
                  ? () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('hasSeenWelcome', true);
                      
                      if (mounted) {
                        Navigator.pushReplacement(
                          context, 
                          MaterialPageRoute(builder: (_) => const LoginScreen())
                        );
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E), // Vert (#22C55E)
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: isAccepted ? 2 : 0,
                disabledBackgroundColor: Colors.grey[300],
                disabledForegroundColor: Colors.grey[600],
              ),
              child: const Text("COMMENCER", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  TextSpan _buildLinkText(String text, String url) {
    return TextSpan(
      text: text,
      style: const TextStyle(color: Color(0xFF0B3C8A), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
      recognizer: TapGestureRecognizer()..onTap = () async {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) await launchUrl(uri);
      },
    );
  }
}