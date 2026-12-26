import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../state/routine_provider.dart';

/// Sensory-friendly celebration dialog for completed cards, routines, and rewards.
Future<void> showCelebrationDialog(
  BuildContext context,
  CelebrationEvent event, {
  VoidCallback? onViewRewards,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final scheme = Theme.of(context).colorScheme;
  final badgeBg = isDark ? AppColors.honeyDarkSoft : AppColors.honeySoft;
  final badgeFg = isDark ? const Color(0xFFF2C873) : AppColors.honeyDark;

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.honey, width: 3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(event.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              event.title,
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              event.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: badgeFg, size: 22),
                  const SizedBox(width: 6),
                  Text(
                    event.starsEarned != null
                        ? '+${event.starsEarned} ${event.starsEarned == 1 ? 'Star' : 'Stars'} Added!'
                        : 'Enjoy your reward!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                if (!event.isReward && onViewRewards != null)
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onViewRewards();
                    },
                    icon: const Icon(Icons.star_rounded, size: 18),
                    label: const Text('Star Jar'),
                  ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(event.isReward ? 'Yay!' : 'Keep Going'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
