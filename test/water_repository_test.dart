import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitalyx/src/features/water/water_repository.dart';

void main() {
  group('WaterRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('records intake and returns newest entries first', () async {
      final older = DateTime(2026, 1, 1, 8);
      final newer = DateTime(2026, 1, 1, 10);
      await WaterRepository.addEntry(200, at: older);
      await WaterRepository.addEntry(350, at: newer);

      final entries = await WaterRepository.loadEntries();
      expect(entries, hasLength(2));
      expect(entries.first.amountMl, 350);
      expect(entries.last.amountMl, 200);
    });

    test('rejects invalid intake amounts', () async {
      expect(() => WaterRepository.addEntry(0), throwsArgumentError);
      expect(() => WaterRepository.addEntry(6000), throwsArgumentError);
    });

    test('persists a user-defined daily goal', () async {
      await WaterRepository.saveDailyGoal(2300);
      expect(await WaterRepository.loadDailyGoal(), 2300);
    });

    test('rejects unsafe daily goal bounds', () async {
      expect(() => WaterRepository.saveDailyGoal(200), throwsArgumentError);
      expect(() => WaterRepository.saveDailyGoal(12000), throwsArgumentError);
    });
  });
}
