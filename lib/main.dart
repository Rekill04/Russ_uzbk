import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/providers/app_providers.dart';
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  tz.initializeTimeZones();
  final location = tz.getLocation('Asia/Tashkent');
  tz.setLocalLocation(location);

  final prefs = await SharedPreferences.getInstance();
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Восстанавливаем уведомление на каждый старт, чтобы оно не терялось
  // после переустановки или очистки системой
  final notificationsEnabled = prefs.getBool('notifications') ?? true;
  if (notificationsEnabled) {
    final dailyGoal = prefs.getInt('dailyGoal') ?? 20;
    await notificationService.scheduleDailyReminder(dailyGoal);
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const RussUzbkApp(),
    ),
  );
}

class RussUzbkApp extends ConsumerWidget {
  const RussUzbkApp({super.key});

  Locale _localeFrom(String code) {
    switch (code) {
      case 'uz':
        return const Locale('uz');
      case 'en':
        return const Locale('en');
      default:
        return const Locale('ru');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      title: 'Русский-Узбек',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: _localeFrom(settings.language),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ru'), Locale('en'), Locale('uz')],
      home: const MainScreen(),
    );
  }
}
