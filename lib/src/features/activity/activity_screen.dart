import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_surface.dart';
import '../water/water_screen.dart';
import 'health_connect_repository.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _health = HealthConnectRepository();
  HealthSnapshot? _snapshot;
  bool _loading = false;
  String? _error;

  Future<void> _connect() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _health.connectAndRead();
      if (!mounted) return;
      setState(() => _snapshot = result);
      if (!result.stepsAuthorized && !result.weightAuthorized) {
        setState(() => _error =
            'مجوزی برای خواندن قدم یا وزن داده نشد. می‌توانی بعداً از تنظیمات Health Connect دسترسی بدهی.');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error =
          'اتصال به Health Connect انجام نشد. بررسی کن دستگاهت از آن پشتیبانی کند و دوباره تلاش کن.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _date(DateTime? value) {
    if (value == null) return 'تاریخ ثبت در دسترس نیست';
    return '${value.year}/${value.month.toString().padLeft(2, '0')}/${value.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text('فعالیت و تندرستی',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text(
          'داده‌های واقعی دستگاه و برنامه‌های سلامت متصل‌شده',
          style: TextStyle(color: AppTheme.muted, height: 1.6),
        ),
        const SizedBox(height: 18),
        GlassSurface(
          radius: 26,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.health_and_safety_rounded,
                      color: AppTheme.blue, size: 25),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('اتصال به Health Connect',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'با اجازه تو، VITALYX می‌تواند قدم‌ها و آخرین وزن ثبت‌شده را بخواند. هیچ داده‌ای بدون اجازه خوانده یا به سرویس سلامت نوشته نمی‌شود.',
                style: TextStyle(color: AppTheme.muted, height: 1.6),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loading ? null : _connect,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.sync_rounded),
                label: Text(_loading ? 'در حال اتصال...' : 'اتصال و همگام‌سازی'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: const TextStyle(
                        color: Colors.deepOrange, height: 1.5)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.directions_walk_rounded,
                title: 'قدم امروز',
                value: snapshot?.stepsAuthorized == true
                    ? (snapshot!.stepsToday ?? 0).toString()
                    : '—',
                detail: snapshot?.stepsAuthorized == true
                    ? 'داده خوانده‌شده از Health Connect'
                    : 'برای نمایش، مجوز قدم لازم است',
                color: AppTheme.blue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.monitor_weight_outlined,
                title: 'آخرین وزن',
                value: snapshot?.latestWeightKg == null
                    ? '—'
                    : '${snapshot!.latestWeightKg!.toStringAsFixed(1)} kg',
                detail: snapshot?.latestWeightKg == null
                    ? 'هنوز داده‌ای دریافت نشده'
                    : _date(snapshot!.weightMeasuredAt),
                color: const Color(0xFF27A98A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            leading: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppTheme.cyan.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.water_drop_rounded,
                  color: AppTheme.blue),
            ),
            title: const Text('آب‌رسانی',
                style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('ثبت نوشیدن آب، هدف شخصی و تاریخچه روزانه'),
            trailing:
                const Icon(Icons.chevron_left, color: AppTheme.blue),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WaterScreen()),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'دسترسی به قدم‌ها و وزن به دستگاه، نسخه Health Connect و مجوزهای انتخابی تو وابسته است. نبود داده به معنی صفر بودن فعالیت نیست.',
          style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) => GlassSurface(
        padding: const EdgeInsets.all(15),
        radius: 22,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 5),
            Text(detail,
                style: const TextStyle(
                    color: AppTheme.muted, fontSize: 10, height: 1.4)),
          ],
        ),
      );
}
