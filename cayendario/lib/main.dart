import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';

import 'app.dart';
import 'di/init.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'services/reminder_scheduler_impl.dart';

final getIt = GetIt.instance;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  configureDependencies();
  getIt.registerLazySingleton<ReminderScheduler>(() => AppReminderScheduler());
  await NotificationService.instance.init();
  runApp(const ProviderScope(child: CayendarioApp()));
}
