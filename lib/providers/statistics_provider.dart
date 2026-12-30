import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'water_provider.dart';
import 'sleep_provider.dart';
import 'activity_provider.dart';

// =====================================================
// WEEKLY METRIC MODEL
// =====================================================

class WeeklyMetric {
  final double? average;

  final int recordedDays;

  const WeeklyMetric({required this.average, required this.recordedDays});

  factory WeeklyMetric.fromValues(Iterable<num> values) {
    final data = values.toList();

    if (data.isEmpty) {
      return const WeeklyMetric(average: null, recordedDays: 0);
    }

    final total = data.fold<double>(0, (sum, value) => sum + value.toDouble());

    return WeeklyMetric(
      average: total / data.length,

      recordedDays: data.length,
    );
  }
}

// =====================================================
// STATISTICS DATA MODEL
// =====================================================

class StatisticsData {
  final DateTime periodStart;
  final DateTime periodEnd;

  final WeeklyMetric water;
  final WeeklyMetric sleep;
  final WeeklyMetric steps;
  final WeeklyMetric activity;

  const StatisticsData({
    required this.periodStart,
    required this.periodEnd,
    required this.water,
    required this.sleep,
    required this.steps,
    required this.activity,
  });
}

// =====================================================
// STATISTICS PROVIDER
// =====================================================

final statisticsProvider = FutureProvider<StatisticsData>((ref) async {
  final waterFuture = ref.watch(weeklyWaterProvider.future);

  final sleepFuture = ref.watch(weeklySleepProvider.future);

  final activityFuture = ref.watch(activityLogsProvider.future);

  final results = await (waterFuture, sleepFuture, activityFuture).wait;

  final waterSummary = results.$1;

  final sleepSummary = results.$2;

  final activities = results.$3;

  final now = DateTime.now();

  final today = DateTime(now.year, now.month, now.day);

  final periodStart = DateTime(today.year, today.month, today.day - 6);

  final periodEndExclusive = DateTime(today.year, today.month, today.day + 1);

  // =====================================================
  // WATER STATISTICS
  // =====================================================

  final waterValues = waterSummary.values.where((amount) => amount > 0);

  final waterMetric = WeeklyMetric.fromValues(waterValues);

  // =====================================================
  // SLEEP STATISTICS
  // =====================================================

  final sleepValues = sleepSummary.values.where(
    (hours) => hours.isFinite && hours > 0,
  );

  final sleepMetric = WeeklyMetric.fromValues(sleepValues);

  // =====================================================
  // DAILY ACTIVITY SUMMARY
  // =====================================================

  final dailySteps = <DateTime, int>{};

  final dailyActivity = <DateTime, int>{};

  for (final activity in activities) {
    final recordedAt = activity.recordedAt.toLocal();

    if (recordedAt.isBefore(periodStart) ||
        !recordedAt.isBefore(periodEndExclusive)) {
      continue;
    }

    final date = DateTime(recordedAt.year, recordedAt.month, recordedAt.day);

    final steps = activity.steps;

    if (steps != null && steps >= 0) {
      dailySteps[date] = (dailySteps[date] ?? 0) + steps;
    }

    if (activity.durationMinutes > 0) {
      dailyActivity[date] =
          (dailyActivity[date] ?? 0) + activity.durationMinutes;
    }
  }

  final stepsMetric = WeeklyMetric.fromValues(dailySteps.values);

  final activityMetric = WeeklyMetric.fromValues(dailyActivity.values);

  return StatisticsData(
    periodStart: periodStart,

    periodEnd: today,

    water: waterMetric,

    sleep: sleepMetric,

    steps: stepsMetric,

    activity: activityMetric,
  );
});
