import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../profile/profile_providers.dart';
import 'clay_avatar.dart';

class AvatarScreen extends ConsumerWidget {
  const AvatarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? Colors.white60 : AppTheme.muted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text('آدمک من', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('شخصیت خمیری VITALYX', style: TextStyle(color: AppTheme.blue, fontWeight: FontWeight.w600)),
        const SizedBox(height: 18),
        Container(
          height: 370,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF203C59), Color(0xFF14263C)]
                  : const [Color(0xFFEAF7FF), Color(0xFFDCEEFF), Color(0xFFF8FCFF)],
            ),
            border: Border.all(color: AppTheme.blue.withValues(alpha: .14)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.blue.withValues(alpha: .08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 18,
                child: Text('همراه مسیر تو', style: TextStyle(color: isDark ? Colors.white70 : AppTheme.ink, fontWeight: FontWeight.w700)),
              ),
              profile.when(
                loading: () => const CircularProgressIndicator(),
                error: (error, stack) => Text('بارگذاری پروفایل انجام نشد', style: TextStyle(color: muted)),
                data: (value) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 22),
                    ClayAvatar(profile: value, size: 270),
                    const SizedBox(height: 5),
                    Text(
                      value.displayName.isEmpty ? 'شخصیت من' : value.displayName,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: isDark ? Colors.white : AppTheme.ink),
                    ),
                    Text(
                      value.heightCm == null || value.weightKg == null
                          ? 'برای شخصی‌سازی، قد و وزن را در پروفایل ثبت کن'
                          : 'تناسبات نمایشی بر اساس اطلاعات پروفایل',
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('شخصی‌سازی', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19)),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: const Icon(Icons.tune_rounded, color: AppTheme.blue),
            title: const Text('قد و وزن شخصیت'),
            subtitle: const Text('با ویرایش اطلاعات پروفایل، تناسبات آدمک هم تغییر می‌کند.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => DefaultTabController.maybeOf(context),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.face_retouching_natural, color: AppTheme.blue),
            title: const Text('چهره و رنگ‌ها'),
            subtitle: const Text('انتخاب چهره، مو و لباس در مرحله بعدی توسعه اضافه می‌شود.'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'این آدمک یک نمایش گرافیکی و انگیزشی است؛ از روی آن نمی‌توان درصد چربی، ترکیب بدن یا وضعیت پزشکی را تعیین کرد.',
          style: TextStyle(color: muted, fontSize: 11, height: 1.6),
        ),
      ],
    );
  }
}
