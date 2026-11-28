import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/config/app_config.dart';
import 'coach_repository.dart';

final coachRepositoryProvider = Provider<CoachRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return CoachRepository(backendUrl: config.backendUrl);
});

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final controller = TextEditingController();
  String response = 'برای فعال شدن مربی، ابتدا بک‌اند امن VITALYX را تنظیم کنید.';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFa = ref.watch(localeProvider).languageCode == 'fa';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(isFa ? 'مربی هوشمند' : 'AI Coach', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(isFa ? 'مربی باید بر اساس اطلاعات تأییدشده تو پاسخ دهد؛ نه حدس و توصیه عمومی.' : 'Your coach should use verified context, not guesses.'),
        const SizedBox(height: 20),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(response, style: const TextStyle(height: 1.6)),
        )),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: isFa ? 'پیامت را بنویس...' : 'Write your message...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () async {
            if (controller.text.trim().isEmpty) return;
            final result = await ref.read(coachRepositoryProvider).sendMessage(controller.text.trim());
            if (!mounted) return;
            setState(() => response = result);
          },
          icon: const Icon(Icons.send),
          label: Text(isFa ? 'ارسال پیام' : 'Send message'),
        ),
      ],
    );
  }
}
