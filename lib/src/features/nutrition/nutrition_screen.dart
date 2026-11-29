import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../core/theme/app_theme.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  static const _key = 'nutrition.meals.v1';
  final _food = TextEditingController();
  final _notes = TextEditingController();
  final List<Map<String, String>> _meals = [];
  String _type = 'صبحانه';
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _food.dispose(); _notes.dispose(); super.dispose(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final decoded = (jsonDecode(raw) as List).cast<Map>();
        _meals.addAll(decoded.map((e) => e.map((k, v) => MapEntry(k.toString(), v.toString()))));
      } catch (_) {}
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_meals));
  }

  Future<void> _addMeal() async {
    if (_food.text.trim().isEmpty) return;
    setState(() {
      _meals.insert(0, {
        'type': _type,
        'food': _food.text.trim(),
        'notes': _notes.text.trim(),
        'date': DateTime.now().toIso8601String(),
      });
      _food.clear(); _notes.clear();
    });
    await _save();
    if (mounted) Navigator.pop(context);
  }

  void _openAdd() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('ثبت وعده غذایی', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(value: _type, items: ['صبحانه','ناهار','شام','میان‌وعده'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => _type = v ?? 'صبحانه'), decoration: const InputDecoration(labelText: 'نوع وعده')),
          const SizedBox(height: 10),
          TextField(controller: _food, decoration: const InputDecoration(labelText: 'چه چیزی خوردی؟')),
          const SizedBox(height: 10),
          TextField(controller: _notes, decoration: const InputDecoration(labelText: 'مقدار یا توضیحات (اختیاری)')),
          const SizedBox(height: 16),
          FilledButton(onPressed: _addMeal, child: const Text('ذخیره وعده')),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayCount = _meals.where((m) => (m['date'] ?? '').startsWith(today)).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text('تغذیه من', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('وعده‌هایت را ثبت کن و الگوی غذایی‌ات را بشناس', style: TextStyle(color: AppTheme.muted)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(color: const Color(0xFFE9F6FF), borderRadius: BorderRadius.circular(24)),
          child: Row(children: [
            const Icon(Icons.restaurant_menu_rounded, color: AppTheme.blue, size: 38),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('امروز', style: TextStyle(color: AppTheme.muted)),
              Text('$todayCount وعده ثبت‌شده'.replaceAll('$', ''), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.ink)),
            ])),
            FilledButton(onPressed: _openAdd, child: const Text('ثبت غذا')),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('تاریخچه وعده‌ها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        if (_loading) const Center(child: CircularProgressIndicator())
        else if (_meals.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('هنوز وعده‌ای ثبت نکرده‌ای.', style: TextStyle(color: AppTheme.muted))))
        else for (final meal in _meals)
          Card(child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFE5F4FF), child: Icon(Icons.restaurant, color: AppTheme.blue)),
            title: Text(meal['food'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text((meal['type'] ?? '') + ' · ' + (meal['notes'] ?? '')),
            trailing: Text((meal['date'] ?? '').substring(11, 16)),
          )),
        const SizedBox(height: 12),
        const Text('در این نسخه، غذاها به‌صورت دستی ثبت می‌شوند. کالری و درشت‌مغذی‌ها تا زمانی که پایگاه داده معتبر و مقدار دقیق غذا مشخص نباشد، تخمین زده نمی‌شوند.', style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.6)),
      ],
    );
  }
}
