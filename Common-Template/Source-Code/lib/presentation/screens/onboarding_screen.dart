import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../state/routine_provider.dart';
import '../widgets/autiroutine_logo.dart';
import 'home_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardingPage(
      title: 'See what comes next',
      description:
          'Picture schedules turn the day into clear, friendly steps you can follow at your own pace.',
      icon: Icons.view_agenda_rounded,
      color: AppColors.pastelBlue,
      softColor: AppColors.pastelBlueSoft,
      label: 'Picture schedules',
    ),
    _OnboardingPage(
      title: 'Take your time',
      description:
          'A gentle visual countdown helps make activity changes easier to see and understand.',
      icon: Icons.hourglass_bottom_rounded,
      color: AppColors.lavender,
      softColor: AppColors.lavenderSoft,
      label: 'Countdown timers',
    ),
    _OnboardingPage(
      title: 'Celebrate every step',
      description:
          'Earn stars as you finish activities and work toward rewards chosen with your caregiver.',
      icon: Icons.emoji_events_rounded,
      color: AppColors.mint,
      softColor: AppColors.mintSoft,
      label: 'Rewards',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isFinishing = false;

  Future<void> _goToPage(int page) async {
    if (page < 0 || page >= _pages.length) return;
    setState(() => _currentPage = page);
    if (context.read<RoutineProvider>().settings.reducedMotion) {
      _pageController.jumpToPage(page);
      return;
    }
    await _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);
    try {
      try {
        await context.read<RoutineProvider>().setOnboardingComplete();
      } catch (error) {
        debugPrint('Failed to save onboarding completion: $error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Couldn't save your progress. Please try again."),
            ),
          );
        }
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration:
              context.read<RoutineProvider>().settings.reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 360),
          pageBuilder: (_, __, ___) => const HomeShell(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } finally {
      if (mounted) setState(() => _isFinishing = false);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reducedMotion = context.select<RoutineProvider, bool>(
      (provider) => provider.settings.reducedMotion,
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient(isDark: isDark),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 680;
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const AutiroutineLogo(size: 42),
                                const SizedBox(width: 10),
                                Text(
                                  'Autiroutine',
                                  style: TextStyle(
                                    color: scheme.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: _isFinishing ? null : _finish,
                                  child: const Text('Skip'),
                                ),
                              ],
                            ),
                            SizedBox(height: compact ? 12 : 28),
                            SizedBox(
                              height: compact ? 370 : 450,
                              child: PageView.builder(
                                controller: _pageController,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _pages.length,
                                itemBuilder: (context, index) {
                                  final page = _pages[index];
                                  return _OnboardingPageView(
                                    page: page,
                                    compact: compact,
                                  );
                                },
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_pages.length, (index) {
                                final selected = index == _currentPage;
                                return AnimatedContainer(
                                  duration: reducedMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 180),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: selected ? 24 : 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? scheme.primary
                                        : scheme.outlineVariant,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                );
                              }),
                            ),
                            SizedBox(height: compact ? 20 : 32),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _currentPage == 0 || _isFinishing
                                      ? null
                                      : () => _goToPage(_currentPage - 1),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                  label: const Text('Back'),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: _isFinishing
                                        ? null
                                        : _currentPage == _pages.length - 1
                                            ? _finish
                                            : () =>
                                                _goToPage(_currentPage + 1),
                                    icon: _isFinishing
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Icon(
                                            _currentPage == _pages.length - 1
                                                ? Icons.check_rounded
                                                : Icons.arrow_forward_rounded,
                                          ),
                                    label: Text(
                                      _currentPage == _pages.length - 1
                                          ? 'Get Started'
                                          : 'Next',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({
    required this.page,
    required this.compact,
  });

  final _OnboardingPage page;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final artSize = compact ? 154.0 : 192.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: artSize,
          height: artSize,
          decoration: BoxDecoration(
            color: page.softColor,
            borderRadius: BorderRadius.circular(48),
            boxShadow: [
              BoxShadow(
                color: page.color.withAlpha(55),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 20,
                right: 24,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.butterYellowDeep.withAlpha(190),
                  size: 25,
                ),
              ),
              Icon(page.icon, size: artSize * 0.53, color: page.color),
            ],
          ),
        ),
        SizedBox(height: compact ? 22 : 30),
        Text(
          page.label.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: scheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          page.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: compact ? 24 : 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          page.description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.label,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color softColor;
  final String label;
}
