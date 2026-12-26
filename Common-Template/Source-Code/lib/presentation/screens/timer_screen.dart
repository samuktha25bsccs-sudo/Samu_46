import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../state/routine_provider.dart';
import '../../state/timer_provider.dart';
import '../widgets/celebration_dialog.dart';
import '../widgets/picture_card_art.dart';
import '../widgets/progress_ring.dart';

/// Visual countdown timer screen designed to ease transitions calmly.
class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key, required this.onGoToRewards});

  final VoidCallback onGoToRewards;

  static const List<int> _presets = [1, 2, 3, 5, 10, 15];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final timer = context.watch<TimerProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final routine = provider.activeRoutine;
    final linkedCard = provider.findCardById(timer.linkedCardId) ??
        provider.currentCard ??
        (routine != null && routine.cards.isNotEmpty ? routine.cards.first : null);

    final Color activeColor = timer.isFinished
        ? scheme.error
        : timer.isWarning
            ? provider.settings.highContrast
                ? (isDark
                    ? const Color(0xFFFFD166)
                    : const Color(0xFF704B00))
                : (isDark ? const Color(0xFFE8B04F) : AppColors.honey)
            : scheme.primary;

    final Color bannerBg = timer.isFinished
        ? (isDark ? AppColors.peachDarkSoft : AppColors.peachSoft)
        : timer.isWarning
            ? (isDark ? AppColors.honeyDarkSoft : AppColors.honeySoft)
            : scheme.primaryContainer;

    final String statusMessage = timer.isFinished
        ? 'Time is up! Great job transitioning!'
        : timer.isWarning
            ? 'Gentle heads-up — almost time to finish'
            : timer.isRunning
                ? 'Calm focus time — you are doing great'
                : 'Ready when you are';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: timer.isFinished ? bannerBg : scheme.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: timer.isFinished || timer.isWarning ? activeColor : scheme.outline,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transition Timer',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => timer.setFullscreen(!timer.isFullscreen),
                    icon: Icon(
                      timer.isFullscreen ? Icons.close_fullscreen_rounded : Icons.open_in_full_rounded,
                      size: 16,
                    ),
                    label: Text(timer.isFullscreen ? 'Exit Focus' : 'Big View'),
                  ),
                ],
              ),
              if (linkedCard != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    PictureCardArt(
                      iconId: linkedCard.iconId,
                      colorKey: linkedCard.colorKey,
                      size: 62,
                      borderRadius: 16,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            linkedCard.title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            linkedCard.note.isNotEmpty
                                ? linkedCard.note
                                : '${linkedCard.durationMinutes} min activity',
                            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: bannerBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: activeColor,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              ProgressRing(
                size: timer.isFullscreen ? 270 : 230,
                progress: timer.progressRatio,
                color: activeColor,
                backgroundColor: scheme.surfaceContainerHighest,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Formatters.formatSeconds(timer.remainingSeconds),
                      style: TextStyle(
                        fontSize: timer.isFullscreen ? 54 : 46,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      timer.isFinished
                          ? 'Ready for next card'
                          : timer.isRunning
                              ? 'Counting down calmly'
                              : 'Paused',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: timer.progressRatio,
                  minHeight: 14,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _presets.map((mins) {
                  final selected = (timer.totalSeconds / 60).round() == mins;
                  return ChoiceChip(
                    label: Text('${mins}m'),
                    selected: selected,
                    onSelected: (_) => timer.setPresetMinutes(mins),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: timer.isRunning ? timer.pause : timer.start,
                    icon: Icon(timer.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    label: Text(
                      timer.isRunning
                          ? 'Pause'
                          : timer.remainingSeconds < timer.totalSeconds && timer.remainingSeconds > 0
                              ? 'Resume'
                              : 'Start Timer',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: timer.addOneMinute,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('1 min'),
                  ),
                  OutlinedButton.icon(
                    onPressed: timer.reset,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              if (linkedCard != null && !linkedCard.isCompleted && routine != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: scheme.secondary),
                    onPressed: () async {
                      timer.pause();
                      final event = await provider.completeCard(linkedCard.routineId, linkedCard.id);
                      if (event != null && context.mounted) {
                        await showCelebrationDialog(
                          context,
                          event,
                          onViewRewards: onGoToRewards,
                        );
                      }
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: Text('Finish "${linkedCard.title}" (+${linkedCard.stars}⭐)'),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!timer.isFullscreen) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: scheme.outline, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Warning Chime Timing',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: provider.settings.warningSeconds,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Off')),
                    DropdownMenuItem(value: 30, child: Text('30 seconds left')),
                    DropdownMenuItem(value: 60, child: Text('1 minute left')),
                    DropdownMenuItem(value: 120, child: Text('2 minutes left')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      timer.setWarningThreshold(val);
                      provider.updateSettings(
                        provider.settings.copyWith(warningSeconds: val),
                      );
                    }
                  },
                ),
                if (routine != null && routine.cards.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Link Timer to Picture Card',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  for (final card in routine.cards)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: linkedCard?.id == card.id ? scheme.primary : scheme.outline,
                            width: linkedCard?.id == card.id ? 2 : 1,
                          ),
                        ),
                        tileColor: linkedCard?.id == card.id
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        leading: PictureCardArt(
                          iconId: card.iconId,
                          colorKey: card.colorKey,
                          size: 42,
                          borderRadius: 10,
                        ),
                        title: Text(card.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${card.durationMinutes} min${card.isCompleted ? ' • Done' : ''}'),
                        onTap: () => timer.loadCard(
                          cardId: card.id,
                          durationMinutes: card.durationMinutes,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
