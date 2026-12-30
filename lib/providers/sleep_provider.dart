import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/sleep_log.dart';
import 'repository_providers.dart';

// =====================================================
// SLEEP LOGS PROVIDER
// =====================================================

final sleepLogsProvider = AsyncNotifierProvider<SleepNotifier, List<SleepLog>>(
  SleepNotifier.new,
);

class SleepNotifier extends AsyncNotifier<List<SleepLog>> {
  bool _isMutating = false;

  @override
  Future<List<SleepLog>> build() async {
    return ref
        .watch(sleepRepositoryProvider)
        .getAll(orderBy: 'wake_time DESC, id DESC');
  }

  void _validateSleep(SleepLog log) {
    if (log.durationMinutes <= 0) {
      throw ArgumentError('Waktu bangun harus setelah waktu tidur.');
    }

    if (log.wakeTime.isAfter(DateTime.now())) {
      throw ArgumentError('Waktu bangun tidak boleh melebihi waktu saat ini.');
    }

    if (log.quality < 1 || log.quality > 5) {
      throw ArgumentError('Kualitas tidur harus antara 1 dan 5.');
    }
  }

  // Menambahkan catatan tidur
  Future<void> addSleep(SleepLog log) async {
    _validateSleep(log);

    await _mutate(() async {
      await ref.read(sleepRepositoryProvider).addSleep(log);
    });
  }

  // Memperbarui catatan tidur
  Future<void> updateSleep(int id, SleepLog log) async {
    _validateSleep(log);

    await _mutate(() async {
      await ref.read(sleepRepositoryProvider).update(id, log);
    });
  }

  // Menghapus catatan tidur
  Future<void> deleteSleep(int id) async {
    await _mutate(() async {
      await ref.read(sleepRepositoryProvider).delete(id);
    });
  }

  // Memuat ulang data
  Future<void> refreshSleep() async {
    await _mutate(() async {});
  }

  // Menangani perubahan data
  Future<void> _mutate(Future<void> Function() action) async {
    if (_isMutating) {
      throw StateError('Data sedang diproses. Silakan tunggu.');
    }

    _isMutating = true;
    state = const AsyncLoading();

    final repository = ref.read(sleepRepositoryProvider);

    try {
      await action();

      final logs = await repository.getAll(orderBy: 'wake_time DESC, id DESC');

      state = AsyncData(logs);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    } finally {
      _isMutating = false;
    }
  }
}

// =====================================================
// LATEST SLEEP PROVIDER
// =====================================================

final latestSleepProvider = Provider<SleepLog?>((ref) {
  final logs = ref.watch(sleepLogsProvider).asData?.value;

  if (logs == null || logs.isEmpty) {
    return null;
  }

  return logs.first;
});

// =====================================================
// TODAY SLEEP HOURS PROVIDER
// =====================================================

final todaySleepHoursProvider = FutureProvider<double>((ref) async {
  final logs = await ref.watch(sleepLogsProvider.future);

  final now = DateTime.now();

  final todayLogs = logs.where((log) {
    final date = log.wakeTime.toLocal();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  });

  return todayLogs.fold<double>(0, (total, log) => total + log.durationHours);
});

// =====================================================
// SLEEP GOAL SETTINGS
// =====================================================

final sleepGoalSettingsProvider =
    AsyncNotifierProvider<SleepGoalNotifier, double>(SleepGoalNotifier.new);

class SleepGoalNotifier extends AsyncNotifier<double> {
  static const String _storageKey = 'daily_sleep_goal';

  bool _isSaving = false;

  @override
  Future<double> build() async {
    final preferences = SharedPreferencesAsync();

    final savedGoal = await preferences.getDouble(_storageKey);

    if (savedGoal == null ||
        !savedGoal.isFinite ||
        savedGoal <= 0 ||
        savedGoal > 24) {
      return AppConstants.defaultSleepGoal;
    }

    return savedGoal;
  }

  Future<void> setGoal(double goal) async {
    if (!goal.isFinite || goal <= 0 || goal > 24) {
      throw ArgumentError(
        'Target tidur harus lebih dari 0 dan maksimal 24 jam.',
      );
    }

    if (_isSaving) {
      throw StateError('Target sedang disimpan.');
    }

    _isSaving = true;

    try {
      final preferences = SharedPreferencesAsync();

      await preferences.setDouble(_storageKey, goal);

      state = AsyncData(goal);
    } finally {
      _isSaving = false;
    }
  }

  Future<void> resetGoal() async {
    await setGoal(AppConstants.defaultSleepGoal);
  }
}

// =====================================================
// SLEEP GOAL PROVIDER
// =====================================================

final sleepGoalProvider = Provider<double>((ref) {
  final settings = ref.watch(sleepGoalSettingsProvider);

  return settings.asData?.value ?? AppConstants.defaultSleepGoal;
});

// =====================================================
// SLEEP PROGRESS PROVIDER
// =====================================================

final sleepProgressProvider = Provider<double>((ref) {
  final sleepHours = ref.watch(todaySleepHoursProvider).asData?.value ?? 0.0;

  final goal = ref.watch(sleepGoalProvider);

  if (goal <= 0) {
    return 0.0;
  }

  return (sleepHours / goal).clamp(0.0, 1.0).toDouble();
});

// =====================================================
// SLEEP REMAINING PROVIDER
// =====================================================

final sleepRemainingProvider = Provider<double>((ref) {
  final sleepHours = ref.watch(todaySleepHoursProvider).asData?.value ?? 0.0;

  final goal = ref.watch(sleepGoalProvider);

  final remaining = goal - sleepHours;

  return remaining > 0 ? remaining : 0.0;
});

// =====================================================
// SLEEP GOAL ACHIEVED PROVIDER
// =====================================================

final sleepGoalAchievedProvider = Provider<bool>((ref) {
  final sleepHours = ref.watch(todaySleepHoursProvider).asData?.value ?? 0.0;

  final goal = ref.watch(sleepGoalProvider);

  return goal > 0 && sleepHours >= goal;
});

// =====================================================
// WEEKLY SLEEP PROVIDER
// =====================================================

final weeklySleepProvider = FutureProvider<Map<DateTime, double>>((ref) async {
  final logs = await ref.watch(sleepLogsProvider.future);

  final now = DateTime.now();

  final summary = <DateTime, double>{};

  for (int i = 6; i >= 0; i--) {
    final date = DateTime(now.year, now.month, now.day - i);

    summary[date] = 0.0;
  }

  for (final log in logs) {
    final wakeTime = log.wakeTime.toLocal();

    final date = DateTime(wakeTime.year, wakeTime.month, wakeTime.day);

    if (summary.containsKey(date)) {
      summary[date] = (summary[date] ?? 0.0) + log.durationHours;
    }
  }

  return summary;
});

// =====================================================
// WEEKLY SLEEP AVERAGE PROVIDER
// =====================================================

final weeklySleepAverageProvider = Provider<double>((ref) {
  final data = ref.watch(weeklySleepProvider).asData?.value;

  if (data == null || data.isEmpty) {
    return 0.0;
  }

  final recordedDays = data.values.where((hours) => hours > 0).toList();

  if (recordedDays.isEmpty) {
    return 0.0;
  }

  final total = recordedDays.fold<double>(0, (sum, hours) => sum + hours);

  return total / recordedDays.length;
});
