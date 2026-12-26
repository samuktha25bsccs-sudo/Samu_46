import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../state/routine_provider.dart';
import '../widgets/autiroutine_logo.dart';
import '../widgets/brand_banner.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';

/// Calm pastel branded splash screen introducing Autiroutine on app launch.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _timer = Timer(const Duration(milliseconds: 1450), _openNext);
  }

  void _openNext() {
    if (!mounted) return;
    final provider = context.read<RoutineProvider>();
    if (!provider.onboardingComplete) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 360),
          pageBuilder: (_, __, ___) => const OnboardingScreen(),
          transitionsBuilder: (_, anim, __, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reducedMotion = context.select<RoutineProvider, bool>(
      (p) => p.settings.reducedMotion,
    );
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient(isDark: isDark),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedOpacity(
              opacity: reducedMotion ? 1.0 : (_visible ? 1.0 : 0.0),
              duration: Duration(milliseconds: reducedMotion ? 0 : 480),
              child: AnimatedScale(
                scale: reducedMotion ? 1.0 : (_visible ? 1.0 : 0.92),
                duration: Duration(milliseconds: reducedMotion ? 0 : 480),
                curve: Curves.easeOutCubic,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AutiroutineLogo(size: 132),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Auti',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'routine',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: scheme.tertiary,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'My Day, My Way',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const BrandPaletteDots(size: 11),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
