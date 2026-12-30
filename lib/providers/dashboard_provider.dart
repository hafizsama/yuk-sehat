import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/health_record.dart';
import '../models/user_profile.dart';

import 'health_provider.dart';
import 'water_provider.dart';
import 'profile_provider.dart';
import 'activity_provider.dart';
import 'sleep_provider.dart';

class DashboardData {
  final UserProfile? profile;
  final HealthRecord? healthRecord;

  final int waterTotal;
  final int waterGoal;

  final double sleepHours;
  final double sleepGoal;

  final int steps;
  final int stepGoal;

  final int activityMinutes;
  final int activityGoal;

  const DashboardData({
    required this.profile,
    required this.healthRecord,
    required this.waterTotal,
    required this.waterGoal,
    required this.sleepHours,
    required this.sleepGoal,
    required this.steps,
    required this.stepGoal,
    required this.activityMinutes,
    required this.activityGoal,
  });

  String get userName {
    final name = profile?.name.trim();

    if (name == null || name.isEmpty) {
      return 'Sahabat Sehat';
    }

    return name;
  }

  double? get weight => healthRecord?.weight ?? profile?.weight;

  double? get height => healthRecord?.height ?? profile?.height;

  double? get bmi {
    final w = weight;
    final h = height;

    if (w == null || h == null || w <= 0 || h <= 0) {
      return null;
    }

    final heightInMeters = h / 100;

    return w / (heightInMeters * heightInMeters);
  }

  int? get heartRate => healthRecord?.heartRate;

  double? get temperature => healthRecord?.temperature;

  String get bloodPressure {
    final systolic = healthRecord?.systolic;
    final diastolic = healthRecord?.diastolic;

    if (systolic == null || diastolic == null) {
      return '--';
    }

    return '$systolic/$diastolic';
  }

  double calculateProgress(double current, double target) {
    if (target <= 0) {
      return 0;
    }

    return (current / target).clamp(0.0, 1.0).toDouble();
  }

  double get waterProgress =>
      calculateProgress(waterTotal.toDouble(), waterGoal.toDouble());

  double get sleepProgress => calculateProgress(sleepHours, sleepGoal);

  double get stepProgress =>
      calculateProgress(steps.toDouble(), stepGoal.toDouble());

  double get activityProgress =>
      calculateProgress(activityMinutes.toDouble(), activityGoal.toDouble());

  int get completedGoals {
    int total = 0;

    if (waterProgress >= 1) total++;
    if (sleepProgress >= 1) total++;
    if (stepProgress >= 1) total++;
    if (activityProgress >= 1) total++;

    return total;
  }

  double get dailyProgress {
    return (waterProgress + sleepProgress + stepProgress + activityProgress) /
        4;
  }
}

final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final profileFuture = ref.watch(profileProvider.future);

  final healthFuture = ref.watch(healthRecordsProvider.future);

  final waterFuture = ref.watch(waterLogsProvider.future);

  final activityFuture = ref.watch(activityLogsProvider.future);

  final waterGoal = ref.watch(waterGoalProvider);

  final stepGoal = ref.watch(activityStepGoalProvider);

  final activityGoal = ref.watch(activityMinutesGoalProvider);

  final sleepFuture = ref.watch(todaySleepHoursProvider.future);

  final sleepGoal = ref.watch(sleepGoalProvider);

  final now = DateTime.now();

  final profile = await profileFuture;
  final healthRecords = await healthFuture;
  final waterLogs = await waterFuture;
  final activities = await activityFuture;

  final sleepHours = await sleepFuture;

  final latestHealthRecord = healthRecords.isEmpty ? null : healthRecords.first;

  final waterTotal = waterLogs.fold<int>(0, (total, log) => total + log.amount);

  final todayActivities = activities.where((activity) {
    final date = activity.recordedAt.toLocal();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  });

  final steps = todayActivities.fold<int>(
    0,
    (total, activity) => total + (activity.steps ?? 0),
  );

  final activityMinutes = todayActivities.fold<int>(
    0,
    (total, activity) => total + activity.durationMinutes,
  );

  return DashboardData(
    profile: profile,
    healthRecord: latestHealthRecord,
    waterTotal: waterTotal,
    waterGoal: waterGoal,
    sleepHours: sleepHours,
    sleepGoal: sleepGoal,
    steps: steps,
    stepGoal: stepGoal,
    activityMinutes: activityMinutes,
    activityGoal: activityGoal,
  );
});
