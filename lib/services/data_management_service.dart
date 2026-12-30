import '../core/database/database_helper.dart';

import 'notification_service.dart';

class DataManagementService {
  DataManagementService._();

  static Future<void> clearHealthData({
    required Future<void> Function() resetTargets,
  }) async {
    final notificationService = NotificationService.instance;

    // Nonaktifkan pengingat obat.
    await notificationService.disableReminders();

    // Pastikan pengingat terjadwal sudah dibatalkan.
    final pendingReminders = await notificationService
        .getPendingReminderCount();

    if (pendingReminders > 0) {
      throw StateError('Masih terdapat pengingat obat aktif.');
    }

    // Kembalikan target ke pengaturan awal.
    await resetTargets();

    // Hapus profil dan seluruh catatan SQLite.
    await DatabaseHelper.instance.clearAllData();
  }
}
