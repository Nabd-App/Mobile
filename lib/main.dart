import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/routes.dart';
import 'core/services/auth_service.dart';
import 'core/services/events_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/profile_store.dart';
import 'core/services/shake_service.dart';
import 'features/events/events_screen.dart';
import 'features/rafq/rafq_screen.dart';
import 'features/tools/exercises_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // الاتصال بمشروع Firebase تبع نبض
  await ProfileStore.instance.load(); // ملف الحمل المحفوظ على الجوال
  await AuthService.instance.load(); // الجلسة ومعلومات الحساب
  await EventsService.instance.load(); // الفعاليات اللي سجّلت فيها
  // الإشعارات الأسبوعية: بتنجدول على الجوال حسب أسبوع الحمل
  NotificationService.onTapScreen = (payload) => switch (payload) {
        'exercise' => const ExercisesScreen(),
        'checkin' => const RafqScreen(start: 'checkin'),
        'events' => const EventsScreen(),
        _ => const NotificationsScreen(),
      };
  await NotificationService.instance.init();
  // هز الجوال ← شاشة الطوارئ
  ShakeService.instance.start();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const NabdApp());
}

class NabdApp extends StatelessWidget {
  const NabdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نبض',
      navigatorKey: NotificationService.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // التطبيق عربي بالكامل ومن اليمين لليسار
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: Routes.splash,
      routes: Routes.table,
    );
  }
}
