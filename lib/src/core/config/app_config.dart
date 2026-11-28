class AppConfig {
  const AppConfig({
    required this.supabaseConfigured,
    required this.backendUrl,
  });

  final bool supabaseConfigured;
  final String backendUrl;

  bool get backendConfigured => backendUrl.startsWith('https://');
}
