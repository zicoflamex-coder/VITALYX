import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_surface.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  static const _key = 'nutrition.meals.v2';
  final _food = TextEditingController();
  final _notes = TextEditingController();
  final _portion = TextEditingController(text: '۱۰۰');
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _fiber = TextEditingController();
  final List<Map<String, String>> _meals = [];
  String _type = 'صبحانه';
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _food.dispose();
    _notes.dispose();
    _portion.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    _fiber.dispose();
    super.dispose();
  }

  double? _number(String value) {
    var text = value.trim()
        .replaceAll('٫', '.')
        .replaceAll('٬', '')
        .replaceAll(',', '.');
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
    }
    return text.isEmpty ? null : double.tryParse(text);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key) ?? prefs.getString('nutrition.meals.v1');
    if (raw != null) {
      try {
        final decoded = (jsonDecode(raw) as List).cast<Map>();
        _meals.addAll(decoded.map(
          (e) => e.map((k, v) => MapEntry(k.toString(), v.toString())),
        ));
      } catch (_) {
        // Ignore a corrupted local diary rather than crashing the screen.
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_meals));
  }

  List<Map<String, String>> get _todayMeals {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _meals.where((m) => (m['date'] ?? '').startsWith(today)).toList();
  }

  double? _sum(List<Map<String, String>> meals, String key) {
    final values = meals
        .map((meal) => _number(meal[key] ?? ''))
        .whereType<double>()
        .toList();
    if (values.isEmpty) return null;
    return values.fold<double>(0, (total, value) => total + value);
  }

  String _format(double? value, {int decimals = 0}) {
    if (value == null) return '—';
    return value.toStringAsFixed(decimals);
  }

  Future<void> _addMeal() async {
    final name = _food.text.trim();
    if (name.isEmpty) {
      _message('نام غذا را وارد کن.');
      return;
    }
    final portion = _number(_portion.text);
    if (portion == null || portion <= 0 || portion > 5000) {
      _message('مقدار غذا باید عددی معتبر بر حسب گرم باشد.');
      return;
    }
    final fields = {
      'calories': _calories,
      'protein': _protein,
      'carbs': _carbs,
      'fat': _fat,
      'fiber': _fiber,
    };
    for (final entry in fields.entries) {
      final value = _number(entry.value.text);
      if (entry.value.text.trim().isNotEmpty &&
          (value == null || value < 0 || value > 10000)) {
        _message('مقدار واردشده برای اطلاعات تغذیه‌ای معتبر نیست.');
        return;
      }
    }

    setState(() => _saving = true);
    _meals.insert(0, {
      'type': _type,
      'food': name,
      'notes': _notes.text.trim(),
      'portion_g': portion.toString(),
      'calories': _number(_calories.text)?.toString() ?? '',
      'protein': _number(_protein.text)?.toString() ?? '',
      'carbs': _number(_carbs.text)?.toString() ?? '',
      'fat': _number(_fat.text)?.toString() ?? '',
      'fiber': _number(_fiber.text)?.toString() ?? '',
      'source': 'manual',
      'date': DateTime.now().toIso8601String(),
    });
    try {
      await _persist();
      _clearForm();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      _meals.removeAt(0);
      _message('ذخیره وعده انجام نشد. دوباره تلاش کن.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _clearForm() {
    _food.clear();
    _notes.clear();
    _portion.text = '۱۰۰';
    _calories.clear();
    _protein.clear();
    _carbs.clear();
    _fat.clear();
    _fiber.clear();
  }

  Future<void> _deleteMeal(Map<String, String> meal) async {
    setState(() => _meals.remove(meal));
    await _persist();
  }

  void _message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  InputDecoration _input(String label, {String? suffix}) => InputDecoration(
        labelText: label,
        suffixText: suffix,
        isDense: true,
      );

  void _openAdd() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('ثبت وعده غذایی',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _type,
                items: ['صبحانه', 'ناهار', 'شام', 'میان‌وعده']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v ?? 'صبحانه'),
                decoration: _input('نوع وعده'),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: _food,
                  decoration: _input('نام غذا')),
              const SizedBox(height: 10),
              TextField(
                controller: _portion,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _input('مقدار مصرف', suffix: 'گرم'),
              ),
              const SizedBox(height: 14),
              const Text('اطلاعات تغذیه‌ای برای همین مقدار مصرف',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 9),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _calories,
                    keyboardType: TextInputType.number,
                    decoration: _input('انرژی', suffix: 'kcal'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _protein,
                    keyboardType: TextInputType.number,
                    decoration: _input('پروتئین', suffix: 'g'),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _carbs,
                    keyboardType: TextInputType.number,
                    decoration: _input('کربوهیدرات', suffix: 'g'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _fat,
                    keyboardType: TextInputType.number,
                    decoration: _input('چربی', suffix: 'g'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _fiber,
                    keyboardType: TextInputType.number,
                    decoration: _input('فیبر', suffix: 'g'),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              TextField(
                controller: _notes,
                decoration: _input('یادداشت (اختیاری)'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _addMeal,
                child: Text(_saving ? 'در حال ذخیره...' : 'ذخیره وعده'),
              ),
              const SizedBox(height: 6),
              const Text(
                'مقادیر تغذیه‌ای را از برچسب محصول یا منبع معتبر وارد کن. فیلد خالی به‌عنوان صفر محاسبه نمی‌شود.',
                style: TextStyle(
                    color: AppTheme.muted, fontSize: 11, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _todayMeals;
    final calories = _sum(today, 'calories');
    final protein = _sum(today, 'protein');
    final carbs = _sum(today, 'carbs');
    final fat = _sum(today, 'fat');
    final fiber = _sum(today, 'fiber');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text('تغذیه من',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('وعده‌ها و مواد مغذی روزانه‌ات را دنبال کن',
            style: TextStyle(color: AppTheme.muted)),
        const SizedBox(height: 18),
        GlassSurface(
          radius: 26,
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded,
                      color: Color(0xFFE89A48), size: 26),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text('انرژی ثبت‌شده امروز',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  Text(_format(calories),
                      style: const TextStyle(
                          fontSize: 25, fontWeight: FontWeight.w900)),
                  const Text(' kcal',
                      style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  _MacroValue(label: 'پروتئین', value: protein, color: AppTheme.blue),
                  _MacroValue(label: 'کربوهیدرات', value: carbs, color: const Color(0xFFE5A34E)),
                  _MacroValue(label: 'چربی', value: fat, color: const Color(0xFF9A83D8)),
                  _MacroValue(label: 'فیبر', value: fiber, color: const Color(0xFF29A98A)),
                ],
              ),
              const SizedBox(height: 13),
              Text('${today.length} وعده ثبت‌شده امروز',
                  style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(
              child: Text('تاریخچه وعده‌ها',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            FilledButton.icon(
              onPressed: _openAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('ثبت غذا'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_meals.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('هنوز وعده‌ای ثبت نکرده‌ای.',
                  style: TextStyle(color: AppTheme.muted)),
            ),
          )
        else
          for (final meal in _meals)
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE5F4FF),
                  child: Icon(Icons.restaurant, color: AppTheme.blue),
                ),
                title: Text(meal['food'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                  '${meal['type']} · ${meal['portion_g'] ?? '—'} g'
                  '${meal['calories']?.isNotEmpty == true ? ' · ${meal['calories']} kcal' : ''}'
                  '${meal['notes']?.isNotEmpty == true ? '\n${meal['notes']}' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: meal['notes']?.isNotEmpty == true,
                trailing: IconButton(
                  tooltip: 'حذف وعده',
                  onPressed: () => _deleteMeal(meal),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppTheme.muted),
                ),
              ),
            ),
        const SizedBox(height: 12),
        const Text(
          'اعداد فقط از مقادیری جمع می‌شوند که خودت ثبت کرده‌ای. این نسخه هنوز پایگاه داده غذا و تحلیل عکس را به سرویس متصل نکرده است؛ برای جلوگیری از عددسازی، اطلاعات ناموجود خالی می‌مانند.',
          style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6),
        ),
      ],
    );
  }
}

class _MacroValue extends StatelessWidget {
  const _MacroValue({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(height: 5),
            Text(label,
                style:
                    const TextStyle(fontSize: 10, color: AppTheme.muted)),
            const SizedBox(height: 2),
            Text(
              value == null ? '—' : '${value!.toStringAsFixed(1)} g',
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      );
}
