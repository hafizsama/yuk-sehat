import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'water_provider.dart';
import 'sleep_provider.dart';
import 'activity_provider.dart';

class HealthGoalsData {
  final int waterGoal;

  final double sleepGoal;

  final int stepGoal;

  final int activityGoal;

  const HealthGoalsData({
    required this.waterGoal,
    required this.sleepGoal,
    required this.stepGoal,
    required this.activityGoal,
  });
}

final healthGoalsProvider = FutureProvider<HealthGoalsData>((ref) async {
  final waterFuture = ref.watch(waterGoalSettingsProvider.future);

  final sleepFuture = ref.watch(sleepGoalSettingsProvider.future);

  final activityFuture = ref.watch(activityGoalSettingsProvider.future);

  final results = await (waterFuture, sleepFuture, activityFuture).wait;

  final waterGoal = results.$1;

  final sleepGoal = results.$2;

  final activityGoals = results.$3;

  return HealthGoalsData(
    waterGoal: waterGoal,

    sleepGoal: sleepGoal,

    stepGoal: activityGoals.stepGoal,

    activityGoal: activityGoals.minutesGoal,
  );
});
