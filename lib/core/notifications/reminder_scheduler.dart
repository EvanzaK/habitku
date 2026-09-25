import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Model informasi alarm yang sedang aktif terdaftar di sistem
class ScheduledAlarmItem {
  final int id;
  final String title;
  final String timeStr;
  final String description;
  final bool hasSound;
  final bool hasVibration;

  const ScheduledAlarmItem({
    required this.id,
    required this.title,
    required this.timeStr,
    required this.description,
    this.hasSound = true,
    this.hasVibration = true,
  });
}

/// Service penjadwalan notifikasi cerdas lokal dengan Ringtone & Getar (Android & Multiplatform)
class ReminderScheduler {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  // ID Khusus Notifikasi Sistem
  static const int morningBriefingNotificationId = 9001;
  static const int eveningReviewNotificationId = 9002;
  static const int instantTestNotificationId = 9999;

  // Konfigurasi Channel Notifikasi Android
  static const String channelId = 'habitku_alarms_channel_v1';
  static const String channelName = 'Pengingat & Alarm Kebiasaan HabitKu';
  static const String channelDesc =
      'Notifikasi alarm kebiasaan harian dengan nada dering dan getaran penuh';

  // Daftar pencatatan alarm aktif untuk inspeksi UI
  static final List<ScheduledAlarmItem> _activeAlarms = [];

  static List<ScheduledAlarmItem> get activeAlarms =>
      List.unmodifiable(_activeAlarms);

  /// Inisialisasi Plugin Notifikasi & Zona Waktu
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      WidgetsFlutterBinding.ensureInitialized();

      // 1. Inisialisasi Timezone Database
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        try {
          tz.setLocalLocation(tz.local);
        } catch (_) {}
      }

      if (!kIsWeb) {
        // 2. Pengaturan Inisialisasi Android & iOS
        const androidInit =
            AndroidInitializationSettings('@mipmap/ic_launcher');
        const darwinInit = DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

        const initSettings = InitializationSettings(
          android: androidInit,
          iOS: darwinInit,
        );

        await _notificationsPlugin.initialize(
          initSettings,
          onDidReceiveNotificationResponse: (NotificationResponse response) {
            debugPrint('Notification clicked: ${response.payload}');
          },
        );

        // 3. Daftarkan Android Notification Channel dengan Ringtone & Getaran Maksimal
        final androidPlugin = _notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              channelId,
              channelName,
              description: channelDesc,
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
              showBadge: true,
            ),
          );

          // Minta izin notifikasi di Android 13+
          await requestPermissions();
        }
      }

      _isInitialized = true;
      debugPrint('ReminderScheduler successfully initialized with Ringtone & Vibration enabled');

      // Daftarkan alarm default awal
      await scheduleMorningBriefing('07:00');
      await scheduleEveningReview('21:30');
    } catch (e) {
      debugPrint('ReminderScheduler initialize error: $e');
    }
  }

  /// Minta izin POST_NOTIFICATIONS & SCHEDULE_EXACT_ALARM (Android 13+)
  static Future<bool?> requestPermissions() async {
    if (kIsWeb) return true;
    try {
      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final granted = await androidPlugin.requestNotificationsPermission();
        try {
          await androidPlugin.requestExactAlarmsPermission();
        } catch (_) {}
        return granted;
      }

      final iosPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosPlugin != null) {
        return await iosPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (e) {
      debugPrint('Request permissions error: $e');
    }
    return false;
  }

  /// Membangun konfigurasi NotificationDetails dengan Ringtone & Getaran
  static NotificationDetails _buildNotificationDetails({
    bool sound = true,
    bool vibrate = true,
    String? subText,
  }) {
    // Pola getar: Diam 0ms, Getar 500ms, Jeda 200ms, Getar 500ms
    final vibrationPattern = vibrate
        ? Int64List.fromList([0, 500, 200, 500])
        : Int64List.fromList([0]);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: sound,
      enableVibration: vibrate,
      vibrationPattern: vibrationPattern,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      subText: subText,
      styleInformation: const DefaultStyleInformation(true, true),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  /// Parse string format jam "HH:mm" atau "H:m"
  static TimeOfDay parseTime(String timeStr) {
    try {
      final clean = timeStr.trim().split(' ')[0]; // hapus suffix jika ada
      final parts = clean.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 7, minute: 0);
    }
  }

  /// Hitung waktu kejadian berikutnya di Timezone lokal
  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  /// 1. Menjadwalkan Morning Briefing berulang harian dengan ringtone & getar
  static Future<void> scheduleMorningBriefing(
    String timeStr, {
    bool sound = true,
    bool vibrate = true,
  }) async {
    final tod = parseTime(timeStr);
    _registerAlarmItem(ScheduledAlarmItem(
      id: morningBriefingNotificationId,
      title: '☀️ Morning Briefing HabitKu',
      timeStr: timeStr,
      description: 'Daftar rencana kebiasaan sehat hari ini siap dimulai!',
      hasSound: sound,
      hasVibration: vibrate,
    ));

    if (kIsWeb) {
      debugPrint('[Web Guard] Morning Briefing scheduled for $timeStr (Sound: $sound, Vibrate: $vibrate)');
      return;
    }

    try {
      final scheduledTz = _nextInstanceOfTime(tod.hour, tod.minute);
      await _notificationsPlugin.zonedSchedule(
        morningBriefingNotificationId,
        '☀️ Waktunya Morning Briefing!',
        'Buka HabitKu untuk meninjau target kebiasaanmu hari ini. Awali dengan niat yang baik!',
        scheduledTz,
        _buildNotificationDetails(sound: sound, vibrate: vibrate),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('Scheduled native Morning Briefing at $timeStr');
    } catch (e) {
      debugPrint('Error scheduling Morning Briefing: $e');
    }
  }

  /// 2. Menjadwalkan Evening Review berulang harian dengan ringtone & getar
  static Future<void> scheduleEveningReview(
    String timeStr, {
    bool sound = true,
    bool vibrate = true,
  }) async {
    final tod = parseTime(timeStr);
    _registerAlarmItem(ScheduledAlarmItem(
      id: eveningReviewNotificationId,
      title: '🌙 Evening Review HabitKu',
      timeStr: timeStr,
      description: 'Waktunya evaluasi kebiasaan dan journaling malam hari',
      hasSound: sound,
      hasVibration: vibrate,
    ));

    if (kIsWeb) {
      debugPrint('[Web Guard] Evening Review scheduled for $timeStr (Sound: $sound, Vibrate: $vibrate)');
      return;
    }

    try {
      final scheduledTz = _nextInstanceOfTime(tod.hour, tod.minute);
      await _notificationsPlugin.zonedSchedule(
        eveningReviewNotificationId,
        '🌙 Evaluasi & Refleksi Malam',
        'Bagaimana harimu hari ini? Tandai kebiasaan yang tuntas dan istirahat dengan mindful.',
        scheduledTz,
        _buildNotificationDetails(sound: sound, vibrate: vibrate),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('Scheduled native Evening Review at $timeStr');
    } catch (e) {
      debugPrint('Error scheduling Evening Review: $e');
    }
  }

  /// 3. Menjadwalkan Alarm Kebiasaan Spesifik pada jam tertentu dengan ringtone & getar
  static Future<void> scheduleHabitAlarm({
    required int habitId,
    required String habitTitle,
    required String timeStr,
    bool sound = true,
    bool vibrate = true,
  }) async {
    final tod = parseTime(timeStr);
    final alarmId = (habitId % 100000) + 1000;

    _registerAlarmItem(ScheduledAlarmItem(
      id: alarmId,
      title: '🌿 Pengingat: $habitTitle',
      timeStr: timeStr,
      description: 'Alarm kebiasaan jam $timeStr dengan ringtone & getar',
      hasSound: sound,
      hasVibration: vibrate,
    ));

    if (kIsWeb) {
      debugPrint('[Web Guard] Habit alarm for "$habitTitle" scheduled at $timeStr (Sound: $sound, Vibrate: $vibrate)');
      return;
    }

    try {
      final scheduledTz = _nextInstanceOfTime(tod.hour, tod.minute);
      await _notificationsPlugin.zonedSchedule(
        alarmId,
        '⏰ Waktunya: $habitTitle',
        'Saatnya menjalankan "$habitTitle" sesuai jadwal jam $timeStr. Tetap konsisten!',
        scheduledTz,
        _buildNotificationDetails(sound: sound, vibrate: vibrate),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('Scheduled native Habit Alarm for "$habitTitle" at $timeStr (ID: $alarmId)');
    } catch (e) {
      debugPrint('Error scheduling Habit Alarm: $e');
    }
  }

  /// 4. Uji Coba Notifikasi Instan (Memunculkan Notifikasi dengan Ringtone & Getar Sekarang)
  static Future<void> showInstantNotification({
    int id = instantTestNotificationId,
    String title = '🔔 Uji Notifikasi HabitKu',
    String body = 'Suara ringtone & getar berhasil aktif pada jam ini!',
    bool sound = true,
    bool vibrate = true,
  }) async {
    debugPrint('Triggering Instant Notification: "$title" (Sound: $sound, Vibrate: $vibrate)');

    if (kIsWeb) {
      debugPrint('[Web Guard] Instant Notification displayed on Web');
      return;
    }

    try {
      await _notificationsPlugin.show(
        id,
        title,
        body,
        _buildNotificationDetails(sound: sound, vibrate: vibrate),
      );
    } catch (e) {
      debugPrint('Error showing instant notification: $e');
    }
  }

  /// Membatalkan Alarm Kebiasaan
  static Future<void> cancelHabitAlarm(int habitId) async {
    final alarmId = (habitId % 100000) + 1000;
    _activeAlarms.removeWhere((item) => item.id == alarmId);

    if (!kIsWeb) {
      try {
        await _notificationsPlugin.cancel(alarmId);
      } catch (e) {
        debugPrint('Error cancelling alarm: $e');
      }
    }
    debugPrint('Cancelled alarm ID: $alarmId');
  }

  /// Membatalkan Semua Alarm
  static Future<void> cancelAll() async {
    _activeAlarms.clear();
    if (!kIsWeb) {
      try {
        await _notificationsPlugin.cancelAll();
      } catch (e) {
        debugPrint('Error cancelling all alarms: $e');
      }
    }
    debugPrint('Cancelled all alarms');
  }

  static void _registerAlarmItem(ScheduledAlarmItem item) {
    _activeAlarms.removeWhere((a) => a.id == item.id);
    _activeAlarms.add(item);
  }
}
