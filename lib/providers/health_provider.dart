import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/health_record.dart';
import 'repository_providers.dart';

final healthRecordsProvider =
    AsyncNotifierProvider<HealthNotifier, List<HealthRecord>>(
      HealthNotifier.new,
    );

class HealthNotifier extends AsyncNotifier<List<HealthRecord>> {
  @override
  Future<List<HealthRecord>> build() async {
    return _fetchRecords();
  }

  Future<List<HealthRecord>> _fetchRecords() {
    return ref
        .read(healthRepositoryProvider)
        .getAll(orderBy: 'recorded_at DESC, id DESC');
  }

  Future<void> addRecord(HealthRecord record) async {
    await _mutate(() async {
      await ref.read(healthRepositoryProvider).insert(record);
    });
  }

  Future<void> updateRecord(int id, HealthRecord record) async {
    await _mutate(() async {
      await ref.read(healthRepositoryProvider).update(id, record);
    });
  }

  Future<void> deleteRecord(int id) async {
    await _mutate(() async {
      await ref.read(healthRepositoryProvider).delete(id);
    });
  }

  Future<void> refreshRecords() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(_fetchRecords);
  }

  Future<void> _mutate(Future<void> Function() action) async {
    final previousState = state;

    state = const AsyncLoading();

    try {
      await action();
    } catch (error) {
      state = previousState;
      rethrow;
    }

    state = await AsyncValue.guard(_fetchRecords);
  }
}

final latestHealthRecordProvider = Provider<HealthRecord?>((ref) {
  final records = ref.watch(healthRecordsProvider);

  final data = records.asData?.value;

  if (data == null || data.isEmpty) {
    return null;
  }

  return data.first;
});

final bmiProvider = Provider<double?>((ref) {
  final record = ref.watch(latestHealthRecordProvider);

  return record?.bmi;
});
