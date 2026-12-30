import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/symptom_log.dart';
import 'repository_providers.dart';

// =====================================================
// SEVERITY LABEL
// =====================================================

String symptomSeverityLabel(int severity) {
  switch (severity) {
    case 1:
      return 'Sangat ringan';
    case 2:
      return 'Ringan';
    case 3:
      return 'Sedang';
    case 4:
      return 'Berat';
    case 5:
      return 'Sangat berat';
    default:
      return 'Tidak diketahui';
  }
}

// =====================================================
// SYMPTOM LOGS PROVIDER
// =====================================================

final symptomLogsProvider =
    AsyncNotifierProvider<SymptomNotifier, List<SymptomLog>>(
      SymptomNotifier.new,
    );

class SymptomNotifier extends AsyncNotifier<List<SymptomLog>> {
  bool _isMutating = false;

  @override
  Future<List<SymptomLog>> build() async {
    return ref
        .watch(symptomRepositoryProvider)
        .getAll(orderBy: 'recorded_at DESC, id DESC');
  }

  // =====================================================
  // VALIDATE SYMPTOM
  // =====================================================

  void _validateSymptom(SymptomLog symptom) {
    if (symptom.symptom.trim().isEmpty) {
      throw ArgumentError('Nama gejala tidak boleh kosong.');
    }

    if (symptom.symptom.trim().length > 100) {
      throw ArgumentError('Nama gejala maksimal 100 karakter.');
    }

    if (symptom.severity < 1 || symptom.severity > 5) {
      throw ArgumentError('Tingkat keparahan harus antara 1 dan 5.');
    }

    if ((symptom.notes?.length ?? 0) > 500) {
      throw ArgumentError('Catatan maksimal 500 karakter.');
    }

    if (symptom.recordedAt.isAfter(DateTime.now())) {
      throw ArgumentError('Waktu pencatatan tidak boleh di masa depan.');
    }
  }

  // =====================================================
  // ADD SYMPTOM
  // =====================================================

  Future<void> addSymptom(SymptomLog symptom) async {
    _validateSymptom(symptom);

    await _mutate(() async {
      await ref.read(symptomRepositoryProvider).addSymptom(symptom);
    });
  }

  // =====================================================
  // UPDATE SYMPTOM
  // =====================================================

  Future<void> updateSymptom(int id, SymptomLog symptom) async {
    _validateSymptom(symptom);

    await _mutate(() async {
      await ref.read(symptomRepositoryProvider).update(id, symptom);
    });
  }

  // =====================================================
  // DELETE SYMPTOM
  // =====================================================

  Future<void> deleteSymptom(int id) async {
    await _mutate(() async {
      await ref.read(symptomRepositoryProvider).deleteSymptom(id);
    });
  }

  // =====================================================
  // REFRESH SYMPTOMS
  // =====================================================

  Future<void> refreshSymptoms() async {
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

    final repository = ref.read(symptomRepositoryProvider);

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
        final symptoms = await repository.getAll(
          orderBy: 'recorded_at DESC, id DESC',
        );

        state = AsyncData(symptoms);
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
// LATEST SYMPTOM
// =====================================================

final latestSymptomProvider = Provider<SymptomLog?>((ref) {
  final symptoms = ref.watch(symptomLogsProvider).asData?.value;

  if (symptoms == null || symptoms.isEmpty) {
    return null;
  }

  return symptoms.first;
});

// =====================================================
// TODAY SYMPTOMS
// =====================================================

final todaySymptomLogsProvider = Provider<List<SymptomLog>>((ref) {
  final symptoms =
      ref.watch(symptomLogsProvider).asData?.value ?? <SymptomLog>[];

  final now = DateTime.now();

  return symptoms.where((symptom) {
    final date = symptom.recordedAt.toLocal();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }).toList();
});

// =====================================================
// TODAY SYMPTOM COUNT
// =====================================================

final todaySymptomCountProvider = Provider<int>((ref) {
  return ref.watch(todaySymptomLogsProvider).length;
});

// =====================================================
// TOTAL SYMPTOM COUNT
// =====================================================

final totalSymptomLogsProvider = Provider<int>((ref) {
  final symptoms = ref.watch(symptomLogsProvider).asData?.value;

  return symptoms?.length ?? 0;
});

// =====================================================
// WEEKLY SYMPTOM SUMMARY
// =====================================================

final weeklySymptomsProvider = Provider<AsyncValue<Map<DateTime, int>>>((ref) {
  final symptomsAsync = ref.watch(symptomLogsProvider);

  return symptomsAsync.whenData((symptoms) {
    final now = DateTime.now();

    final summary = <DateTime, int>{};

    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);

      summary[date] = symptoms.where((symptom) {
        final recordedAt = symptom.recordedAt.toLocal();

        return recordedAt.year == date.year &&
            recordedAt.month == date.month &&
            recordedAt.day == date.day;
      }).length;
    }

    return summary;
  });
});

// =====================================================
// WEEKLY SYMPTOM TOTAL
// =====================================================

final weeklySymptomTotalProvider = Provider<int>((ref) {
  final weekly = ref.watch(weeklySymptomsProvider).asData?.value;

  if (weekly == null || weekly.isEmpty) {
    return 0;
  }

  return weekly.values.fold<int>(0, (sum, count) => sum + count);
});

// =====================================================
// WEEKLY RECORDED DAYS
// =====================================================

final weeklySymptomRecordedDaysProvider = Provider<int>((ref) {
  final weekly = ref.watch(weeklySymptomsProvider).asData?.value;

  if (weekly == null) {
    return 0;
  }

  return weekly.values.where((count) => count > 0).length;
});
