import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/activity_card.dart';
import '../../data/models/routine.dart';
import '../../state/routine_provider.dart';
import '../widgets/celebration_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/picture_card_art.dart';
import '../widgets/routine_pill_bar.dart';
import '../widgets/step_checklist_tile.dart';

/// Main visual schedule view supporting Now & Next focus mode and Full Strip list.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    required this.onOpenTimerForCard,
    required this.onGoToRewards,
    required this.onGoToCaregiver,
  });

  final ValueChanged<ActivityCard> onOpenTimerForCard;
  final VoidCallback onGoToRewards;
  final VoidCallback onGoToCaregiver;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String? _expandedCardId;

  Future<void> _complete(RoutineProvider provider, Routine routine, ActivityCard card) async {
    final event = await provider.completeCard(routine.id, card.id);
    if (event != null && mounted) {
      await showCelebrationDialog(
        context,
        event,
        onViewRewards: widget.onGoToRewards,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final routine = provider.activeRoutine;
    final scheme = Theme.of(context).colorScheme;

    if (routine == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: EmptyStateCard(
          emoji: '🧩',
          title: 'No routines yet',
          subtitle: 'Open the Caregiver tab to create your first visual schedule.',
          action: FilledButton(
            onPressed: widget.onGoToCaregiver,
            child: const Text('Open Caregiver Hub'),
          ),
        ),
      );
    }

    final current = provider.currentCard;
    final next = provider.nextCard;
    final pct = (routine.progress * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // Hero card with greeting, routine picker, and progress bar
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: scheme.outline, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Formatters.greetingForHour(
                            DateTime.now().hour,
                            provider.settings.childName,
                          ),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          routine.isAllCompleted
                              ? 'All done with ${routine.name}! Celebrate your hard work!'
                              : routine.description.isNotEmpty
                                  ? routine.description
                                  : 'One calm picture card at a time.',
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              RoutinePillBar(
                routines: provider.routines,
                activeRoutineId: routine.id,
                onSelect: (id) {
                  setState(() => _expandedCardId = null);
                  provider.selectRoutine(id);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${routine.completedCount} of ${routine.totalCount} picture cards done',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: routine.progress,
                  minHeight: 12,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(scheme.secondary),
                ),
              ),
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.center_focus_strong_rounded, size: 18),
                    label: Text('Now & Next'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.view_list_rounded, size: 18),
                    label: Text('Full Strip'),
                  ),
                ],
                selected: {provider.settings.focusMode},
                onSelectionChanged: (selection) {
                  provider.updateSettings(
                    provider.settings.copyWith(focusMode: selection.first),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (routine.cards.isEmpty)
          EmptyStateCard(
            emoji: '🧩',
            title: 'No picture cards yet',
            subtitle: 'Ask a caregiver to add the first step to ${routine.name}.',
            action: FilledButton(
              onPressed: widget.onGoToCaregiver,
              child: const Text('Add Picture Card'),
            ),
          )
        else if (routine.isAllCompleted)
          _buildAllDoneBanner(provider, routine)
        else if (provider.settings.focusMode && current != null)
          _buildFocusMode(provider, routine, current, next)
        else
          ..._buildFullStrip(provider, routine, current),
      ],
    );
  }

  Widget _buildAllDoneBanner(RoutineProvider provider, Routine routine) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nextRoutine = provider.routines.where((r) => r.id != routine.id && !r.isAllCompleted).toList();

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: isDark ? AppColors.sageDarkSoft : AppColors.sageSoft,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDark ? const Color(0xFF6BB589) : AppColors.sage,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          const Text('🌟🎉', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 10),
          Text(
            'You finished ${routine.name}!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Wonderful job completing every picture card step by step.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: widget.onGoToRewards,
                icon: const Icon(Icons.star_rounded, size: 18),
                label: const Text('Visit Star Jar'),
              ),
              if (nextRoutine.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => provider.selectRoutine(nextRoutine.first.id),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text('Start ${nextRoutine.first.name}'),
                ),
              OutlinedButton.icon(
                onPressed: () => provider.resetRoutineProgress(routine.id),
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('Do Again'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFocusMode(
    RoutineProvider provider,
    Routine routine,
    ActivityCard current,
    ActivityCard? next,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final honeyBg = isDark ? AppColors.honeyDarkSoft : AppColors.honeySoft;
    final honeyFg = isDark ? const Color(0xFFF2C873) : AppColors.honeyDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // FIRST / NOW Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: scheme.primary, width: 2.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'FIRST / NOW',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  PictureCardArt(
                    iconId: current.iconId,
                    colorKey: current.colorKey,
                    size: 92,
                    borderRadius: 22,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.title,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        if (current.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            current.note,
                            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (provider.settings.showTimes && current.timeLabel.isNotEmpty)
                              _infoChip(scheme.surfaceContainerHighest, scheme.onSurfaceVariant,
                                  Icons.schedule_rounded, current.timeLabel),
                            _infoChip(scheme.surfaceContainerHighest, scheme.onSurfaceVariant,
                                Icons.timer_outlined, '${current.durationMinutes} min'),
                            _infoChip(honeyBg, honeyFg, Icons.star_rounded, '+${current.stars}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (current.steps.isNotEmpty) ...[
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Small Steps to Follow',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${current.completedStepsCount}/${current.steps.length} done',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: scheme.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < current.steps.length; i++)
                  StepChecklistTile(
                    index: i,
                    step: current.steps[i],
                    onTap: () => provider.toggleStep(
                      routine.id,
                      current.id,
                      current.steps[i].id,
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => widget.onOpenTimerForCard(current),
                    icon: const Icon(Icons.timer_rounded, size: 18),
                    label: Text('${current.durationMinutes}m Timer'),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: 'Read aloud',
                    onPressed: () {
                      final remaining = current.steps
                          .where((s) => !s.isDone)
                          .map((s) => s.text)
                          .join('. ');
                      provider.feedback.speak(
                        '${current.title}. ${current.note} $remaining',
                        enabled: true,
                      );
                    },
                    icon: const Icon(Icons.record_voice_over_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: scheme.secondary),
                  onPressed: () => _complete(provider, routine, current),
                  icon: const Icon(Icons.check_rounded, size: 22),
                  label: Text('I Did It! (+${current.stars} Stars)'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // THEN / NEXT preview card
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.skyDarkSoft : AppColors.skySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'THEN / NEXT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF74A9D8) : AppColors.sky,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (next != null)
                Row(
                  children: [
                    PictureCardArt(
                      iconId: next.iconId,
                      colorKey: next.colorKey,
                      size: 60,
                      borderRadius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            next.title,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${next.durationMinutes} min • ${next.steps.length} small steps',
                            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                const Text(
                  '🎉 Last card in this routine — bonus stars ahead!',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFullStrip(
    RoutineProvider provider,
    Routine routine,
    ActivityCard? current,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return routine.cards.map((card) {
      final isCurrent = current?.id == card.id;
      final isExpanded = _expandedCardId == card.id || (_expandedCardId == null && isCurrent);
      final doneBg = isDark ? AppColors.sageDarkSoft : AppColors.sageSoft;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          decoration: BoxDecoration(
            color: card.isCompleted ? doneBg : scheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCurrent
                  ? scheme.primary
                  : card.isCompleted
                      ? scheme.secondary.withAlpha(140)
                      : scheme.outline,
              width: isCurrent ? 2.2 : 1.5,
            ),
          ),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() {
                  _expandedCardId = isExpanded ? '' : card.id;
                }),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      PictureCardArt(
                        iconId: card.iconId,
                        colorKey: card.colorKey,
                        size: 64,
                        borderRadius: 16,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                decoration: card.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${provider.settings.showTimes && card.timeLabel.isNotEmpty ? '${card.timeLabel} • ' : ''}${card.durationMinutes} min • +${card.stars}⭐',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            if (card.steps.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  for (final step in card.steps)
                                    Container(
                                      width: 9,
                                      height: 9,
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: step.isDone ? scheme.secondary : scheme.outline,
                                      ),
                                    ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${card.completedStepsCount}/${card.steps.length} steps',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: card.isCompleted
                              ? scheme.secondary
                              : isCurrent
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          card.isCompleted ? 'Done' : isCurrent ? 'Now' : 'Next',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: card.isCompleted || isCurrent
                                ? Colors.white
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (card.note.isNotEmpty) ...[
                        Text(
                          card.note,
                          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                      ],
                      for (var i = 0; i < card.steps.length; i++)
                        StepChecklistTile(
                          index: i,
                          step: card.steps[i],
                          onTap: () => provider.toggleStep(
                            routine.id,
                            card.id,
                            card.steps[i].id,
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (!card.isCompleted) ...[
                            OutlinedButton.icon(
                              onPressed: () => widget.onOpenTimerForCard(card),
                              icon: const Icon(Icons.timer_rounded, size: 17),
                              label: Text('${card.durationMinutes}m Timer'),
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: scheme.secondary),
                              onPressed: () => _complete(provider, routine, card),
                              icon: const Icon(Icons.check_rounded, size: 17),
                              label: Text('Mark Done (+${card.stars}⭐)'),
                            ),
                          ] else
                            OutlinedButton.icon(
                              onPressed: () => provider.undoCardCompletion(routine.id, card.id),
                              icon: const Icon(Icons.undo_rounded, size: 17),
                              label: const Text('Undo Done'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _infoChip(Color bg, Color fg, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg),
          ),
        ],
      ),
    );
  }
}
