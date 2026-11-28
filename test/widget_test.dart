import 'package:flutter_test/flutter_test.dart';
import 'package:vitalyx/src/core/config/app_config.dart';

void main() {
  test('backend is disabled when URL is missing', () {
    const config = AppConfig(supabaseConfigured: false, backendUrl: '');
    expect(config.backendConfigured, isFalse);
  });

  test('backend accepts HTTPS endpoint only', () {
    const config = AppConfig(supabaseConfigured: false, backendUrl: 'https://api.example.test');
    expect(config.backendConfigured, isTrue);
  });
}
