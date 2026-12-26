import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/splash_screen.dart';
import 'state/routine_provider.dart';

class AutiroutineApp extends StatelessWidget {
  const AutiroutineApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<RoutineProvider, bool>(
      (p) => p.settings.isDarkMode,
    );
    final highContrast = context.select<RoutineProvider, bool>(
      (p) => p.settings.highContrast,
    );

    return MaterialApp(
      title: 'Autiroutine',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: highContrast),
      darkTheme: AppTheme.dark(highContrast: highContrast),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
