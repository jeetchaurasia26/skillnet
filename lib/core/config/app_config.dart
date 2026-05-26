/// Environment-aware app configuration.
/// Secrets are injected via --dart-define at build time.
/// Never hardcode any keys in source.
enum AppEnvironment { dev, staging, prod }

abstract final class AppConfig {
  // ── Build-time environment detection ──────────────────────────
  static const String _env =
      String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  static AppEnvironment get environment {
    switch (_env) {
      case 'prod':
        return AppEnvironment.prod;
      case 'staging':
        return AppEnvironment.staging;
      default:
        return AppEnvironment.dev;
    }
  }

  static bool get isDev => environment == AppEnvironment.dev;
  static bool get isStaging => environment == AppEnvironment.staging;
  static bool get isProd => environment == AppEnvironment.prod;

  // ── Supabase ──────────────────────────────────────────────────
  /// Provide via: --dart-define=SUPABASE_URL=https://xxx.supabase.co
  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');

  /// Provide via: --dart-define=SUPABASE_ANON_KEY=eyJ...
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  // ── Google Maps ───────────────────────────────────────────────
  /// Provide via: --dart-define=GOOGLE_MAPS_API_KEY=AIza...
  static const String googleMapsApiKey =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: '');

  // ── AI Keys ───────────────────────────────────────────────────
  /// OpenAI API key (server-side only — never expose to client in prod)
  static const String openAiApiKey =
      String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

  /// Gemini API key
  static const String geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  // ── Digio (Aadhaar verification) ──────────────────────────────
  static const String digioApiKey =
      String.fromEnvironment('DIGIO_API_KEY', defaultValue: '');
  static const String digioApiSecret =
      String.fromEnvironment('DIGIO_API_SECRET', defaultValue: '');
  static const String digioBaseUrl =
      String.fromEnvironment('DIGIO_BASE_URL', defaultValue: 'https://api.digio.in');

  // ── App settings ──────────────────────────────────────────────
  static const String appName = 'SkillNet';
  static const String appVersion = '1.0.0';
  static const int otpTimeoutSeconds = 60;
  static const int maxPortfolioItems = 20;
  static const double defaultServiceRadiusKm = 10.0;
  static const int maxFileSizeMb = 50;
  static const int requirementExpiryDays = 30;

  // ── Logging ───────────────────────────────────────────────────
  static bool get enableLogs => !isProd;

  // ── Validation ────────────────────────────────────────────────
  static void validate() {
    assert(
      supabaseUrl.isNotEmpty,
      'SUPABASE_URL is not set. Pass via --dart-define=SUPABASE_URL=...',
    );
    assert(
      supabaseAnonKey.isNotEmpty,
      'SUPABASE_ANON_KEY is not set. Pass via --dart-define=SUPABASE_ANON_KEY=...',
    );
  }
}
