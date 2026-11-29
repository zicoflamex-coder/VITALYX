import 'package:shared_preferences/shared_preferences.dart';

class VitalyxProfile {
  const VitalyxProfile({
    this.displayName = '',
    this.heightCm,
    this.weightKg,
    this.goalWeightKg,
    this.age,
    this.sex = '',
    this.primaryGoal = '',
    this.activityLevel = '',
    this.trainingPlace = '',
    this.trainingDays = 3,
    this.sessionMinutes = 30,
    this.experience = '',
    this.dietStyle = '',
    this.allergies = '',
    this.limitations = '',
  });

  final String displayName;
  final double? heightCm;
  final double? weightKg;
  final double? goalWeightKg;
  final int? age;
  final String sex;
  final String primaryGoal;
  final String activityLevel;
  final String trainingPlace;
  final int trainingDays;
  final int sessionMinutes;
  final String experience;
  final String dietStyle;
  final String allergies;
  final String limitations;

  double get avatarHeightFactor {
    final value = heightCm ?? 170;
    return (value / 170).clamp(.88, 1.12).toDouble();
  }

  double get avatarWidthFactor {
    final height = heightCm ?? 170;
    final weight = weightKg ?? 65;
    final relativeMass = weight / ((height / 100) * (height / 100));
    return (1 + ((relativeMass - 22) * .012)).clamp(.82, 1.18).toDouble();
  }

  bool get onboardingComplete =>
      displayName.trim().isNotEmpty &&
      age != null &&
      heightCm != null &&
      weightKg != null &&
      primaryGoal.isNotEmpty &&
      activityLevel.isNotEmpty;

  VitalyxProfile copyWith({
    String? displayName,
    double? heightCm,
    double? weightKg,
    double? goalWeightKg,
    int? age,
    String? sex,
    String? primaryGoal,
    String? activityLevel,
    String? trainingPlace,
    int? trainingDays,
    int? sessionMinutes,
    String? experience,
    String? dietStyle,
    String? allergies,
    String? limitations,
    bool clearHeight = false,
    bool clearWeight = false,
    bool clearGoalWeight = false,
  }) => VitalyxProfile(
    displayName: displayName ?? this.displayName,
    heightCm: clearHeight ? null : (heightCm ?? this.heightCm),
    weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
    goalWeightKg: clearGoalWeight ? null : (goalWeightKg ?? this.goalWeightKg),
    age: age ?? this.age,
    sex: sex ?? this.sex,
    primaryGoal: primaryGoal ?? this.primaryGoal,
    activityLevel: activityLevel ?? this.activityLevel,
    trainingPlace: trainingPlace ?? this.trainingPlace,
    trainingDays: trainingDays ?? this.trainingDays,
    sessionMinutes: sessionMinutes ?? this.sessionMinutes,
    experience: experience ?? this.experience,
    dietStyle: dietStyle ?? this.dietStyle,
    allergies: allergies ?? this.allergies,
    limitations: limitations ?? this.limitations,
  );
}

class ProfileRepository {
  static const _nameKey = 'profile.display_name';
  static const _heightKey = 'profile.height_cm';
  static const _weightKey = 'profile.weight_kg';
  static const _goalWeightKey = 'profile.goal_weight_kg';
  static const _ageKey = 'profile.age';
  static const _sexKey = 'profile.sex';
  static const _goalKey = 'profile.primary_goal';
  static const _activityKey = 'profile.activity_level';
  static const _placeKey = 'profile.training_place';
  static const _daysKey = 'profile.training_days';
  static const _minutesKey = 'profile.session_minutes';
  static const _experienceKey = 'profile.experience';
  static const _dietKey = 'profile.diet_style';
  static const _allergiesKey = 'profile.allergies';
  static const _limitationsKey = 'profile.limitations';

  static Future<VitalyxProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    return VitalyxProfile(
      displayName: prefs.getString(_nameKey) ?? '',
      heightCm: prefs.getDouble(_heightKey),
      weightKg: prefs.getDouble(_weightKey),
      goalWeightKg: prefs.getDouble(_goalWeightKey),
      age: prefs.getInt(_ageKey),
      sex: prefs.getString(_sexKey) ?? '',
      primaryGoal: prefs.getString(_goalKey) ?? '',
      activityLevel: prefs.getString(_activityKey) ?? '',
      trainingPlace: prefs.getString(_placeKey) ?? '',
      trainingDays: prefs.getInt(_daysKey) ?? 3,
      sessionMinutes: prefs.getInt(_minutesKey) ?? 30,
      experience: prefs.getString(_experienceKey) ?? '',
      dietStyle: prefs.getString(_dietKey) ?? '',
      allergies: prefs.getString(_allergiesKey) ?? '',
      limitations: prefs.getString(_limitationsKey) ?? '',
    );
  }

  static Future<void> save(VitalyxProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, profile.displayName.trim());
    await _saveDouble(prefs, _heightKey, profile.heightCm);
    await _saveDouble(prefs, _weightKey, profile.weightKg);
    await _saveDouble(prefs, _goalWeightKey, profile.goalWeightKg);
    await _saveInt(prefs, _ageKey, profile.age);
    await prefs.setString(_sexKey, profile.sex);
    await prefs.setString(_goalKey, profile.primaryGoal);
    await prefs.setString(_activityKey, profile.activityLevel);
    await prefs.setString(_placeKey, profile.trainingPlace);
    await prefs.setInt(_daysKey, profile.trainingDays);
    await prefs.setInt(_minutesKey, profile.sessionMinutes);
    await prefs.setString(_experienceKey, profile.experience);
    await prefs.setString(_dietKey, profile.dietStyle);
    await prefs.setString(_allergiesKey, profile.allergies);
    await prefs.setString(_limitationsKey, profile.limitations);
  }

  static Future<void> _saveDouble(SharedPreferences prefs, String key, double? value) async {
    if (value == null) {
      await prefs.remove(key);
    } else {
      await prefs.setDouble(key, value);
    }
  }

  static Future<void> _saveInt(SharedPreferences prefs, String key, int? value) async {
    if (value == null) {
      await prefs.remove(key);
    } else {
      await prefs.setInt(key, value);
    }
  }
}
