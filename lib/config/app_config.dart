enum Environment { development, production }

class AppConfig {
  static const Environment environment = Environment.development;
  static const String appName = 'Rokto AI';
  static const String appVersion = '1.0.0';
  static const String adminPassword = 'admin';

  // API Configuration
  static const String baseUrl = 'https://api.roktoai.com';
  static const String notificationBackendUrl = String.fromEnvironment(
    'NOTIFICATION_BACKEND_URL',
    defaultValue: '',
  );
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );
  static const String barikoimapsApiKey = String.fromEnvironment(
    'BARIKOI_API_KEY',
    defaultValue: '',
  );
  static const String groqApiKey =
      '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';
  static const String groqModel = String.fromEnvironment(
    'GROQ_MODEL',
    defaultValue: 'openai/gpt-oss-20b',
  );
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // MongoDB Configuration
  static const String mongodbUri = String.fromEnvironment(
    'MONGODB_URI',
    defaultValue: '',
  );
  static const String mongodbDatabaseName = String.fromEnvironment(
    'MONGODB_DATABASE',
    defaultValue: 'blooddonation',
  );
  static const String mongodbStorageCollection = String.fromEnvironment(
    'MONGODB_STORAGE_COLLECTION',
    defaultValue: 'app_storage',
  );

  // Feature flags
  static const bool enableLogging = true;
  static const bool enableAnalytics = true;
  static const bool mockApiEnabled = false;

  // Blood groups
  static const List<String> bloodGroups = [
    'O+',
    'O-',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
  ];

  // Validation
  static const int minAge = 18;
  static const int maxAge = 70;
  static const int minDonationUnits = 1;
  static const int maxDonationUnits = 5;
  static const int minInventoryUnits = 5;

  // UI
  static const int debounceMs = 500;
  static const int animationDurationMs = 300;
}
