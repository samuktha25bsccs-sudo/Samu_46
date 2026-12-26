import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../state/routine_provider.dart';
import '../../state/timer_provider.dart';
import 'caregiver_screen.dart';
import 'rewards_screen.dart';
import 'schedule_screen.dart';
import 'timer_screen.dart';

/// Root navigation shell with 4 predictable tabs: Schedule, Timer, Rewards, Caregiver.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goToTab(int tabIndex) {
    if (_index != tabIndex) {
      context.read<TimerProvider>().setFullscreen(false);
      setState(() => _index = tabIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final timer = context.watch<TimerProvider>();

    if (provider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = MediaQuery.sizeOf(context).width < 400;
    final starBg = isDark ? AppColors.honeyDarkSoft : AppColors.honeySoft;
    final starFg = isDark ? const Color(0xFFF2C873) : AppColors.honeyDark;

    final screens = [
      ScheduleScreen(
        onOpenTimerForCard: (card) {
          context.read<TimerProvider>().loadCard(
                cardId: card.id,
                durationMinutes: card.durationMinutes,
              );
          _goToTab(1);
        },
        onGoToRewards: () => _goToTab(2),
        onGoToCaregiver: () => _goToTab(3),
      ),
      TimerScreen(onGoToRewards: () => _goToTab(2)),
      const RewardsScreen(),
      const CaregiverScreen(),
    ];

    if (timer.isFullscreen && _index == 1) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: TimerScreen(onGoToRewards: () => _goToTab(2)),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.view_agenda_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Autiroutine',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Visual Daily Schedules',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (isCompact)
            IconButton(
              tooltip: '${provider.stars} stars',
              onPressed: () => _goToTab(2),
              icon: Icon(Icons.star_rounded, color: starFg),
            )
          else
            InkWell(
              onTap: () => _goToTab(2),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: starBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star_rounded, color: starFg, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.stars}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: starFg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (!isCompact) const SizedBox(width: 2),
          IconButton(
            tooltip: provider.settings.soundEnabled ? 'Mute chimes' : 'Enable chimes',
            onPressed: () {
              provider.updateSettings(
                provider.settings.copyWith(soundEnabled: !provider.settings.soundEnabled),
              );
            },
            icon: Icon(
              provider.settings.soundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
          ),
          IconButton(
            tooltip: provider.settings.isDarkMode ? 'Light mode' : 'Calm dark mode',
            onPressed: () {
              provider.updateSettings(
                provider.settings.copyWith(isDarkMode: !provider.settings.isDarkMode),
              );
            },
            icon: Icon(
              provider.settings.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: IndexedStack(
            index: _index,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer_rounded),
            label: 'Timer',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline_rounded),
            selectedIcon: Icon(Icons.star_rounded),
            label: 'Rewards',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Caregiver',
          ),
        ],
      ),
    );
  }
}
