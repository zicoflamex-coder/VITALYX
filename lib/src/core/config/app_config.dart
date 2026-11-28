import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppConfig {
  const AppConfig({
    required this.supabaseConfigured,
    required this.backendUrl,
  });

  final bool supabaseConfigured;
  final String backendUrl;

  bool get backendConfigured => backendUrl.startsWith('https://');
}

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig(
    supabaseConfigured: Supabase.instance.isInitialized,
    backendUrl: dotenv.env['VITALYX_BACKEND_URL'] ?? '',
  );
});
