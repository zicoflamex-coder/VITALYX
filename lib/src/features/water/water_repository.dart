import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WaterEntry {
  const WaterEntry({required this.amountMl, required this.consumedAt});
  final int amountMl;
  final DateTime consumedAt;

  Map<String, Object> toJson() => {
    'amount_ml': amountMl,
    'consumed_at': consumedAt.toIso8601String(),
  };

  factory WaterEntry.fromJson(Map<String, dynamic> json) => WaterEntry(
    amountMl: (json['amount_ml'] as num).toInt(),
    consumedAt: DateTime.parse(json['consumed_at'] as String).toLocal(),
  );
}

class WaterRepository {
  static const _entriesKey = 'tracking.water.entries.v1';
  static const _goalKey = 'tracking.water.daily_goal_ml';

  static Future<List<WaterEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_entriesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => WaterEntry.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    } catch (_) {
      return const [];
    }
  }

  static Future<void> addEntry(int amountMl, {DateTime? at}) async {
    if (amountMl < 1 || amountMl > 5000) {
      throw ArgumentError.value(amountMl, 'amountMl', 'Must be between 1 and 5000 ml.');
    }
    final prefs = await SharedPreferences.getInstance();
    final entries = List<WaterEntry>.of(await loadEntries());
    entries.insert(0, WaterEntry(amountMl: amountMl, consumedAt: (at ?? DateTime.now()).toLocal()));
    await prefs.setString(_entriesKey, jsonEncode(entries.take(500).map((e) => e.toJson()).toList()));
  }

  static Future<int?> loadDailyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_goalKey);
  }

  static Future<void> saveDailyGoal(int amountMl) async {
    if (amountMl < 500 || amountMl > 10000) {
      throw ArgumentError.value(amountMl, 'amountMl', 'Goal must be between 500 and 10000 ml.');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, amountMl);
  }
}
