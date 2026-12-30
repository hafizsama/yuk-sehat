import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mood_log.dart';
import 'repository_providers.dart';

// =====================================================
// MOOD LABELS
// =====================================================

String moodLabel(int level) {
  switch (level) {
    case 1:
      return 'Sangat buruk';
    case 2:
      return 'Buruk';
    case 3:
      return 'Biasa saja';
    case 4:
      return 'Baik';
    case 5:
      return 'Sangat baik';
    default:
      return 'Belum ada data';
  }
}

// =====================================================
// MOOD LOGS PROVIDER
// =====================================================

final moodLogsProvider = AsyncNotifierProvider<MoodNotifier, List<MoodLog>>(
  MoodNotifier.new,
);

class MoodNotifier extends AsyncNotifier<List<MoodLog>> {
  bool _isMutating = false;

  @override
  Future<List<MoodLog>> build() async {
    return ref
        .watch(moodRepositoryProvider)
        .getAll(orderBy: 'recorded_at DESC, id DESC');
  }

  // =====================================================
  // VALIDATE MOOD
  // =====================================================

  void _validateMood(MoodLog mood) {
    if (mood.moodLevel < 1 || mood.moodLevel > 5) {
      throw ArgumentError('Suasana hati harus memiliki nilai antara 1 dan 5.');
    }

    if ((mood.notes?.length ?? 0) > 500) {
      throw ArgumentError('Catatan maksimal 500 karakter.');
    }

    if (mood.recordedAt.isAfter(DateTime.now())) {
      throw ArgumentError('Waktu pencatatan tidak boleh di masa depan.');
    }
  }

  // =====================================================
  // ADD MOOD
  // =====================================================

  Future<void> addMood(MoodLog mood) async {
    _validateMood(mood);

    await _mutate(() async {
      await ref.read(moodRepositoryProvider).addMood(mood);
    });
  }

  // =====================================================
  // UPDATE MOOD
  // =====================================================

  Future<void> updateMood(int id, MoodLog mood) async {
    _validateMood(mood);

    await _mutate(() async {
      await ref.read(moodRepositoryProvider).update(id, mood);
    });
  }

  // =====================================================
  // DELETE MOOD
  // =====================================================

  Future<void> deleteMood(int id) async {
    await _mutate(() async {
      await ref.read(moodRepositoryProvider).deleteMood(id);
    });
  }

  // =====================================================
  // REFRESH MOODS
  // =====================================================

  Future<void> refreshMoods() async {
    await _mutate();
  }

  // =====================================================
  // HANDLE MUTATION
  // =====================================================

  Future<void> _mutate([Future<void> Function()? action]) async {
    if (_isMutating) {
      throw StateError('Data sedang diproses. Silakan tunggu.');
    }

    final previousState = state;

    final repository = ref.read(moodRepositoryProvider);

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
        final moods = await repository.getAll(
          orderBy: 'recorded_at DESC, id DESC',
        );

        state = AsyncData(moods);
      } catch (error, stackTrace) {
        state = AsyncError(error, stackTrace);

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
// LATEST MOOD PROVIDER
// =====================================================

final latestMoodProvider = Provider<MoodLog?>((ref) {
  final moods = ref.watch(moodLogsProvider).asData?.value;

  if (moods == null || moods.isEmpty) {
    return null;
  }

  return moods.first;
});

// =====================================================
// TODAY MOOD LOGS PROVIDER
// =====================================================

final todayMoodLogsProvider = Provider<List<MoodLog>>((ref) {
  final moods = ref.watch(moodLogsProvider).asData?.value ?? <MoodLog>[];

  final now = DateTime.now();

  return moods.where((mood) {
    final date = mood.recordedAt.toLocal();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }).toList();
});

// =====================================================
// TODAY LATEST MOOD
// =====================================================

final todayMoodProvider = Provider<MoodLog?>((ref) {
  final moods = ref.watch(todayMoodLogsProvider);

  return moods.isEmpty ? null : moods.first;
});

// =====================================================
// TODAY MOOD AVERAGE
// =====================================================

final todayMoodAverageProvider = Provider<double?>((ref) {
  final moods = ref.watch(todayMoodLogsProvider);

  if (moods.isEmpty) {
    return null;
  }

  final total = moods.fold<int>(0, (sum, mood) => sum + mood.moodLevel);

  return total / moods.length;
});

// =====================================================
// TOTAL MOOD LOGS
// =====================================================

final totalMoodLogsProvider = Provider<int>((ref) {
  final moods = ref.watch(moodLogsProvider).asData?.value;

  return moods?.length ?? 0;
});

// =====================================================
// WEEKLY MOOD SUMMARY
// =====================================================

final weeklyMoodProvider = Provider<AsyncValue<Map<DateTime, double?>>>((ref) {
  final moodsAsync = ref.watch(moodLogsProvider);

  return moodsAsync.whenData((moods) {
    final now = DateTime.now();

    final summary = <DateTime, double?>{};

    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);

      final dailyMoods = moods.where((mood) {
        final recordedAt = mood.recordedAt.toLocal();

        return recordedAt.year == date.year &&
            recordedAt.month == date.month &&
            recordedAt.day == date.day;
      }).toList();

      if (dailyMoods.isEmpty) {
        summary[date] = null;
      } else {
        final total = dailyMoods.fold<int>(
          0,
          (sum, mood) => sum + mood.moodLevel,
        );

        summary[date] = total / dailyMoods.length;
      }
    }

    return summary;
  });
});

// =====================================================
// WEEKLY MOOD AVERAGE
// =====================================================

final weeklyMoodAverageProvider = Provider<double?>((ref) {
  final weekly = ref.watch(weeklyMoodProvider).asData?.value;

  if (weekly == null || weekly.isEmpty) {
    return null;
  }

  final recordedDays = weekly.values.whereType<double>().toList();

  if (recordedDays.isEmpty) {
    return null;
  }

  final total = recordedDays.fold<double>(0, (sum, value) => sum + value);

  return total / recordedDays.length;
});

// =====================================================
// WEEKLY RECORDED DAYS
// =====================================================

final weeklyMoodRecordedDaysProvider = Provider<int>((ref) {
  final weekly = ref.watch(weeklyMoodProvider).asData?.value;

  return weekly?.values.whereType<double>().length ?? 0;
});
