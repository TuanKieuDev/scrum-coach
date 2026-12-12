import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

enum NotificationPermissionStatus {
  granted,
  denied,
  unsupportedPlatform,
  error,
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int dailyReminderId = 1001;
  static const String _channelId = 'daily_study_reminder';
  static const String _channelName = 'Daily Study Reminder';
  static const String _channelDesc = 'Daily reminder to complete the Scrum Challenge and keep your streak';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  bool get isSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<bool> initialize() async {
    if (!isSupported) return false;
    if (_isInitialized) return true;

    try {
      _configureLocalTimezone();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(settings: settings);
      _isInitialized = true;
      debugPrint('[NotificationService] Initialized successfully.');
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Init failed: $e');
      return false;
    }
  }

  void _configureLocalTimezone() {
    tz.initializeTimeZones();
    final offset = DateTime.now().timeZoneOffset;

    if (offset.inHours == 7 &&
        offset.inMinutes == 7 * 60 &&
        tz.timeZoneDatabase.locations.containsKey('Asia/Ho_Chi_Minh')) {
      tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      return;
    }

    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == offset) {
        tz.setLocalLocation(location);
        return;
      }
    }
  }

  /// Xin quyền hiển thị thông báo trên Android 13+ và iOS
  Future<NotificationPermissionStatus> requestPermissionsWithStatus() async {
    if (!isSupported) return NotificationPermissionStatus.unsupportedPlatform;

    try {
      final ready = await initialize();
      if (!ready) return NotificationPermissionStatus.error;

      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidImpl == null) return NotificationPermissionStatus.error;

        final alreadyEnabled = await androidImpl.areNotificationsEnabled() ?? false;
        if (alreadyEnabled) return NotificationPermissionStatus.granted;

        final granted = await androidImpl.requestNotificationsPermission() ?? false;
        return granted
            ? NotificationPermissionStatus.granted
            : NotificationPermissionStatus.denied;
      }

      if (Platform.isIOS) {
        final iosImpl = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosImpl?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
        return granted
            ? NotificationPermissionStatus.granted
            : NotificationPermissionStatus.denied;
      }

      return NotificationPermissionStatus.unsupportedPlatform;
    } on MissingPluginException catch (e) {
      debugPrint('[NotificationService] MissingPluginException: $e');
      return NotificationPermissionStatus.error;
    } catch (e) {
      debugPrint('[NotificationService] Permission request error: $e');
      return NotificationPermissionStatus.error;
    }
  }

  Future<bool> requestPermissions() async {
    final status = await requestPermissionsWithStatus();
    return status == NotificationPermissionStatus.granted;
  }

  Future<void> openNotificationSettings() async {
    if (!isSupported) return;
    try {
      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.openAppNotificationSettings();
      }
    } catch (e) {
      debugPrint('[NotificationService] Failed to open notification settings: $e');
    }
  }

  NotificationDetails _buildNotificationDetails() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );
  }

  /// Đặt lịch nhắc học cố định mỗi ngày vào [hour]:[minute]
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    int currentStreak = 0,
    bool startFromTomorrow = false,
  }) async {
    if (!isSupported) return;

    try {
      final ready = await initialize();
      if (!ready) return;

      await _plugin.cancel(id: dailyReminderId);

      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (startFromTomorrow || scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final title = currentStreak > 0
          ? '🔥 Keep your $currentStreak-day Scrum streak alive!'
          : '⚡ Time for your PSM I Daily Challenge!';

      final body = currentStreak > 0
          ? 'Complete today\'s quick 5-question challenge so you don\'t lose your streak.'
          : 'Just 2 minutes a day with 5 quick questions to build confidence for 85%+.';

      await _plugin.zonedSchedule(
        id: dailyReminderId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: _buildNotificationDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      debugPrint(
        '[NotificationService] Scheduled daily reminder at ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} (next: $scheduledDate)',
      );
    } catch (e) {
      debugPrint('[NotificationService] Failed to schedule daily reminder: $e');
    }
  }

  Future<void> cancelDailyReminder() async {
    if (!isSupported) return;
    try {
      final ready = await initialize();
      if (!ready) return;
      await _plugin.cancel(id: dailyReminderId);
      debugPrint('[NotificationService] Daily reminder cancelled.');
    } catch (e) {
      debugPrint('[NotificationService] Failed to cancel daily reminder: $e');
    }
  }

  /// Gửi 1 thông báo thử ngay lập tức để kiểm tra
  Future<void> showTestNotification({int currentStreak = 0}) async {
    if (!isSupported) return;
    try {
      final ready = await initialize();
      if (!ready) return;

      await _plugin.show(
        id: 1002,
        title: '🔔 Daily Reminder is working!',
        body: currentStreak > 0
            ? 'Your current streak is 🔥 $currentStreak days. Keep up the great work!'
            : 'You will receive a daily reminder for your 5-question challenge at the scheduled time.',
        notificationDetails: _buildNotificationDetails(),
      );
    } catch (e) {
      debugPrint('[NotificationService] Failed to show test notification: $e');
    }
  }
}
