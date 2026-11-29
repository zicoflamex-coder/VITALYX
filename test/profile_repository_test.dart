import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vitalyx/src/features/profile/profile_repository.dart';

void main() {
  group('VITALYX profile', () {
    test('avatar proportions remain inside safe visual bounds', () {
      const compact = VitalyxProfile(heightCm: 150, weightKg: 45);
      const broad = VitalyxProfile(heightCm: 190, weightKg: 120);

      expect(compact.avatarHeightFactor, inInclusiveRange(.88, 1.12));
      expect(compact.avatarWidthFactor, inInclusiveRange(.82, 1.18));
      expect(broad.avatarHeightFactor, inInclusiveRange(.88, 1.12));
      expect(broad.avatarWidthFactor, inInclusiveRange(.82, 1.18));
      expect(broad.avatarWidthFactor, greaterThan(compact.avatarWidthFactor));
    });

    test('profile data persists locally and can be loaded', () async {
      SharedPreferences.setMockInitialValues({});
      const profile = VitalyxProfile(
        displayName: 'ZiCo',
        heightCm: 172,
        weightKg: 68.5,
        goalWeightKg: 70,
      );

      await ProfileRepository.save(profile);
      final loaded = await ProfileRepository.load();

      expect(loaded.displayName, 'ZiCo');
      expect(loaded.heightCm, 172);
      expect(loaded.weightKg, 68.5);
      expect(loaded.goalWeightKg, 70);
    });

    test('missing measurements use neutral avatar proportions', () {
      const profile = VitalyxProfile();
      expect(profile.avatarHeightFactor, 1);
      expect(profile.avatarWidthFactor, closeTo(1.006, .002));
    });
  });
}
