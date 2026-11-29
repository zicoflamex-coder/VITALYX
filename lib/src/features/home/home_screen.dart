import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../activity/activity_screen.dart';
import '../avatar/avatar_screen.dart';
import '../coach/coach_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/profile_providers.dart';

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
            NavigationDestination(icon: const Icon(Icons.face_3_outlined), label: labels[3]),
            NavigationDestination(icon: const Icon(Icons.account_circle_outlined), label: labels[4]),
          ],
        ),
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final isFa = ref.watch(localeProvider).languageCode == 'fa';
    final ink = Theme.of(context).colorScheme.onSurface;
    final muted = Theme.of(context).textTheme.bodyMedium?.color ?? AppTheme.muted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('VITALYX', style: TextStyle(fontSize: 13, letterSpacing: 3, color: AppTheme.blue, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(isFa ? 'مسیر سلامتی تو' : 'Your wellness journey', style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(isFa ? 'هر قدم، یک پیشرفت واقعی.' : 'Every step is real progress.', style: TextStyle(color: muted)),
                ],
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.cyan.withValues(alpha: .14),
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.blue.withValues(alpha: .15)),
              ),
              child: const Icon(Icons.person_rounded, color: AppTheme.blue),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE3F5FF), Color(0xFFF5FAFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: AppTheme.blue.withValues(alpha: .12)),
            boxShadow: [
              BoxShadow(color: AppTheme.blue.withValues(alpha: .08), blurRadius: 22, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isFa ? 'خلاصه امروز' : 'Today at a glance', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.ink)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Metric(icon: Icons.directions_walk, value: '—', label: isFa ? 'قدم' : 'Steps'),
                  _Metric(icon: Icons.local_fire_department_outlined, value: '—', label: isFa ? 'کالری' : 'Calories'),
                  _Metric(icon: Icons.water_drop_outlined, value: '—', label: isFa ? 'آب' : 'Water'),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                isFa ? 'آمار فقط پس از اتصال منبع داده یا ثبت دستی نمایش داده می‌شود.' : 'Metrics appear only after a real data source is connected or entries are logged.',
                style: const TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                const Icon(Icons.face_3_rounded, color: AppTheme.blue, size: 32),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isFa ? 'شخصیت خمیری تو' : 'Your clay companion', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 5),
                      profile.when(
                        loading: () => Text(isFa ? 'در حال بارگذاری پروفایل...' : 'Loading profile...', style: TextStyle(color: muted, fontSize: 12)),
                        error: (e, s) => Text(isFa ? 'پروفایل در دسترس نیست.' : 'Profile unavailable.', style: TextStyle(color: muted, fontSize: 12)),
                        data: (p) => Text(
                          p.heightCm != null && p.weightKg != null
                              ? (isFa ? 'قد و وزن ثبت شده؛ ظاهر آدمک شخصی‌سازی شده است.' : 'Height and weight saved; avatar personalized.')
                              : (isFa ? 'قد و وزن را در پروفایل ثبت کن تا آدمک شخصی شود.' : 'Add your height and weight to personalize the avatar.'),
                          style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: AppTheme.blue),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.auto_awesome,
          title: isFa ? 'مربی هوشمند' : 'AI Coach',
          description: isFa ? 'اتصال امن Backend و ارزیابی اولیه هنوز لازم است.' : 'Secure backend and onboarding are still required.',
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.flag_outlined,
          title: isFa ? 'هدف روزانه' : 'Daily goal',
          description: isFa ? 'هدف‌ها پس از دریافت اطلاعات و بررسی شرایط ایمنی تنظیم می‌شوند.' : 'Goals are set after profile intake and safety checks.',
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
      Icon(icon, color: AppTheme.blue),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppTheme.ink)),
      Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
    ],
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.description});
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.blue, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 5),
                Text(description, style: const TextStyle(color: AppTheme.muted, height: 1.5, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
