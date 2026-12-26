import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/routine_provider.dart';
import '../widgets/caregiver_lock_card.dart';
import '../widgets/picture_card_art.dart';
import '../widgets/routine_pill_bar.dart';
import 'card_editor_screen.dart';
import 'reward_editor_sheet.dart';
import 'routine_editor_sheet.dart';

/// Caregiver hub for managing routines, picture cards, micro-steps, rewards, and sensory settings.
class CaregiverScreen extends StatefulWidget {
  const CaregiverScreen({super.key});

  @override
  State<CaregiverScreen> createState() => _CaregiverScreenState();
}

class _CaregiverScreenState extends State<CaregiverScreen> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final scheme = Theme.of(context).colorScheme;

    if (provider.settings.caregiverLock && !_unlocked) {
      return CaregiverLockCard(onUnlocked: () => setState(() => _unlocked = true));
    }

    final routine = provider.activeRoutine;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // Routine selector & actions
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Caregiver Hub',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (provider.settings.caregiverLock)
                    TextButton.icon(
                      onPressed: () => setState(() => _unlocked = false),
                      icon: const Icon(Icons.lock_outline_rounded, size: 17),
                      label: const Text('Lock'),
                    ),
                ],
              ),
              Text(
                'Customize routines, picture cards, micro-steps, and rewards.',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              RoutinePillBar(
                routines: provider.routines,
                activeRoutineId: routine?.id ?? '',
                onSelect: provider.selectRoutine,
                trailing: ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Routine'),
                  onPressed: () => showRoutineEditorSheet(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Picture cards management
        if (routine != null)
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
                Text(
                  'Picture Cards: ${routine.name}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CardEditorScreen(routineId: routine.id),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Card'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => showRoutineEditorSheet(context, existing: routine),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Rename'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        provider.resetRoutineProgress(routine.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Reset checkmarks for "${routine.name}".')),
                        );
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: const Text('Reset Checks'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (routine.cards.isEmpty)
                  Text(
                    'No picture cards yet. Tap "Add Card" to create one.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  )
                else
                  for (var i = 0; i < routine.cards.length; i++) ...[
                    Builder(
                      builder: (_) {
                        final card = routine.cards[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: scheme.outline),
                          ),
                          child: Row(
                            children: [
                              PictureCardArt(
                                iconId: card.iconId,
                                colorKey: card.colorKey,
                                size: 46,
                                borderRadius: 12,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      card.title,
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      '${card.durationMinutes} min • ${card.steps.length} steps • +${card.stars}⭐',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Move up',
                                onPressed: i == 0
                                    ? null
                                    : () => provider.moveCard(routine.id, i, i - 1),
                                icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                              ),
                              IconButton(
                                tooltip: 'Move down',
                                onPressed: i == routine.cards.length - 1
                                    ? null
                                    : () => provider.moveCard(routine.id, i, i + 1),
                                icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (choice) {
                                  if (choice == 'edit') {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => CardEditorScreen(
                                          routineId: routine.id,
                                          existing: card,
                                        ),
                                      ),
                                    );
                                  } else if (choice == 'duplicate') {
                                    provider.duplicateCard(routine.id, card.id);
                                  } else if (choice == 'delete') {
                                    provider.deleteCard(routine.id, card.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Edit card')),
                                  PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                if (provider.routines.length > 1)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: scheme.error),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text('Delete "${routine.name}"?'),
                            content: const Text('All picture cards inside this routine will be removed.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: scheme.error),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await provider.deleteRoutine(routine.id);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Delete Routine'),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 16),

        // Rewards Editor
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Rewards Editor',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  FilledButton.icon(
                    onPressed: () => showRewardEditorSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final reward in provider.rewards)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(reward.emoji, style: const TextStyle(fontSize: 28)),
                  title: Text(reward.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${reward.cost} stars • ${reward.description}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 19),
                        onPressed: () => showRewardEditorSheet(context, existing: reward),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, size: 19, color: scheme.error),
                        onPressed: () => provider.deleteReward(reward.id),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Sensory & Accessibility Settings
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
              const Text(
                'Sensory & Accessibility',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: provider.settings.childName,
                decoration: const InputDecoration(
                  labelText: "Child's Name",
                  hintText: 'Used in the daily greeting',
                ),
                onChanged: (val) => provider.updateSettings(
                  provider.settings.copyWith(childName: val),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Gentle Sound Chimes'),
                subtitle: const Text('Soft feedback when completing steps'),
                value: provider.settings.soundEnabled,
                onChanged: (v) => provider.updateSettings(
                  provider.settings.copyWith(soundEnabled: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Voice Read-Aloud'),
                subtitle: const Text('Speaks steps, timer warnings, and praise'),
                value: provider.settings.voiceEnabled,
                onChanged: (v) => provider.updateSettings(
                  provider.settings.copyWith(voiceEnabled: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show Clock Times'),
                subtitle: const Text('Turn off if clock times feel stressful'),
                value: provider.settings.showTimes,
                onChanged: (v) => provider.updateSettings(
                  provider.settings.copyWith(showTimes: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Calm Dark Mode'),
                subtitle: const Text('Low-light slate theme for evenings'),
                value: provider.settings.isDarkMode,
                onChanged: (v) => provider.updateSettings(
                  provider.settings.copyWith(isDarkMode: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('High Contrast'),
                subtitle: const Text('Stronger text, borders, and controls'),
                value: provider.settings.highContrast,
                onChanged: (v) => provider.updateSettings(
                  provider.settings.copyWith(highContrast: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Caregiver Math Lock'),
                subtitle: const Text('Requires a quick check before editing'),
                value: provider.settings.caregiverLock,
                onChanged: (v) {
                  setState(() => _unlocked = true);
                  provider.updateSettings(
                    provider.settings.copyWith(caregiverLock: v),
                  );
                },
              ),
              const Divider(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Restore default sample data?'),
                        content: const Text('This resets all routines, cards, and rewards back to the defaults.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: scheme.error),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Restore'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await provider.resetAllToDefaults();
                    }
                  },
                  icon: const Icon(Icons.restore_rounded),
                  label: const Text('Restore Default Routines'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
