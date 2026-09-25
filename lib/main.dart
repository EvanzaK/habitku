import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/notifications/reminder_scheduler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi scheduler notifikasi cerdas (Ringtone & Getar)
  await ReminderScheduler.initialize();

  // Set system status bar style to match warm porcelain aesthetic
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    const ProviderScope(
      child: HabitKuApp(),
    ),
  );
}
