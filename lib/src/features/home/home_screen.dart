import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../activity/activity_screen.dart';
import '../avatar/avatar_screen.dart';
import '../avatar/clay_avatar.dart';
import '../coach/coach_screen.dart';
import '../nutrition/nutrition_screen.dart';
import '../profile/profile_providers.dart';
import '../profile/profile_screen.dart';
import '../water/water_screen.dart';
import '../workout/workout_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int index = 0;
  static const pages = [ _Dashboard(), WorkoutScreen(), NutritionScreen(), ActivityScreen(), CoachScreen(), ProfileScreen() ];
  static const labels = ['خانه', 'تمرین', 'تغذیه', 'فعالیت', 'مربی', 'پروفایل'];
  static const icons = [Icons.home_rounded, Icons.fitness_center_rounded, Icons.restaurant_rounded, Icons.directions_walk_rounded, Icons.auto_awesome_rounded, Icons.person_rounded];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: index, children: pages)),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: List.generate(labels.length, (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i])),
    ),
  );
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'صبح بخیر' : now.hour < 18 ? 'روز بخیر' : 'شب بخیر';
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const Center(child: Text('بارگذاری داشبورد ناموفق بود.')),
      data: (user) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('VITALYX', style: TextStyle(color: AppTheme.blue, fontSize: 12, letterSpacing: 2.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text('$greeting، ${user.displayName}', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
              const Text('امروز برای خودت یک قدم بردار.', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
            ])),
            IconButton(
              onPressed: () => ref.read(themeModeProvider.notifier).state = Theme.of(context).brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
              icon: const Icon(Icons.brightness_6_outlined, color: AppTheme.blue),
            ),
          ]),
          const SizedBox(height: 16),
          _companionCard(context, user),
          const SizedBox(height: 18),
          Row(children: [
            const Expanded(child: Text('نمای کلی امروز', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
            Text(now.day.toString() + '/' + now.month.toString() + '/' + now.year.toString(), style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
          ]),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.65,
            children: const [
              _StatTile(icon: Icons.directions_walk, title: 'قدم‌ها', value: 'اتصال لازم است', color: Color(0xFF4A9DE5)),
              _StatTile(icon: Icons.local_fire_department, title: 'کالری فعال', value: 'اتصال لازم است', color: Color(0xFFFF9B59)),
              _StatTile(icon: Icons.water_drop, title: 'آب امروز', value: 'ثبت و مشاهده', color: Color(0xFF36B7D9), water: true),
              _StatTile(icon: Icons.bedtime, title: 'خواب', value: 'اتصال لازم است', color: Color(0xFF8D85D8)),
            ],
          ),
          const SizedBox(height: 18),
          const Text('برنامه‌های من', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          _ActionCard(icon: Icons.fitness_center_rounded, color: const Color(0xFF4B91DD), title: 'برنامه تمرینی امروز', subtitle: 'حرکت‌ها را ببین و انجام‌شدنشان را ثبت کن', onTap: () => _go(context, const WorkoutScreen())),
          const SizedBox(height: 9),
          _ActionCard(icon: Icons.restaurant_menu_rounded, color: const Color(0xFFE6A35A), title: 'برنامه غذایی', subtitle: 'وعده‌ها و عادت‌های غذایی‌ات را ثبت کن', onTap: () => _go(context, const NutritionScreen())),
          const SizedBox(height: 9),
          _ActionCard(icon: Icons.monitor_weight_outlined, color: const Color(0xFF4CB8A7), title: 'وزن و اندازه‌گیری بدن', subtitle: 'اطلاعات فعلی و وزن هدف را در پروفایل مدیریت کن', onTap: () => _go(context, const ProfileScreen())),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(color: const Color(0xFFF0F7FF), borderRadius: BorderRadius.circular(23), border: Border.all(color: AppTheme.blue.withValues(alpha: .10))),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline, color: AppTheme.blue), SizedBox(width: 10),
              Expanded(child: Text('آمار قدم، کالری و خواب تا اتصال منبع واقعی نمایش داده نمی‌شود. VITALYX داده ساختگی تولید نمی‌کند.', style: TextStyle(color: AppTheme.ink, fontSize: 12, height: 1.6))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _companionCard(BuildContext context, dynamic user) => InkWell(
    onTap: () => _go(context, const AvatarScreen()),
    borderRadius: BorderRadius.circular(27),
    child: Container(
      height: 218, padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(colors: [Color(0xFFDFF3FF), Color(0xFFF4FAFF)], begin: Alignment.topRight, end: Alignment.bottomLeft),
        border: Border.all(color: AppTheme.blue.withValues(alpha: .12)),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('همراه سلامتی تو', style: TextStyle(color: AppTheme.blue, fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 8),
          const Text('هر روز قوی‌تر شو!', style: TextStyle(color: AppTheme.ink, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          const Text('شخصیتت را بساز و مسیر پیشرفتت را دنبال کن.', style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.5)),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8), decoration: BoxDecoration(color: AppTheme.blue, borderRadius: BorderRadius.circular(20)), child: const Text('شخصی‌سازی شخصیت', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))),
        ])),
        const SizedBox(width: 4),
        ClayAvatar(profile: user, size: 188),
      ]),
    ),
  );

  void _go(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.title, required this.value, required this.color, this.water = false});
  final IconData icon; final String title; final String value; final Color color; final bool water;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: water ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WaterScreen())) : null,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.blue.withValues(alpha: .08))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 21), const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 3), Text(value, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
      ]),
    ),
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon; final Color color; final String title; final String subtitle; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap, contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: color)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
      trailing: const Icon(Icons.chevron_left_rounded, color: AppTheme.blue),
    ),
  );
}
