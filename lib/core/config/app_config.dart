enum AppEnvironment { development, staging, production }

class AppConfig {
  static late AppConfig _instance;
  static AppConfig get instance => _instance;

  final AppEnvironment environment;
  final String baseUrl;
  final String appName;
  final bool enableLogging;

  AppConfig._({
    required this.environment,
    required this.baseUrl,
    required this.appName,
    required this.enableLogging,
  });

  static void initialize(AppEnvironment env) {
    _instance = switch (env) {
      AppEnvironment.development => AppConfig._(
          environment: env,
          baseUrl: 'https://dev-api.example.com',
          appName: 'Starter Dev',
          enableLogging: true,
        ),
      AppEnvironment.staging => AppConfig._(
          environment: env,
          baseUrl: 'https://staging-api.example.com',
          appName: 'Starter Staging',
          enableLogging: true,
        ),
      AppEnvironment.production => AppConfig._(
          environment: env,
          baseUrl: 'https://api.example.com',
          appName: 'Starter',
          enableLogging: false,
        ),
    };
  }

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isProduction => environment == AppEnvironment.production;
}
