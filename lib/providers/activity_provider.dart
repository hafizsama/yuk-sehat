import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/activity_log.dart';
import 'repository_providers.dart';

// =====================================================
// ACTIVITY LOGS PROVIDER
// =====================================================

final activityLogsProvider =
    AsyncNotifierProvider<ActivityNotifier, List<ActivityLog>>(
      ActivityNotifier.new,
    );

class ActivityNotifier extends AsyncNotifier<List<ActivityLog>> {
  bool _isMutating = false;

  @override
  Future<List<ActivityLog>> build() async {
    return ref
        .watch(activityRepositoryProvider)
        .getAll(orderBy: 'recorded_at DESC, id DESC');
  }

  // =====================================================
  // VALIDATE ACTIVITY
  // =====================================================

  void _validateActivity(ActivityLog activity) {
    if (activity.activityType.trim().isEmpty) {
      throw ArgumentError('Jenis aktivitas tidak boleh kosong.');
    }

    if (activity.durationMinutes <= 0 || activity.durationMinutes > 1440) {
      throw ArgumentError('Durasi aktivitas harus antara 1 dan 1440 menit.');
    }

    final steps = activity.steps;

    if (steps != null && steps < 0) {
      throw ArgumentError('Jumlah langkah tidak boleh negatif.');
    }

    final calories = activity.calories;

    if (calories != null && (!calories.isFinite || calories < 0)) {
      throw ArgumentError('Jumlah kalori tidak valid.');
    }

    if (activity.recordedAt.isAfter(DateTime.now())) {
      throw ArgumentError('Waktu pencatatan tidak boleh di masa depan.');
    }
  }

  // =====================================================
  // ADD ACTIVITY
  // =====================================================

  Future<void> addActivity(ActivityLog activity) async {
    _validateActivity(activity);

    await _mutate(() async {
      await ref.read(activityRepositoryProvider).addActivity(activity);
    });
  }

  // =====================================================
  // UPDATE ACTIVITY
  // =====================================================

  Future<void> updateActivity(int id, ActivityLog activity) async {
    _validateActivity(activity);

    await _mutate(() async {
      await ref.read(activityRepositoryProvider).update(id, activity);
    });
  }

  // =====================================================
  // DELETE ACTIVITY
  // =====================================================

  Future<void> deleteActivity(int id) async {
    await _mutate(() async {
      await ref.read(activityRepositoryProvider).delete(id);
    });
  }

  // =====================================================
  // REFRESH ACTIVITY
  // =====================================================

  Future<void> refreshActivity() async {
    await _mutate();
  }

  // =====================================================
  // HANDLE DATA MUTATION
  // =====================================================

  Future<void> _mutate([Future<void> Function()? action]) async {
    if (_isMutating) {
      throw StateError('Data sedang diproses. Silakan tunggu.');
    }

    final previousState = state;

    final repository = ref.read(activityRepositoryProvider);

    _isMutating = true;

    state = const AsyncLoading();

    try {
      if (action != null) {
        try {
          await action();
        } catch (error, stackTrace) {
          state = previousState.asData != null
              ? previousState
              : AsyncError(error, stackTrace);

          rethrow;
        }
      }

      try {
        final logs = await repository.getAll(
          orderBy: 'recorded_at DESC, id DESC',
        );

        state = AsyncData(logs);
      } catch (error, stackTrace) {
        state = AsyncError(error, stackTrace);

        // Operasi penyimpanan mungkin sudah berhasil.
        // Jangan mengulangi penyimpanan hanya karena
        // pemuatan ulang data gagal.

        if (action == null) {
          rethrow;
        }
      }
    } finally {
      _isMutating = false;
    }
  }
}

// =====================================================
// LATEST ACTIVITY PROVIDER
// =====================================================

final latestActivityProvider = Provider<ActivityLog?>((ref) {
  final logs = ref.watch(activityLogsProvider).asData?.value;

  if (logs == null || logs.isEmpty) {
    return null;
  }

  return logs.first;
});

// =====================================================
// TOTAL ACTIVITIES PROVIDER
// =====================================================

final totalActivitiesProvider = FutureProvider<int>((ref) async {
  final logs = await ref.watch(activityLogsProvider.future);

  return logs.length;
});

// =====================================================
// TODAY ACTIVITIES PROVIDER
// =====================================================

final todayActivitiesProvider = Provider<List<ActivityLog>>((ref) {
  final logs = ref.watch(activityLogsProvider).asData?.value ?? <ActivityLog>[];

  final now = DateTime.now();

  return logs.where((activity) {
    final date = activity.recordedAt.toLocal();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }).toList();
});

// =====================================================
// TODAY STEPS PROVIDER
// =====================================================

final activityTodayStepsProvider = Provider<int>((ref) {
  final activities = ref.watch(todayActivitiesProvider);

  return activities.fold<int>(
    0,
    (total, activity) => total + (activity.steps ?? 0),
  );
});

// =====================================================
// TODAY ACTIVITY MINUTES PROVIDER
// =====================================================

final activityTodayMinutesProvider = Provider<int>((ref) {
  final activities = ref.watch(todayActivitiesProvider);

  return activities.fold<int>(
    0,
    (total, activity) => total + activity.durationMinutes,
  );
});

// =====================================================
// TODAY ACTIVITY COUNT PROVIDER
// =====================================================

final activityTodayCountProvider = Provider<int>((ref) {
  return ref.watch(todayActivitiesProvider).length;
});

// =====================================================
// ACTIVITY GOAL SETTINGS MODEL
// =====================================================

class ActivityGoalSettings {
  final int stepGoal;

  final int minutesGoal;

  const ActivityGoalSettings({
    required this.stepGoal,
    required this.minutesGoal,
  });

  static const ActivityGoalSettings defaults = ActivityGoalSettings(
    stepGoal: AppConstants.defaultStepGoal,
    minutesGoal: AppConstants.defaultActivityGoal,
  );

  Map<String, dynamic> toMap() {
    return {'step_goal': stepGoal, 'minutes_goal': minutesGoal};
  }

  factory ActivityGoalSettings.fromMap(Map<String, dynamic> map) {
    final steps = map['step_goal'];

    final minutes = map['minutes_goal'];

    return ActivityGoalSettings(
      stepGoal: steps is int && steps > 0
          ? steps
          : AppConstants.defaultStepGoal,

      minutesGoal: minutes is int && minutes > 0 && minutes <= 1440
          ? minutes
          : AppConstants.defaultActivityGoal,
    );
  }
}

// =====================================================
// ACTIVITY GOAL SETTINGS PROVIDER
// =====================================================

final activityGoalSettingsProvider =
    AsyncNotifierProvider<ActivityGoalNotifier, ActivityGoalSettings>(
      ActivityGoalNotifier.new,
    );

class ActivityGoalNotifier extends AsyncNotifier<ActivityGoalSettings> {
  static const String _storageKey = 'daily_activity_goals';

  bool _isSaving = false;

  @override
  Future<ActivityGoalSettings> build() async {
    final preferences = SharedPreferencesAsync();

    final savedData = await preferences.getString(_storageKey);

    if (savedData == null) {
      return ActivityGoalSettings.defaults;
    }

    try {
      final decoded = jsonDecode(savedData);

      if (decoded is Map<String, dynamic>) {
        return ActivityGoalSettings.fromMap(decoded);
      }
    } on FormatException {
      return ActivityGoalSettings.defaults;
    }

    return ActivityGoalSettings.defaults;
  }

  // =====================================================
  // SAVE ACTIVITY GOALS
  // =====================================================

  Future<void> setGoals({
    required int stepGoal,
    required int minutesGoal,
  }) async {
    if (stepGoal <= 0) {
      throw ArgumentError('Target langkah harus lebih dari 0.');
    }

    if (minutesGoal <= 0 || minutesGoal > 1440) {
      throw ArgumentError('Target durasi harus antara 1 dan 1440 menit.');
    }

    if (_isSaving) {
      throw StateError('Target sedang disimpan.');
    }

    final settings = ActivityGoalSettings(
      stepGoal: stepGoal,
      minutesGoal: minutesGoal,
    );

    _isSaving = true;

    try {
      final preferences = SharedPreferencesAsync();

      await preferences.setString(_storageKey, jsonEncode(settings.toMap()));

      state = AsyncData(settings);
    } finally {
      _isSaving = false;
    }
  }

  // =====================================================
  // RESET TO DEFAULT
  // =====================================================

  Future<void> resetGoals() async {
    await setGoals(
      stepGoal: AppConstants.defaultStepGoal,

      minutesGoal: AppConstants.defaultActivityGoal,
    );
  }
}

// =====================================================
// STEP GOAL PROVIDER
// =====================================================

final activityStepGoalProvider = Provider<int>((ref) {
  final settings = ref.watch(activityGoalSettingsProvider);

  return settings.asData?.value.stepGoal ?? AppConstants.defaultStepGoal;
});

// =====================================================
// ACTIVITY MINUTES GOAL PROVIDER
// =====================================================

final activityMinutesGoalProvider = Provider<int>((ref) {
  final settings = ref.watch(activityGoalSettingsProvider);

  return settings.asData?.value.minutesGoal ?? AppConstants.defaultActivityGoal;
});

// =====================================================
// STEP PROGRESS PROVIDER
// =====================================================

final activityStepProgressProvider = Provider<double>((ref) {
  final steps = ref.watch(activityTodayStepsProvider);

  final goal = ref.watch(activityStepGoalProvider);

  if (goal <= 0) {
    return 0.0;
  }

  return (steps / goal).clamp(0.0, 1.0).toDouble();
});

// =====================================================
// ACTIVITY MINUTES PROGRESS PROVIDER
// =====================================================

final activityMinutesProgressProvider = Provider<double>((ref) {
  final minutes = ref.watch(activityTodayMinutesProvider);

  final goal = ref.watch(activityMinutesGoalProvider);

  if (goal <= 0) {
    return 0.0;
  }

  return (minutes / goal).clamp(0.0, 1.0).toDouble();
});

// =====================================================
// WEEKLY ACTIVITY MINUTES PROVIDER
// =====================================================

final weeklyActivityMinutesProvider = FutureProvider<Map<DateTime, int>>((
  ref,
) async {
  final logs = await ref.watch(activityLogsProvider.future);

  final now = DateTime.now();

  final summary = <DateTime, int>{};

  for (int i = 6; i >= 0; i--) {
    final date = DateTime(now.year, now.month, now.day - i);

    summary[date] = 0;
  }

  for (final activity in logs) {
    final recordedAt = activity.recordedAt.toLocal();

    final date = DateTime(recordedAt.year, recordedAt.month, recordedAt.day);

    if (summary.containsKey(date)) {
      summary[date] = (summary[date] ?? 0) + activity.durationMinutes;
    }
  }

  return summary;
});

// =====================================================
// WEEKLY STEPS PROVIDER
// =====================================================

final weeklyActivityStepsProvider = FutureProvider<Map<DateTime, int>>((
  ref,
) async {
  final logs = await ref.watch(activityLogsProvider.future);

  final now = DateTime.now();

  final summary = <DateTime, int>{};

  for (int i = 6; i >= 0; i--) {
    final date = DateTime(now.year, now.month, now.day - i);

    summary[date] = 0;
  }

  for (final activity in logs) {
    final recordedAt = activity.recordedAt.toLocal();

    final date = DateTime(recordedAt.year, recordedAt.month, recordedAt.day);

    if (summary.containsKey(date)) {
      summary[date] = (summary[date] ?? 0) + (activity.steps ?? 0);
    }
  }

  return summary;
});
