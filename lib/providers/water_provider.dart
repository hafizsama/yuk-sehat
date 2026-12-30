import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/water_log.dart';
import 'repository_providers.dart';

// =====================================================
// WATER LOGS PROVIDER
// =====================================================

final waterLogsProvider = AsyncNotifierProvider<WaterNotifier, List<WaterLog>>(
  WaterNotifier.new,
);

class WaterNotifier extends AsyncNotifier<List<WaterLog>> {
  bool _isMutating = false;

  @override
  Future<List<WaterLog>> build() async {
    return ref.watch(waterRepositoryProvider).getLogsByDate(DateTime.now());
  }

  // Menambahkan konsumsi air
  Future<void> addWater(int amount) async {
    if (amount <= 0) {
      throw ArgumentError('Jumlah air harus lebih dari 0 ml.');
    }

    await _mutate(() async {
      await ref.read(waterRepositoryProvider).addWater(amount);
    });
  }

  // Menghapus catatan konsumsi air
  Future<void> deleteWater(int id) async {
    await _mutate(() async {
      await ref.read(waterRepositoryProvider).delete(id);
    });
  }

  // Memperbarui data konsumsi air
  Future<void> refreshWater() async {
    await _mutate(() async {});
  }

  // Menangani perubahan data
  Future<void> _mutate(Future<void> Function() action) async {
    if (_isMutating) {
      throw StateError('Data sedang diproses. Silakan tunggu.');
    }

    _isMutating = true;
    state = const AsyncLoading();

    try {
      await action();

      final logs = await ref
          .read(waterRepositoryProvider)
          .getLogsByDate(DateTime.now());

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
// TODAY WATER TOTAL
// =====================================================

final todayWaterTotalProvider = Provider<int>((ref) {
  final logs = ref.watch(waterLogsProvider);

  return logs.asData?.value.fold<int>(0, (total, log) => total + log.amount) ??
      0;
});

// =====================================================
// WATER GOAL SETTINGS
// =====================================================

final waterGoalSettingsProvider = AsyncNotifierProvider<WaterGoalNotifier, int>(
  WaterGoalNotifier.new,
);

class WaterGoalNotifier extends AsyncNotifier<int> {
  static const String _storageKey = 'daily_water_goal';

  bool _isSaving = false;

  @override
  Future<int> build() async {
    final preferences = SharedPreferencesAsync();

    final savedGoal = await preferences.getInt(_storageKey);

    if (savedGoal == null || savedGoal <= 0) {
      return AppConstants.defaultWaterGoal;
    }

    return savedGoal;
  }

  // Mengubah target konsumsi air
  Future<void> setGoal(int goal) async {
    if (goal <= 0) {
      throw ArgumentError('Target konsumsi air harus lebih dari 0 ml.');
    }

    if (_isSaving) {
      throw StateError('Target sedang disimpan.');
    }

    final previousState = state;
    _isSaving = true;

    try {
      final preferences = SharedPreferencesAsync();

      await preferences.setInt(_storageKey, goal);

      state = AsyncData(goal);
    } catch (error) {
      state = previousState;
      rethrow;
    } finally {
      _isSaving = false;
    }
  }

  // Mengembalikan target ke pengaturan awal
  Future<void> resetGoal() async {
    await setGoal(AppConstants.defaultWaterGoal);
  }
}

// =====================================================
// WATER GOAL PROVIDER
// =====================================================

final waterGoalProvider = Provider<int>((ref) {
  final settings = ref.watch(waterGoalSettingsProvider);

  return settings.asData?.value ?? AppConstants.defaultWaterGoal;
});

// =====================================================
// WATER PROGRESS PROVIDER
// =====================================================

final waterProgressProvider = Provider<double>((ref) {
  final total = ref.watch(todayWaterTotalProvider);

  final goal = ref.watch(waterGoalProvider);

  if (goal <= 0) {
    return 0.0;
  }

  return (total / goal).clamp(0.0, 1.0).toDouble();
});

// =====================================================
// WATER REMAINING PROVIDER
// =====================================================

final waterRemainingProvider = Provider<int>((ref) {
  final total = ref.watch(todayWaterTotalProvider);

  final goal = ref.watch(waterGoalProvider);

  final remaining = goal - total;

  return remaining > 0 ? remaining : 0;
});

// =====================================================
// WATER PERCENTAGE PROVIDER
// =====================================================

final waterPercentageProvider = Provider<int>((ref) {
  final total = ref.watch(todayWaterTotalProvider);

  final goal = ref.watch(waterGoalProvider);

  if (goal <= 0) {
    return 0;
  }

  return ((total / goal) * 100).round();
});

// =====================================================
// WATER GOAL ACHIEVED PROVIDER
// =====================================================

final waterGoalAchievedProvider = Provider<bool>((ref) {
  final total = ref.watch(todayWaterTotalProvider);

  final goal = ref.watch(waterGoalProvider);

  return goal > 0 && total >= goal;
});

// =====================================================
// WEEKLY WATER PROVIDER
// =====================================================

final weeklyWaterProvider = FutureProvider<Map<DateTime, int>>((ref) async {
  await ref.watch(waterLogsProvider.future);

  return ref.watch(waterRepositoryProvider).getWeeklySummary();
});

// =====================================================
// WEEKLY WATER AVERAGE PROVIDER
// =====================================================

final weeklyWaterAverageProvider = Provider<double>((ref) {
  final weeklyData = ref.watch(weeklyWaterProvider);

  final data = weeklyData.asData?.value;

  if (data == null || data.isEmpty) {
    return 0.0;
  }

  final total = data.values.fold<int>(0, (sum, amount) => sum + amount);

  return total / data.length;
});
