import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/step_item.dart';

/// Accessible, large-touch-target micro-step tile inside a picture card.
class StepChecklistTile extends StatelessWidget {
  const StepChecklistTile({
    super.key,
    required this.index,
    required this.step,
    required this.onTap,
  });

  final int index;
  final StepItem step;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doneBg = isDark ? AppColors.sageDarkSoft : AppColors.sageSoft;
    final doneBorder = isDark ? const Color(0xFF6BB589) : AppColors.sage;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: step.isDone ? doneBg : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: step.isDone ? doneBorder : scheme.outline,
                width: 1.8,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: step.isDone ? doneBorder : scheme.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: step.isDone ? doneBorder : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: step.isDone
                      ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Text(
                  '${index + 1}.',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    step.text,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: step.isDone ? scheme.onSurfaceVariant : scheme.onSurface,
                      decoration: step.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
