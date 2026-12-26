import 'package:flutter/material.dart';
import '../../core/constants/picture_catalog.dart';
import '../../data/models/routine.dart';

/// Horizontal scrollable selector for switching between daily routines.
class RoutinePillBar extends StatelessWidget {
  const RoutinePillBar({
    super.key,
    required this.routines,
    required this.activeRoutineId,
    required this.onSelect,
    this.trailing,
  });

  final List<Routine> routines;
  final String activeRoutineId;
  final ValueChanged<String> onSelect;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final routine in routines) ...[
            Builder(
              builder: (_) {
                final selected = routine.id == activeRoutineId;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Material(
                    color: selected ? scheme.primary : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => onSelect(routine.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected ? scheme.primary : scheme.outline,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PictureCatalog.routineIcon(routine.iconKey),
                              size: 18,
                              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              routine.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: selected ? scheme.onPrimary : scheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: selected
                                    ? scheme.onPrimary.withAlpha(55)
                                    : scheme.surface,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${routine.completedCount}/${routine.totalCount}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
