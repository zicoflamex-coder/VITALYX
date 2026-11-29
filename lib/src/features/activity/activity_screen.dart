import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../water/water_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
    children: [
      const Text('فعالیت و تندرستی', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text(
        'داده‌های حسگر تا زمان اتصال و دریافت مجوز نمایش داده نمی‌شوند.',
        style: TextStyle(color: AppTheme.muted, height: 1.6),
      ),
      const SizedBox(height: 18),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.directions_walk_rounded, size: 34, color: AppTheme.blue),
              const SizedBox(height: 12),
              const Text('قدم‌های امروز', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 7),
              const Text('هنوز منبع قدم‌شمار متصل نشده است.', style: TextStyle(color: AppTheme.muted)),
              const SizedBox(height: 12),
              const Text(
                'اتصال حسگر و Health Connect هنوز پیاده‌سازی نشده است؛ تا آن زمان عدد ساختگی نمایش داده نمی‌شود.',
                style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.5),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.cyan.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.water_drop_rounded, color: AppTheme.blue),
          ),
          title: const Text('آب‌رسانی', style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('ثبت نوشیدن آب، هدف شخصی و تاریخچه روزانه'),
          trailing: const Icon(Icons.chevron_left, color: AppTheme.blue),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const WaterScreen()),
          ),
        ),
      ),
    ],
  );
}
