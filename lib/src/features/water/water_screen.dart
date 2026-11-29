import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'water_repository.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});
  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  List<WaterEntry> _entries = const [];
  int? _goal;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await WaterRepository.loadEntries();
    final goal = await WaterRepository.loadDailyGoal();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _goal = goal;
      _loading = false;
    });
  }

  int get _todayTotal {
    final now = DateTime.now();
    return _entries.where((entry) =>
      entry.consumedAt.year == now.year &&
      entry.consumedAt.month == now.month &&
      entry.consumedAt.day == now.day,
    ).fold(0, (sum, entry) => sum + entry.amountMl);
  }

  Future<void> _add(int amount) async {
    setState(() => _saving = true);
    try {
      await WaterRepository.addEntry(amount);
      await _load();
    } catch (_) {
      _message('ثبت آب انجام نشد. دوباره تلاش کن.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editGoal() async {
    final controller = TextEditingController(text: _goal?.toString() ?? '');
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('هدف روزانه آب'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'مقدار به میلی‌لیتر'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
          FilledButton(
            onPressed: () {
              var digits = controller.text.trim();
              const fa = '۰۱۲۳۴۵۶۷۸۹';
              const ar = '٠١٢٣٤٥٦٧٨٩';
              for (var i = 0; i < 10; i++) {
                digits = digits.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
              }
              final value = int.tryParse(digits);
              if (value == null || value < 500 || value > 10000) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('هدف باید بین ۵۰۰ تا ۱۰۰۰۰ میلی‌لیتر باشد.')),
                );
                return;
              }
              Navigator.pop(dialogContext, value);
            },
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    await WaterRepository.saveDailyGoal(result);
    if (mounted) setState(() => _goal = result);
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final progress = _goal == null ? null : (_todayTotal / _goal!).clamp(0.0, 1.0).toDouble();
    return Scaffold(
      appBar: AppBar(title: const Text('آب‌رسانی')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE1F5FF), Color(0xFFF5FBFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: AppTheme.cyan.withValues(alpha: .2)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.water_drop_rounded, size: 34, color: AppTheme.blue),
                      const SizedBox(height: 8),
                      Text(_todayTotal.toString() + ' ml', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.ink)),
                      const Text('مجموع ثبت‌شده امروز', style: TextStyle(color: AppTheme.muted)),
                      const SizedBox(height: 18),
                      if (progress != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: AppTheme.blue.withValues(alpha: .12),
                            color: AppTheme.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text((progress * 100).round().toString() + '٪ از هدف شخصی تو', style: const TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w600)),
                      ] else
                        const Text('برای نمایش میزان پیشرفت، هدف شخصی خودت را تنظیم کن.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted)),
                      TextButton.icon(
                        onPressed: _editGoal,
                        icon: const Icon(Icons.tune),
                        label: Text(_goal == null ? 'تنظیم هدف شخصی' : 'ویرایش هدف (' + _goal.toString() + ' ml)'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text('ثبت یک لیوان آب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final amount in [150, 250, 350, 500])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 7),
                          child: OutlinedButton(
                            onPressed: _saving ? null : () => _add(amount),
                            child: Text(amount.toString() + ' ml', style: const TextStyle(fontSize: 11)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('سوابق ثبت‌شده', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                if (_entries.isEmpty)
                  const Card(child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('هنوز آبی ثبت نکرده‌ای.', style: TextStyle(color: AppTheme.muted)),
                  ))
                else
                  ..._entries.take(30).map((entry) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.water_drop_outlined, color: AppTheme.blue),
                      title: Text(entry.amountMl.toString() + ' میلی‌لیتر'),
                      subtitle: Text(entry.consumedAt.year.toString() + '/' +
                        entry.consumedAt.month.toString().padLeft(2, '0') + '/' +
                        entry.consumedAt.day.toString().padLeft(2, '0')),
                      trailing: Text(entry.consumedAt.hour.toString().padLeft(2, '0') + ':' +
                        entry.consumedAt.minute.toString().padLeft(2, '0')),
                    ),
                  )),
                const SizedBox(height: 10),
                const Text(
                  'نیاز به آب در افراد مختلف و با توجه به شرایط، فعالیت و آب‌وهوا فرق می‌کند. هدف را به‌عنوان تنظیم شخصی وارد کن؛ این برنامه مقدار پزشکی ثابتی تجویز نمی‌کند.',
                  style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6),
                ),
              ],
            ),
    );
  }
}
