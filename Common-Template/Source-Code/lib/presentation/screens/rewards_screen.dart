import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../state/routine_provider.dart';
import '../widgets/celebration_dialog.dart';
import '../widgets/star_jar_widget.dart';

/// Rewards board showing the Star Jar, progress stats, redeemable rewards, and today's trophies.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final honeyBg = isDark ? AppColors.honeyDarkSoft : AppColors.honeySoft;
    final honeyFg = isDark ? const Color(0xFFF2C873) : AppColors.honeyDark;

    final todayLogs = provider.todayLogs;
    final sortedRewards = [...provider.rewards]..sort((a, b) => a.cost.compareTo(b.cost));
    final nextGoal = sortedRewards.where((r) => r.cost > provider.stars).isNotEmpty
        ? sortedRewards.firstWhere((r) => r.cost > provider.stars)
        : (sortedRewards.isNotEmpty ? sortedRewards.first : null);
    final targetStars = nextGoal?.cost ?? 10;
    final remaining = (targetStars - provider.stars).clamp(0, 999);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Stats row
        Row(
          children: [
            _statTile(scheme, '${provider.stars}', 'Stars', Icons.star_rounded, honeyFg),
            const SizedBox(width: 10),
            _statTile(scheme, '${todayLogs.length}', 'Done Today', Icons.check_circle_rounded, scheme.secondary),
            const SizedBox(width: 10),
            _statTile(scheme, '${provider.streakDays}d', 'Streak', Icons.local_fire_department_rounded, scheme.error),
          ],
        ),
        const SizedBox(height: 16),

        // Star Jar showcase
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: scheme.outline, width: 1.5),
          ),
          child: Column(
            children: [
              StarJarWidget(stars: provider.stars, target: targetStars),
              const SizedBox(height: 10),
              const Text(
                'Your Star Jar',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                nextGoal == null
                    ? 'Complete picture cards to fill your Star Jar!'
                    : remaining == 0
                        ? 'Yay! You can claim "${nextGoal.title}" ${nextGoal.emoji} right now!'
                        : '$remaining more ${remaining == 1 ? 'star' : 'stars'} to unlock "${nextGoal.title}" ${nextGoal.emoji}',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        const Text(
          'Rewards Board',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),

        for (final reward in sortedRewards) ...[
          Builder(
            builder: (_) {
              final unlocked = provider.stars >= reward.cost;
              final progress = (provider.stars / (reward.cost < 1 ? 1 : reward.cost)).clamp(0.0, 1.0);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: unlocked ? AppColors.honey : scheme.outline,
                    width: unlocked ? 2.2 : 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: honeyBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(reward.emoji, style: const TextStyle(fontSize: 26)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                reward.title,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                              if (reward.description.isNotEmpty)
                                Text(
                                  reward.description,
                                  style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${provider.stars} / ${reward.cost} stars',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (reward.redeemedCount > 0)
                          Text(
                            'Claimed ${reward.redeemedCount}x',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: scheme.secondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 9,
                        backgroundColor: scheme.surfaceContainerHighest,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.honey),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: unlocked
                          ? FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.honey,
                                foregroundColor: const Color(0xFF1F2D2C),
                              ),
                              onPressed: () async {
                                final event = await provider.redeemReward(reward.id);
                                if (event != null && context.mounted) {
                                  await showCelebrationDialog(context, event);
                                }
                              },
                              icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                              label: Text('Claim Reward! (${reward.cost} Stars)'),
                            )
                          : OutlinedButton(
                              onPressed: null,
                              child: Text('Need ${reward.cost - provider.stars} more stars'),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],

        const SizedBox(height: 12),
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
                'Completed Today',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (todayLogs.isEmpty)
                Text(
                  'Complete a picture card on your schedule to earn your first trophy today!',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: todayLogs.map((log) {
                    return Chip(
                      avatar: Icon(Icons.check_circle_rounded, size: 18, color: scheme.secondary),
                      label: Text(
                        '${log.cardTitle} (+${log.starsEarned}⭐)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statTile(
    ColorScheme scheme,
    String value,
    String label,
    IconData icon,
    Color accent,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outline, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: accent, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
