// lib/config/api_config.dart

class ApiConfig {
  // La base est le domaine avec le préfixe /api
static const String apiBase = "http://a2s-app.com:3000/api";  // --- ENDPOINTS ---
  
  /// Authentification (ex: /api/auth/login)
  static const String authUrl = "$apiBase/auth";

  /// Gestion des équipes
  static const String teamUrl = "$apiBase/team";

  /// Administration Organisation
  static const String adminUrl = "$apiBase/admin";

  /// Gestion des assets
  static const String assetsUrl = "$apiBase/assets";

  /// Maintenance et interventions
  static const String maintenanceUrl = "$apiBase/maintenance";
  
  /// Certaines routes comme /api/intervention utilisent la racine /api directement
  static const String interventionUrl = apiBase; 

  /// Gestion Agent (Dashboard & Infos)
  static const String agentUrl = "$apiBase/agent";
  static const String agentDashboardUrl = "$apiBase/agent-dashboard";

  /// Issues & Audit
  static const String issuesUrl = "$apiBase/issues";
  static const String auditUrl = "$apiBase/audit";
  
  /// Plans (ajouté pour cohérence avec votre server.js)
  static const String plansUrl = "$apiBase/plans";
}