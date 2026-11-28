import 'dart:convert';
import 'package:http/http.dart' as http;

class CoachRepository {
  CoachRepository({required this.backendUrl});
  final String backendUrl;

  Future<String> sendMessage(String message) async {
    if (!backendUrl.startsWith('https://')) {
      return 'اتصال مربی هنوز تنظیم نشده است. ابتدا VITALYX_BACKEND_URL و بک‌اند امن را پیکربندی کنید.';
    }
    try {
      final uri = Uri.parse('$backendUrl/coach/chat');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message,
          'locale': 'fa',
          'context': <String, Object?>{},
        }),
      ).timeout(const Duration(seconds: 25));

      if (response.statusCode != 200) {
        return 'سرویس مربی موقتاً در دسترس نیست (${response.statusCode}).';
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['reply'] as String?) ?? 'پاسخ معتبری دریافت نشد.';
    } catch (_) {
      return 'ارتباط با مربی برقرار نشد. اتصال اینترنت و وضعیت سرور را بررسی کنید.';
    }
  }
}
