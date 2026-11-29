import 'package:shared_preferences/shared_preferences.dart';

class VitalyxProfile {
  const VitalyxProfile({
    this.displayName = '',
    this.heightCm,
    this.weightKg,
    this.goalWeightKg,
  });

  final String displayName;
  final double? heightCm;
  final double? weightKg;
  final double? goalWeightKg;

  double get avatarHeightFactor {
    final value = heightCm ?? 170;
    return (value / 170).clamp(.88, 1.12).toDouble();
  }

  double get avatarWidthFactor {
    final height = heightCm ?? 170;
    final weight = weightKg ?? 65;
    // This is a visual personalization parameter, not a medical assessment.
    final relativeMass = weight / ((height / 100) * (height / 100));
    return (.88 + ((relativeMass - 22) * .012)).clamp(.82, 1.18).toDouble();
  }

  VitalyxProfile copyWith({
    String? displayName,
    double? heightCm,
    double? weightKg,
    double? goalWeightKg,
    bool clearHeight = false,
    bool clearWeight = false,
    bool clearGoalWeight = false,
  }) {
    return VitalyxProfile(
      displayName: displayName ?? this.displayName,
      heightCm: clearHeight ? null : (heightCm ?? this.heightCm),
      weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
      goalWeightKg: clearGoalWeight ? null : (goalWeightKg ?? this.goalWeightKg),
    );
  }
}

class ProfileRepository {
  static const _nameKey = 'profile.display_name';
  static const _heightKey = 'profile.height_cm';
  static const _weightKey = 'profile.weight_kg';
  static const _goalWeightKey = 'profile.goal_weight_kg';

  static Future<VitalyxProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    return VitalyxProfile(
      displayName: prefs.getString(_nameKey) ?? '',
      heightCm: prefs.getDouble(_heightKey),
      weightKg: prefs.getDouble(_weightKey),
      goalWeightKg: prefs.getDouble(_goalWeightKey),
    );
  }

  static Future<void> save(VitalyxProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, profile.displayName.trim());
    await _saveDouble(prefs, _heightKey, profile.heightCm);
    await _saveDouble(prefs, _weightKey, profile.weightKg);
    await _saveDouble(prefs, _goalWeightKey, profile.goalWeightKg);
  }

  static Future<void> _saveDouble(
    SharedPreferences prefs,
    String key,
    double? value,
  ) async {
    if (value == null) {
      await prefs.remove(key);
    } else {
      await prefs.setDouble(key, value);
    }
  }
}
