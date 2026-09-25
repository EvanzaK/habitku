import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/core/notifications/reminder_scheduler.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';
import 'package:habitku/features/profile/presentation/controllers/profile_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock platform method channel untuk flutter_local_notifications saat unit test
  const MethodChannel channel = MethodChannel('dexterous.com/flutter/local_notifications');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    return true;
  });

  group('ReminderScheduler & Notification Scheduling Tests', () {
    setUp(() async {
      await ReminderScheduler.initialize();
    });

    test('parseTime mengurai format jam dengan tepat', () {
      final t1 = ReminderScheduler.parseTime('07:00');
      expect(t1.hour, 7);
      expect(t1.minute, 0);

      final t2 = ReminderScheduler.parseTime('21:45');
      expect(t2.hour, 21);
      expect(t2.minute, 45);

      final t3 = ReminderScheduler.parseTime('05:15 AM');
      expect(t3.hour, 5);
      expect(t3.minute, 15);

      // Fallback untuk input invalid
      final tInvalid = ReminderScheduler.parseTime('invalid');
      expect(tInvalid.hour, 7);
      expect(tInvalid.minute, 0);
    });

    test('Menjadwalkan Morning Briefing mendaftarkan alarm aktif dengan sound & vibrate', () async {
      await ReminderScheduler.scheduleMorningBriefing('06:30', sound: true, vibrate: true);

      final morningAlarms = ReminderScheduler.activeAlarms
          .where((a) => a.id == ReminderScheduler.morningBriefingNotificationId)
          .toList();

      expect(morningAlarms.isNotEmpty, isTrue);
      expect(morningAlarms.first.timeStr, '06:30');
      expect(morningAlarms.first.hasSound, isTrue);
      expect(morningAlarms.first.hasVibration, isTrue);
    });

    test('Menjadwalkan Evening Review mendaftarkan alarm aktif dengan sound & vibrate', () async {
      await ReminderScheduler.scheduleEveningReview('22:00', sound: true, vibrate: true);

      final eveningAlarms = ReminderScheduler.activeAlarms
          .where((a) => a.id == ReminderScheduler.eveningReviewNotificationId)
          .toList();

      expect(eveningAlarms.isNotEmpty, isTrue);
      expect(eveningAlarms.first.timeStr, '22:00');
      expect(eveningAlarms.first.hasSound, isTrue);
      expect(eveningAlarms.first.hasVibration, isTrue);
    });

    test('Menjadwalkan Habit Alarm mendaftarkan alarm spesifik kebiasaan', () async {
      const habitId = 12345;
      await ReminderScheduler.scheduleHabitAlarm(
        habitId: habitId,
        habitTitle: 'Salat Subuh',
        timeStr: '04:45',
        sound: true,
        vibrate: true,
      );

      final expectedAlarmId = (habitId % 100000) + 1000;
      final registered = ReminderScheduler.activeAlarms
          .where((a) => a.id == expectedAlarmId)
          .toList();

      expect(registered.isNotEmpty, isTrue);
      expect(registered.first.title.contains('Salat Subuh'), isTrue);
      expect(registered.first.timeStr, '04:45');
      expect(registered.first.hasSound, isTrue);
      expect(registered.first.hasVibration, isTrue);

      // Membatalkan alarm kebiasaan
      await ReminderScheduler.cancelHabitAlarm(habitId);
      final afterCancel = ReminderScheduler.activeAlarms
          .where((a) => a.id == expectedAlarmId)
          .toList();
      expect(afterCancel.isEmpty, isTrue);
    });

    test('Uji instan notifikasi berjalan tanpa melempar exception', () async {
      expect(
        () async => await ReminderScheduler.showInstantNotification(
          title: 'Test Notification',
          body: 'Sound and vibration active',
          sound: true,
          vibrate: true,
        ),
        returnsNormally,
      );
    });
  });

  group('HabitEntity & Profile Controller Notification State Tests', () {
    test('HabitEntity menyimpan daftar reminderAlarms dan serialisasi JSON', () {
      final habit = HabitEntity(
        id: 101,
        title: 'Makan Teratur',
        type: HabitType.numeric,
        category: HabitCategory.relaxation,
        reminderAlarms: const ['07:00', '12:30', '19:00'],
        createdAt: DateTime.now(),
      );

      expect(habit.reminderAlarms.length, 3);
      expect(habit.reminderAlarms, contains('12:30'));

      // JSON serialization
      final json = habit.toJson();
      expect(json['reminderAlarms'], isA<List>());
      expect(json['reminderAlarms'], contains('19:00'));

      final restored = HabitEntity.fromJson(json);
      expect(restored.reminderAlarms.length, 3);
      expect(restored.reminderAlarms[0], '07:00');
    });

    test('ProfileNotifier memperbarui jam briefing dan review secara dinamis', () {
      final notifier = ProfileNotifier();
      expect(notifier.state.morningBriefingTime, '07:00');
      expect(notifier.state.eveningReviewTime, '21:30');

      notifier.updateMorningBriefingTime('06:00');
      expect(notifier.state.morningBriefingTime, '06:00');

      notifier.updateEveningReviewTime('22:15');
      expect(notifier.state.eveningReviewTime, '22:15');
    });
  });
}
