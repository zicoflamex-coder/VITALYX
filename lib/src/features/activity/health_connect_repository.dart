import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthSnapshot {
  const HealthSnapshot({
    required this.stepsAuthorized,
    required this.weightAuthorized,
    this.stepsToday,
    this.latestWeightKg,
    this.weightMeasuredAt,
    this.weightSource,
  });

  final bool stepsAuthorized;
  final bool weightAuthorized;
  final int? stepsToday;
  final double? latestWeightKg;
  final DateTime? weightMeasuredAt;
  final String? weightSource;
}

class HealthConnectRepository {
  HealthConnectRepository({Health? health}) : _health = health ?? Health();

  final Health _health;

  Future<HealthSnapshot> connectAndRead() async {
    await _health.configure();

    // Android requires Activity Recognition permission before step access.
    final activityPermission = await Permission.activityRecognition.request();
    final types = <HealthDataType>[
      HealthDataType.STEPS,
      HealthDataType.WEIGHT,
    ];

    // Request read-only access. VITALYX does not write fabricated samples.
    await _health.requestAuthorization(
      types,
      permissions: const [
        HealthDataAccess.READ,
        HealthDataAccess.READ,
      ],
    );

    final stepsAuthorized = activityPermission.isGranted &&
        (await _health.hasPermissions(
              [HealthDataType.STEPS],
              permissions: const [HealthDataAccess.READ],
            ) ??
            false);

    final weightAuthorized = await _health.hasPermissions(
          [HealthDataType.WEIGHT],
          permissions: const [HealthDataAccess.READ],
        ) ??
        false;

    final now = DateTime.now();
    int? steps;
    if (stepsAuthorized) {
      final value = await _health.getTotalStepsInInterval(
        DateTime(now.year, now.month, now.day),
        now,
      );
      steps = value ?? 0;
    }

    double? weight;
    DateTime? measuredAt;
    String? source;
    if (weightAuthorized) {
      final points = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.WEIGHT],
        startTime: now.subtract(const Duration(days: 365)),
        endTime: now,
      );
      if (points.isNotEmpty) {
        points.sort((a, b) => b.dateTo.compareTo(a.dateTo));
        final latest = points.first;
        final numeric = latest.value;
        if (numeric is NumericHealthValue) {
          weight = numeric.numericValue.toDouble();
          measuredAt = latest.dateTo;
          source = latest.sourceName;
        }
      }
    }

    return HealthSnapshot(
      stepsAuthorized: stepsAuthorized,
      weightAuthorized: weightAuthorized,
      stepsToday: steps,
      latestWeightKg: weight,
      weightMeasuredAt: measuredAt,
      weightSource: source,
    );
  }
}
