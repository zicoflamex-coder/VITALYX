import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_surface.dart';
import '../activity/activity_screen.dart';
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

  static const pages = [
    _Dashboard(),
    WorkoutScreen(),
    NutritionScreen(),
    ActivityScreen(),
    CoachScreen(),
    ProfileScreen(),
  ];
  static const labels = ['خانه', 'تمرین', 'تغذیه', 'فعالیت', 'مربی', 'پروفایل'];
  static const icons = [
    Icons.home_rounded,
    Icons.fitness_center_rounded,
    Icons.restaurant_rounded,
    Icons.directions_walk_rounded,
    Icons.auto_awesome_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: Theme.of(context).brightness == Brightness.dark
                  ? const [Color(0xFF0D1827), Color(0xFF13253A), Color(0xFF0D1827)]
                  : const [Color(0xFFF7FBFF), Color(0xFFEDF6FF), Color(0xFFF8FBFF)],
            ),
          ),
          child: SafeArea(child: IndexedStack(index: index, children: pages)),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF17283D).withValues(alpha: .86)
                        : Colors.white.withValues(alpha: .78),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppTheme.blue.withValues(alpha: .16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.blue.withValues(alpha: .10),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: List.generate(labels.length, (i) {
                      final selected = index == i;
                      return Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => index = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.blue.withValues(alpha: .12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  icons[i],
                                  size: 21,
                                  color: selected
                                      ? AppTheme.blue
                                      : AppTheme.muted,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  labels[i],
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: selected
                                        ? FontWeight.w900
                                        : FontWeight.w600,
                                    color: selected
                                        ? AppTheme.blue
                                        : AppTheme.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final now = DateTime.now();
    final greeting =
        now.hour < 12 ? 'صبح بخیر' : now.hour < 18 ? 'روز بخیر' : 'شب بخیر';

    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          const Center(child: Text('بارگذاری داشبورد ناموفق بود.')),
      data: (user) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'VITALYX',
                      style: TextStyle(
                        color: AppTheme.blue,
                        fontSize: 12,
                        letterSpacing: 2.6,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$greeting، ${user.displayName}',
                      style: const TextStyle(
                          fontSize: 23, fontWeight: FontWeight.w900),
                    ),
                    const Text(
                      'امروز را با یک انتخاب خوب شروع کن.',
                      style:
                          TextStyle(color: AppTheme.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.blue.withValues(alpha: .10),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppTheme.blue.withValues(alpha: .18)),
                ),
                child: IconButton(
                  onPressed: () => ref.read(themeModeProvider.notifier).state =
                      Theme.of(context).brightness == Brightness.dark
                          ? ThemeMode.light
                          : ThemeMode.dark,
                  icon: const Icon(Icons.brightness_6_outlined,
                      color: AppTheme.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassSurface(
            radius: 28,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.blue.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(Icons.flag_rounded,
                          color: AppTheme.blue),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('مسیر امروز تو',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w900)),
                    ),
                    const Icon(Icons.more_horiz, color: AppTheme.muted),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  user.primaryGoal.isEmpty
                      ? 'هدف سلامتی‌ات را دنبال کن'
                      : user.primaryGoal,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  'برنامه تمرین، تغذیه و فعالیتت را در یک مسیر منظم مدیریت کن.',
                  style: TextStyle(
                      color: AppTheme.muted, height: 1.55, fontSize: 12),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _go(context, const WorkoutScreen()),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('شروع تمرین'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _go(context, const NutritionScreen()),
                        icon: const Icon(Icons.restaurant_outlined),
                        label: const Text('ثبت غذا'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text('نمای کلی امروز',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
              Text(
                '${now.day}/${now.month}/${now.year}',
                style:
                    const TextStyle(color: AppTheme.muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.62,
            children: [
              _StatTile(
                icon: Icons.directions_walk_rounded,
                title: 'قدم‌ها',
                value: 'اتصال سلامت',
                color: const Color(0xFF4A9DE5),
                onTap: () => _go(context, const ActivityScreen()),
              ),
              _StatTile(
                icon: Icons.local_fire_department_rounded,
                title: 'کالری فعال',
                value: 'نیازمند اتصال',
                color: const Color(0xFFFF9B59),
                onTap: () => _go(context, const ActivityScreen()),
              ),
              _StatTile(
                icon: Icons.water_drop_rounded,
                title: 'آب امروز',
                value: 'ثبت و مشاهده',
                color: const Color(0xFF36B7D9),
                onTap: () => _go(context, const WaterScreen()),
              ),
              _StatTile(
                icon: Icons.monitor_weight_outlined,
                title: 'وزن و اندازه‌ها',
                value: 'ثبت پیشرفت',
                color: const Color(0xFF27A98A),
                onTap: () => _go(context, const ProfileScreen()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('بخش‌های VITALYX',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          _ActionCard(
            icon: Icons.fitness_center_rounded,
            color: const Color(0xFF4B91DD),
            title: 'برنامه تمرینی',
            subtitle: 'جلسه‌ها، حرکت‌ها و ثبت عملکرد',
            onTap: () => _go(context, const WorkoutScreen()),
          ),
          const SizedBox(height: 9),
          _ActionCard(
            icon: Icons.restaurant_menu_rounded,
            color: const Color(0xFFE6A35A),
            title: 'تغذیه و وعده‌ها',
            subtitle: 'ثبت غذا و پیگیری الگوی غذایی',
            onTap: () => _go(context, const NutritionScreen()),
          ),
          const SizedBox(height: 9),
          _ActionCard(
            icon: Icons.health_and_safety_rounded,
            color: const Color(0xFF27A98A),
            title: 'سلامت و فعالیت',
            subtitle: 'اتصال قدم‌ها و داده‌های سلامت',
            onTap: () => _go(context, const ActivityScreen()),
          ),
          const SizedBox(height: 9),
          _ActionCard(
            icon: Icons.auto_awesome_rounded,
            color: const Color(0xFF8D85D8),
            title: 'مربی هوشمند',
            subtitle: 'پرسش و راهنمایی بر اساس اطلاعات ثبت‌شده',
            onTap: () => _go(context, const CoachScreen()),
          ),
          const SizedBox(height: 18),
          const Text(
            'اطلاعات سلامت فقط از منبع واقعی یا ورودی خودت نمایش داده می‌شوند. اگر منبعی متصل نباشد، عدد ساختگی جایگزین آن نمی‌شود.',
            style: TextStyle(
                color: AppTheme.muted, fontSize: 11, height: 1.6),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: GlassSurface(
          padding: const EdgeInsets.all(14),
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 9),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      color: AppTheme.muted, fontSize: 10)),
            ],
          ),
        ),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color),
          ),
          title: Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          subtitle: Text(subtitle,
              style:
                  const TextStyle(color: AppTheme.muted, fontSize: 10)),
          trailing:
              const Icon(Icons.chevron_left_rounded, color: AppTheme.blue),
        ),
      );
}
