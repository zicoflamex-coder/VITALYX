import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../activity/activity_screen.dart';
import '../avatar/avatar_screen.dart';
import '../coach/coach_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int index = 0;

  static const pages = [
    _Dashboard(),
    ActivityScreen(),
    CoachScreen(),
    AvatarScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isFa = ref.watch(localeProvider).languageCode == 'fa';
    final labels = isFa
        ? ['خانه', 'فعالیت', 'مربی AI', 'آدمک', 'پروفایل']
        : ['Home', 'Activity', 'AI Coach', 'Avatar', 'Profile'];

    return Directionality(
      textDirection: isFa ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: SafeArea(child: pages[index]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_outlined), label: labels[0]),
            NavigationDestination(icon: const Icon(Icons.directions_walk), label: labels[1]),
            NavigationDestination(icon: const Icon(Icons.auto_awesome), label: labels[2]),
            NavigationDestination(icon: const Icon(Icons.person_3_outlined), label: labels[3]),
            NavigationDestination(icon: const Icon(Icons.account_circle_outlined), label: labels[4]),
          ],
        ),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('VITALYX', style: TextStyle(fontSize: 13, letterSpacing: 3, color: AppTheme.cyan, fontWeight: FontWeight.w800)),
                  SizedBox(height: 8),
                  Text('مسیر سلامتی تو', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                  SizedBox(height: 4),
                  Text('هر قدم، یک پیشرفت واقعی.', style: TextStyle(color: Colors.white60)),
                ],
              ),
            ),
            CircleAvatar(
              radius: 25,
              backgroundColor: AppTheme.panel,
              child: Icon(Icons.person_outline, color: AppTheme.cyan),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF183D60), Color(0xFF12243B)]),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppTheme.cyan.withValues(alpha: .25)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('خلاصه امروز', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Metric(icon: Icons.directions_walk, value: '—', label: 'قدم'),
                  _Metric(icon: Icons.local_fire_department_outlined, value: '—', label: 'کالری تخمینی'),
                  _Metric(icon: Icons.water_drop_outlined, value: '—', label: 'آب'),
                ],
              ),
              SizedBox(height: 16),
              Text('پس از اتصال حسگرها و ثبت اطلاعات، آمار واقعی اینجا نمایش داده می‌شود.',
                style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.6)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _SectionCard(
          icon: Icons.auto_awesome,
          title: 'مربی هوشمند',
          subtitle: 'برای دریافت برنامه شخصی، ابتدا ارزیابی اولیه را تکمیل کن.',
          tag: 'آماده راه‌اندازی',
        ),
        const SizedBox(height: 12),
        const _SectionCard(
          icon: Icons.person_3_outlined,
          title: 'همراه سه‌بعدی تو',
          subtitle: 'شخصیتت را بساز؛ مدل سه‌بعدی و آیتم‌ها در مرحله اتصال دارایی‌ها فعال می‌شوند.',
          tag: 'Avatar Studio',
        ),
        const SizedBox(height: 12),
        const _SectionCard(
          icon: Icons.flag_outlined,
          title: 'هدف روزانه',
          subtitle: 'هدف فعالیت پس از ارزیابی ایمنی و ثبت اطلاعات پایه تعیین می‌شود.',
          tag: 'هنوز تنظیم نشده',
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: AppTheme.cyan),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
    ],
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.icon, required this.title, required this.subtitle, required this.tag});
  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.cyan, size: 28),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(color: Colors.white60, height: 1.5, fontSize: 12)),
              const SizedBox(height: 8),
              Text(tag, style: const TextStyle(color: AppTheme.cyan, fontSize: 11)),
            ],
          )),
        ],
      ),
    ),
  );
}
