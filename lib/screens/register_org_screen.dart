import 'package:wewago/screens/wewago/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:wewago/services/auth_service.dart';

class RegisterOrgScreen extends StatefulWidget {
  const RegisterOrgScreen({super.key});

  @override
  State<RegisterOrgScreen> createState() => _RegisterOrgScreenState();
}

class _RegisterOrgScreenState extends State<RegisterOrgScreen> {
  final PageController _pageController = PageController();
  final AuthService _authService = AuthService();

  // Contrôleurs de formulaire
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _cityController = TextEditingController();

  int _currentStep = 0;
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _isObscured = true;

  @override
  void dispose() {
    _pageController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _nextPage() {
    FocusScope.of(context).unfocus();
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep++);
  }

  void _previousPage() {
    FocusScope.of(context).unfocus();
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep--);
  }

  // Finalisation de l'inscription directe sans OTP
  // Finalisation de l'inscription directe via signUp
  Future<void> _completeRegistration() async {
    setState(() => _isLoading = true);
    try {
      // APPEL À signUp AU LIEU DE updateUserProfile
      await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        country: _countryController.text.trim(),
        city: _cityController.text.trim(),
      );

      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });

      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog("Erreur lors de la création du compte : ${e.toString()}");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Erreur", style: TextStyle(color: Color(0xFF002D5E))),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK", style: TextStyle(color: Color(0xFF2563EB))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0 && !_isSuccess
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF002D5E)),
                onPressed: _previousPage,
              )
            : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              Image.asset('assets/images/logo_a2s.png', height: 80),
              const SizedBox(height: 10),
              if (!_isSuccess) ...[
                LinearProgressIndicator(
                  value: (_currentStep + 1) / 5,
                  backgroundColor: const Color(0xFFCBD5E1),
                  color: const Color(0xFF002D5E),
                ),
                const SizedBox(height: 20),
              ],
              Expanded(
                child: _isLoading
                    ? Center(
                        child: Image.asset(
                          'assets/animations/laoding.gif',
                          width: 120,
                          height: 120,
                        ),
                      )
                    : _isSuccess
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/animations/accepter.gif',
                                  width: 150,
                                  height: 150,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "Compte créé avec succès !",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF002D5E),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : PageView(
                            controller: _pageController,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _buildFullNameStep(),
                              _buildEmailAndPasswordStep(),
                              _buildPhoneStep(),
                              _buildCountryStep(),
                              _buildCityStep(),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFullNameStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Nom complet", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF002D5E))),
        const SizedBox(height: 8),
        const Text("Entrez vos noms complets.", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 24),
        _buildTextField("Nom complet", _fullNameController, Icons.person_outline),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              if (_fullNameController.text.trim().isNotEmpty) _nextPage();
            },
            style: _buttonStyle(),
            child: const Text("Continuer"),
          ),
        ),
      ],
    );
  }

Widget _buildEmailAndPasswordStep() {
  return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Identifiants",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF002D5E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Saisissez votre e-mail et créez un mot de passe.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          _buildTextField(
            "Email",
            _emailController,
            Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: _isObscured,
            decoration: InputDecoration(
              labelText: "Mot de passe",
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF002D5E)),
              suffixIcon: IconButton(
                icon: Icon(
                  _isObscured ? Icons.visibility_off : Icons.visibility,
                  color: const Color(0xFF64748B),
                ),
                onPressed: () => setState(() => _isObscured = !_isObscured),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (_emailController.text.trim().isNotEmpty &&
                    _passwordController.text.isNotEmpty) {
                  _nextPage();
                }
              },
              style: _buttonStyle(),
              child: const Text("Continuer"),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildPhoneStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Téléphone", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF002D5E))),
        const SizedBox(height: 8),
        const Text("Entrez votre numéro de téléphone.", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 24),
        _buildTextField("Numéro de téléphone", _phoneController, Icons.phone_outlined, keyboardType: TextInputType.phone),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              if (_phoneController.text.trim().isNotEmpty) _nextPage();
            },
            style: _buttonStyle(),
            child: const Text("Continuer"),
          ),
        ),
      ],
    );
  }

  Widget _buildCountryStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Pays", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF002D5E))),
        const SizedBox(height: 8),
        const Text("Quel est votre pays de résidence ?", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 24),
        _buildTextField("Pays", _countryController, Icons.public_outlined),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              if (_countryController.text.trim().isNotEmpty) _nextPage();
            },
            style: _buttonStyle(),
            child: const Text("Continuer"),
          ),
        ),
      ],
    );
  }

  Widget _buildCityStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Ville", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF002D5E))),
        const SizedBox(height: 8),
        const Text("Quelle est votre ville actuelle ?", style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 24),
        _buildTextField("Ville", _cityController, Icons.location_city_outlined),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              if (_cityController.text.trim().isNotEmpty) {
                _completeRegistration();
              }
            },
            style: _buttonStyle(),
            child: const Text("Créer mon compte"),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: const Color(0xFF002D5E)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF002D5E),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}