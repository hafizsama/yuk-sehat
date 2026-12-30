import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/medication.dart';
import '../services/notification_service.dart';
import 'repository_providers.dart';

// =====================================================
// MEDICATION REMINDER STATUS
// =====================================================

class MedicationReminderStatus {
  final bool supported;
  final bool enabled;
  final int pendingCount;

  const MedicationReminderStatus({
    required this.supported,
    required this.enabled,
    required this.pendingCount,
  });
}

// =====================================================
// MEDICATION REMINDER STATUS PROVIDER
// =====================================================

final medicationReminderStatusProvider =
    NotifierProvider<
      MedicationReminderStatusNotifier,
      AsyncValue<MedicationReminderStatus>
    >(MedicationReminderStatusNotifier.new);

class MedicationReminderStatusNotifier
    extends Notifier<AsyncValue<MedicationReminderStatus>> {
  @override
  AsyncValue<MedicationReminderStatus> build() {
    return const AsyncLoading();
  }

  void setLoading() {
    state = const AsyncLoading();
  }

  void setStatus(MedicationReminderStatus status) {
    state = AsyncData(status);
  }

  void setError(Object error, StackTrace stackTrace) {
    state = AsyncError(error, stackTrace);
  }
}

// =====================================================
// MEDICATIONS PROVIDER
// =====================================================

final medicationsProvider =
    AsyncNotifierProvider<MedicationNotifier, List<Medication>>(
      MedicationNotifier.new,
    );

class MedicationNotifier extends AsyncNotifier<List<Medication>> {
  bool _isMutating = false;

  final _notificationService = NotificationService.instance;

  @override
  Future<List<Medication>> build() async {
    final repository = ref.watch(medicationRepositoryProvider);

    _isMutating = true;

    try {
      final medications = await repository.getAll(
        orderBy: 'schedule_time ASC, id DESC',
      );

      await _syncReminders(medications);

      return medications;
    } catch (error, stackTrace) {
      ref
          .read(medicationReminderStatusProvider.notifier)
          .setError(error, stackTrace);

      rethrow;
    } finally {
      _isMutating = false;
    }
  }

  // =====================================================
  // VALIDATE MEDICATION
  // =====================================================

  void _validateMedication(Medication medication) {
    if (medication.name.trim().isEmpty) {
      throw ArgumentError('Nama obat tidak boleh kosong.');
    }

    if (medication.dosage.trim().isEmpty) {
      throw ArgumentError('Petunjuk dosis tidak boleh kosong.');
    }

    if (medication.frequency.trim().isEmpty) {
      throw ArgumentError('Frekuensi tidak boleh kosong.');
    }

    final timePattern = RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$');

    if (!timePattern.hasMatch(medication.scheduleTime)) {
      throw ArgumentError('Format waktu jadwal tidak valid.');
    }
  }

  // =====================================================
  // ADD MEDICATION
  // =====================================================

  Future<void> addMedication(Medication medication) async {
    _validateMedication(medication);

    await _mutate(() async {
      await ref.read(medicationRepositoryProvider).addMedication(medication);
    });
  }

  // =====================================================
  // UPDATE MEDICATION
  // =====================================================

  Future<void> updateMedication(int id, Medication medication) async {
    _validateMedication(medication);

    await _mutate(() async {
      await ref
          .read(medicationRepositoryProvider)
          .updateMedication(id, medication);
    });
  }

  // =====================================================
  // DELETE MEDICATION
  // =====================================================

  Future<void> deleteMedication(int id) async {
    await _mutate(() async {
      await ref.read(medicationRepositoryProvider).deleteMedication(id);
    });
  }

  // =====================================================
  // CHANGE SCHEDULE STATUS
  // =====================================================

  Future<void> setMedicationActive(Medication medication, bool isActive) async {
    final id = medication.id;

    if (id == null) {
      throw ArgumentError('ID jadwal tidak tersedia.');
    }

    final updatedMedication = Medication(
      id: id,
      name: medication.name,
      dosage: medication.dosage,
      scheduleTime: medication.scheduleTime,
      frequency: medication.frequency,
      instructions: medication.instructions,
      isActive: isActive,
      createdAt: medication.createdAt,
    );

    await updateMedication(id, updatedMedication);
  }

  // =====================================================
  // REFRESH MEDICATIONS
  // =====================================================

  Future<void> refreshMedications() async {
    await _mutate();
  }

  // =====================================================
  // READ REMINDER STATUS
  // =====================================================

  Future<MedicationReminderStatus> _readReminderStatus() async {
    if (!_notificationService.isSupported) {
      return const MedicationReminderStatus(
        supported: false,
        enabled: false,
        pendingCount: 0,
      );
    }

    final enabled = await _notificationService.isEnabled();

    final pendingCount = await _notificationService.getPendingReminderCount();

    return MedicationReminderStatus(
      supported: true,
      enabled: enabled,
      pendingCount: pendingCount,
    );
  }

  // =====================================================
  // SYNCHRONIZE REMINDERS
  // =====================================================

  Future<void> _syncReminders(List<Medication> medications) async {
    final statusNotifier = ref.read(medicationReminderStatusProvider.notifier);

    statusNotifier.setLoading();

    try {
      await _notificationService.syncMedicationReminders(medications);

      final status = await _readReminderStatus();

      statusNotifier.setStatus(status);
    } catch (error, stackTrace) {
      // Kegagalan notifikasi tidak membatalkan
      // data yang telah disimpan ke SQLite.

      statusNotifier.setError(error, stackTrace);
    }
  }

  // =====================================================
  // ENABLE OR DISABLE REMINDERS
  // =====================================================

  Future<bool> setRemindersEnabled(bool enabled) async {
    if (_isMutating) {
      throw StateError('Data sedang diproses. Silakan tunggu.');
    }

    final medications = state.asData?.value;

    if (enabled && medications == null) {
      throw StateError('Data jadwal belum tersedia.');
    }

    final statusNotifier = ref.read(medicationReminderStatusProvider.notifier);

    _isMutating = true;

    statusNotifier.setLoading();

    try {
      if (enabled) {
        final granted = await _notificationService.enableReminders(
          medications!,
        );

        final status = await _readReminderStatus();

        statusNotifier.setStatus(status);

        return granted;
      }

      await _notificationService.disableReminders();

      final status = await _readReminderStatus();

      statusNotifier.setStatus(status);

      return true;
    } catch (error, stackTrace) {
      statusNotifier.setError(error, stackTrace);

      rethrow;
    } finally {
      _isMutating = false;
    }
  }

  // =====================================================
  // HANDLE MUTATION
  // =====================================================

  Future<void> _mutate([Future<void> Function()? action]) async {
    if (_isMutating) {
      throw StateError('Data sedang diproses. Silakan tunggu.');
    }

    final previousState = state;

    final repository = ref.read(medicationRepositoryProvider);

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
        final medications = await repository.getAll(
          orderBy: 'schedule_time ASC, id DESC',
        );

        await _syncReminders(medications);

        state = AsyncData(medications);
      } catch (error, stackTrace) {
        state = AsyncError(error, stackTrace);

        ref
            .read(medicationReminderStatusProvider.notifier)
            .setError(error, stackTrace);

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
// ACTIVE MEDICATIONS PROVIDER
// =====================================================

final activeMedicationsProvider = Provider<List<Medication>>((ref) {
  final medications =
      ref.watch(medicationsProvider).asData?.value ?? <Medication>[];

  return medications.where((medication) => medication.isActive).toList();
});

// =====================================================
// INACTIVE MEDICATIONS PROVIDER
// =====================================================

final inactiveMedicationsProvider = Provider<List<Medication>>((ref) {
  final medications =
      ref.watch(medicationsProvider).asData?.value ?? <Medication>[];

  return medications.where((medication) => !medication.isActive).toList();
});

// =====================================================
// ACTIVE MEDICATION COUNT
// =====================================================

final activeMedicationCountProvider = Provider<int>((ref) {
  return ref.watch(activeMedicationsProvider).length;
});

// =====================================================
// INACTIVE MEDICATION COUNT
// =====================================================

final inactiveMedicationCountProvider = Provider<int>((ref) {
  return ref.watch(inactiveMedicationsProvider).length;
});

// =====================================================
// TOTAL MEDICATION COUNT
// =====================================================

final totalMedicationCountProvider = Provider<int>((ref) {
  final medications = ref.watch(medicationsProvider).asData?.value;

  return medications?.length ?? 0;
});
