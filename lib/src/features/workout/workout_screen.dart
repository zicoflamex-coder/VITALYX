import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../profile/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key});
  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  static const _doneKey = 'workout.completed_today';
  static const _dateKey = 'workout.completed_date';
  final Set<int> _done = {};
  bool _loaded = false;

  static const _moves = [
    ('اسکوات با وزن بدن', 'پا و باسن', '۳ ست × ۱۲ تکرار', Icons.accessibility_new),
    ('شنا روی دیوار یا زمین', 'سینه و بازو', '۳ ست × ۸ تکرار', Icons.fitness_center),
    ('پل باسن', 'باسن و میان‌تنه', '۳ ست × ۱۲ تکرار', Icons.sports_gymnastics),
    ('پلانک اصلاح‌شده', 'میان‌تنه', '۳ ست × ۲۰ ثانیه', Icons.self_improvement),
    ('راه‌رفتن آرام', 'قلب و عروق', '۵ تا ۱۰ دقیقه', Icons.directions_walk),
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (prefs.getString(_dateKey) != today) {
      await prefs.setString(_dateKey, today);
      await prefs.setStringList(_doneKey, []);
    }
    if (!mounted) return;
    setState(() {
      _done.addAll((prefs.getStringList(_doneKey) ?? []).map(int.parse));
      _loaded = true;
    });
  }

  Future<void> _toggle(int index, bool value) async {
    setState(() { value ? _done.add(index) : _done.remove(index); });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_doneKey, _done.map((e) => e.toString()).toList());
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final days = profile?.trainingDays ?? 3;
    final minutes = profile?.sessionMinutes ?? 30;
    final progress = _done.length / _moves.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text('برنامه تمرینی', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('تمرین متناسب با سطح و امکانات تو', style: TextStyle(color: AppTheme.muted)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(colors: [Color(0xFF287FD4), Color(0xFF62B9EE)], begin: Alignment.topRight, end: Alignment.bottomLeft),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('برنامه امروز', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('${minutes} دقیقه · ${_done.length} از ${_moves.length} حرکت', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white30, color: Colors.white)),
            const SizedBox(height: 8),
            Text('${(progress * 100).round()}٪ تکمیل شده · هدف هفتگی: ${days} روز', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('حرکت‌های جلسه', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        if (!_loaded) const Center(child: CircularProgressIndicator()),
        for (var i = 0; i < _moves.length; i++)
          Card(
            child: CheckboxListTile(
              value: _done.contains(i),
              onChanged: (value) => _toggle(i, value ?? false),
              activeColor: AppTheme.blue,
              secondary: Container(width: 44, height: 44, decoration: BoxDecoration(color: AppTheme.cyan.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)), child: Icon(_moves[i].$4, color: AppTheme.blue)),
              title: Text(_moves[i].$1, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${_moves[i].$2} · ${_moves[i].$3}'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
        const SizedBox(height: 12),
        const Text('این یک جلسه نمونه و عمومی است، نه برنامه پزشکی یا نسخه شخصی‌سازی‌شده. در صورت درد یا محدودیت، حرکت را متوقف کن و جایگزین مناسب انتخاب کن.', style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6)),
      ],
    );
  }
}
