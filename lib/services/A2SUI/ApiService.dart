import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Remplacez par l'URL fournie par Railway après le déploiement
  static const String baseUrl = "https://votre-backend-railway.up.railway.app/api";

  // Exemple pour l'inscription (Remplace votre ancienne logique Postgres)
  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(userData),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {"success": false, "message": "Erreur : ${response.statusCode}"};
    }
  }

  // Exemple pour récupérer des données (Remplace votre requête SQL)
  static Future<List<dynamic>> fetchUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Échec de la récupération des données');
    }
  }
}