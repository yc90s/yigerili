import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'pages/calendar/calendar_page.dart';
import 'pages/event_form/event_form_page.dart';
import 'pages/categories/categories_page.dart';
import 'pages/birthdays/birthdays_page.dart';
import 'pages/birthday_form/birthday_form_page.dart';
import 'pages/settings/settings_page.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CalendarPage(),
    ),
    GoRoute(
      path: '/event/new',
      builder: (context, state) => EventFormPage(
        initialDate: state.extra as DateTime?,
      ),
    ),
    GoRoute(
      path: '/event/:id',
      builder: (context, state) {
        final eventId = int.parse(state.pathParameters['id']!);
        return EventFormPage(eventId: eventId);
      },
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoriesPage(),
    ),
    GoRoute(
      path: '/birthdays',
      builder: (context, state) => const BirthdaysPage(),
    ),
    GoRoute(
      path: '/birthday/new',
      builder: (context, state) => const BirthdayFormPage(),
    ),
    GoRoute(
      path: '/birthday/:id',
      builder: (context, state) {
        final birthdayId = int.parse(state.pathParameters['id']!);
        return BirthdayFormPage(birthdayId: birthdayId);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);

class CalendarApp extends ConsumerWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: '日历工具',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
    );
  }
}
