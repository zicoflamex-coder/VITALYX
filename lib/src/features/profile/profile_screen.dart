import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isFa = locale.languageCode == 'fa';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(isFa ? 'پروفایل و تنظیمات' : 'Profile & Settings',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        Card(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text(isFa ? 'حساب کاربری' : 'Account'),
          subtitle: Text(isFa ? 'پس از اتصال Supabase فعال می‌شود' : 'Enabled after Supabase setup'),
        )),
        const SizedBox(height: 12),
        Card(child: SwitchListTile(
          value: locale.languageCode == 'en',
          onChanged: (value) => ref.read(localeProvider.notifier).state = Locale(value ? 'en' : 'fa'),
          title: Text(isFa ? 'زبان برنامه' : 'App language'),
          subtitle: Text(isFa ? 'فارسی / English' : 'English / فارسی'),
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(isFa ? 'تغییر پوسته' : 'Theme'),
          subtitle: Text(isFa ? 'روشن یا تاریک' : 'Light or dark'),
          trailing: DropdownButton<ThemeMode>(
            value: ref.watch(themeModeProvider),
            items: const [
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
            ],
            onChanged: (value) {
              if (value != null) ref.read(themeModeProvider.notifier).state = value;
            },
          ),
        )),
        const SizedBox(height: 12),
        Card(child: ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(isFa ? 'حریم خصوصی و داده‌ها' : 'Privacy & data'),
          subtitle: Text(isFa ? 'مدیریت مجوزها و حذف حساب در نسخه متصل' : 'Permissions and account deletion in connected release'),
        )),
      ],
    );
  }
}
