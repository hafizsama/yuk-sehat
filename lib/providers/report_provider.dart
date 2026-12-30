import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/health_record.dart';

import 'health_provider.dart';
import 'mood_provider.dart';
import 'symptom_provider.dart';
import 'statistics_provider.dart';

class HealthReportData {
  final StatisticsData statistics;

  final List<HealthRecord> healthRecords;

  final int moodCount;
  final int symptomCount;

  final DateTime generatedAt;

  const HealthReportData({
    required this.statistics,
    required this.healthRecords,
    required this.moodCount,
    required this.symptomCount,
    required this.generatedAt,
  });
}

final healthReportProvider = FutureProvider.autoDispose<HealthReportData>((
  ref,
) async {
  final statisticsFuture = ref.watch(statisticsProvider.future);

  final healthFuture = ref.watch(healthRecordsProvider.future);

  final moodFuture = ref.watch(moodLogsProvider.future);

  final symptomFuture = ref.watch(symptomLogsProvider.future);

  final results = await (
    statisticsFuture,
    healthFuture,
    moodFuture,
    symptomFuture,
  ).wait;

  final statistics = results.$1;
  final healthRecords = results.$2;
  final moodLogs = results.$3;
  final symptomLogs = results.$4;

  final start = statistics.periodStart;

  final end = statistics.periodEnd;

  final endExclusive = DateTime(end.year, end.month, end.day + 1);

  bool isWithinPeriod(DateTime date) {
    final localDate = date.toLocal();

    return !localDate.isBefore(start) && localDate.isBefore(endExclusive);
  }

  final filteredHealth = healthRecords
      .where((record) => isWithinPeriod(record.recordedAt))
      .toList();

  filteredHealth.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  final moodCount = moodLogs
      .where((log) => isWithinPeriod(log.recordedAt))
      .length;

  final symptomCount = symptomLogs
      .where((log) => isWithinPeriod(log.recordedAt))
      .length;

  return HealthReportData(
    statistics: statistics,
    healthRecords: filteredHealth,
    moodCount: moodCount,
    symptomCount: symptomCount,
    generatedAt: DateTime.now(),
  );
});
