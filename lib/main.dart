import 'package:wewago/screens/wewago/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  final prefs = await SharedPreferences.getInstance();
  final bool hasSeenWelcome = prefs.getBool('hasSeenWelcome') ?? false;

  // Récupération de la session actuelle
  final session = Supabase.instance.client.auth.currentSession;

  // Si la session existe et n'est pas expirée, on redirige directement vers HomeScreen
  final Widget initialScreen = (session != null) ? const HomeScreen() : const LoginScreen();

  runApp(
    A2SAssetApp(showWelcome: !hasSeenWelcome, initialScreen: initialScreen),
  );
}

class A2SAssetApp extends StatelessWidget {
  final bool showWelcome;
  final Widget initialScreen;

  const A2SAssetApp({
    super.key,
    required this.showWelcome,
    required this.initialScreen,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wewa GO',

      // === CONFIGURATION GLOBALE DU THÈME A2S ===
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B3C8A),
          primary: const Color(0xFF0B3C8A),
          secondary: const Color(0xFFF5A623),
          error: const Color(0xFFDC2626),
          surface: const Color(0xFFF6F7F9),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B3C8A),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0B3C8A),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          prefixIconColor: const Color(0xFF0B3C8A),
          labelStyle: const TextStyle(color: Color(0xFF2D3748)),
          hintStyle: const TextStyle(color: Color(0xFFA0AEC0)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFF0B3C8A),
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFDC2626)),
          ),
        ),

        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
        ),
      ),

      home: showWelcome ? const WelcomeScreen() : initialScreen,
    );
  }
}