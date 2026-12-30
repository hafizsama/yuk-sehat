import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/medication.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance =
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  final SharedPreferencesAsync _preferences =
  SharedPreferencesAsync();

  static const String _enabledKey =
      'medication_reminders_enabled';

  static const String _payloadPrefix =
      'medication_reminder:';

  static const String _channelId =
      'medication_reminders';

  static const String _channelName =
      'Pengingat Jadwal';

  static const String _channelDescription =
      'Pengingat jadwal pribadi Yuk Sehat.';

  bool _initialized = false;

  bool get isSupported {
    return !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android;
  }

  // =====================================================
  // INITIALIZATION
  // =====================================================

  Future<void> initialize() async {
    if (!isSupported || _initialized) {
      return;
    }

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      'ic_notification',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    final result = await _plugin.initialize(
      settings: settings,
    );

    if (result != true) {
      throw StateError(
        'Sistem notifikasi gagal diinisialisasi.',
      );
    }

    _initialized = true;
  }

  // =====================================================
  // LOCAL TIMEZONE
  // =====================================================

  Future<void> _configureTimezone() async {
    final timezoneInfo =
    await FlutterTimezone.getLocalTimezone();

    final location = tz.getLocation(
      timezoneInfo.identifier,
    );

    tz.setLocalLocation(location);
  }

  // =====================================================
  // NOTIFICATION PERMISSION
  // =====================================================

  Future<bool> hasPermission() async {
    if (!isSupported) {
      return false;
    }

    await initialize();

    final android = _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >();

    return await android?.areNotificationsEnabled() ?? false;
  }

  Future<bool> requestPermission() async {
    if (!isSupported) {
      return false;
    }

    await initialize();

    if (await hasPermission()) {
      return true;
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >();

    await android?.requestNotificationsPermission();

    return hasPermission();
  }

  // =====================================================
  // REMINDER SETTINGS
  // =====================================================

  Future<bool> isEnabled() async {
    if (!isSupported) {
      return false;
    }

    final enabled =
        await _preferences.getBool(_enabledKey) ?? false;

    if (!enabled) {
      return false;
    }

    return hasPermission();
  }

  Future<bool> enableReminders(List<Medication> medications,) async {
    final granted = await requestPermission();

    if (!granted) {
      return false;
    }

    await _preferences.setBool(
      _enabledKey,
      true,
    );

    try {
      await syncMedicationReminders(medications);

      return true;
    } catch (_) {
      await _preferences.setBool(
        _enabledKey,
        false,
      );

      await _cancelMedicationReminders();

      rethrow;
    }
  }

  Future<void> disableReminders() async {
    await _preferences.setBool(
      _enabledKey,
      false,
    );

    if (isSupported) {
      await initialize();

      await _cancelMedicationReminders();
    }
  }

  // =====================================================
  // MEDICATION VALIDATION
  // =====================================================

  bool _isDailyMedication(Medication medication) {
    return medication.frequency
        .trim()
        .toLowerCase() ==
        'setiap hari';
  }

  // =====================================================
  // NEXT SCHEDULE
  // =====================================================

  tz.TZDateTime _nextSchedule(String scheduleTime) {
    final parts = scheduleTime.trim().split(':');

    if (parts.length != 2) {
      throw const FormatException(
        'Format waktu jadwal tidak valid.',
      );
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      throw const FormatException(
        'Waktu jadwal tidak valid.',
      );
    }

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }

    return scheduledDate;
  }

  // =====================================================
  // NOTIFICATION DETAILS
  // =====================================================

  NotificationDetails get _notificationDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: true,
        enableVibration: true,
        icon: 'ic_notification',
      ),
    );
  }

  // =====================================================
  // SCHEDULE MEDICATION
  // =====================================================

  Future<void> _scheduleMedication(Medication medication,) async {
    final id = medication.id;

    if (id == null) {
      return;
    }

    final scheduledDate = _nextSchedule(
      medication.scheduleTime,
    );

    await _plugin.zonedSchedule(
      id: id,

      title: 'Pengingat Yuk Sehat',

      body: 'Ada jadwal pribadi. Buka aplikasi '
          'untuk memeriksa catatan jadwalmu.',

      scheduledDate: scheduledDate,

      notificationDetails: _notificationDetails,

      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,

      matchDateTimeComponents:
      DateTimeComponents.time,

      payload: '$_payloadPrefix$id',
    );
  }

  // =====================================================
  // CANCEL MEDICATION REMINDERS
  // =====================================================

  Future<void> _cancelMedicationReminders() async {
    if (!isSupported) {
      return;
    }

    await initialize();

    final pendingNotifications =
    await _plugin.pendingNotificationRequests();

    for (final notification in pendingNotifications) {
      final payload = notification.payload ?? '';

      if (payload.startsWith(_payloadPrefix)) {
        await _plugin.cancel(
          id: notification.id,
        );
      }
    }
  }

  // =====================================================
  // SYNCHRONIZE MEDICATION REMINDERS
  // =====================================================

  Future<int> syncMedicationReminders(List<Medication> medications,) async {
    if (!isSupported) {
      return 0;
    }

    await initialize();

    final enabled = await isEnabled();

    await _cancelMedicationReminders();

    if (!enabled) {
      return 0;
    }

    await _configureTimezone();

    int scheduledCount = 0;

    for (final medication in medications) {
      if (!medication.isActive) {
        continue;
      }

      if (medication.id == null) {
        continue;
      }

      if (!_isDailyMedication(medication)) {
        continue;
      }

      await _scheduleMedication(medication);

      scheduledCount++;
    }

    return scheduledCount;
  }

  // =====================================================
  // PENDING REMINDER COUNT
  // =====================================================

  Future<int> getPendingReminderCount() async {
    if (!isSupported) {
      return 0;
    }

    await initialize();

    final notifications =
    await _plugin.pendingNotificationRequests();

    return notifications.where((notification) {
      final payload = notification.payload ?? '';

      return payload.startsWith(_payloadPrefix);
    }).length;
  }
}