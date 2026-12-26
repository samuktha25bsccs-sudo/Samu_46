import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'autiroutine_logo.dart';

/// Soft pastel brand ribbon & footer badge to keep Autiroutine branding cohesive across screens.
class BrandPaletteDots extends StatelessWidget {
  const BrandPaletteDots({super.key, this.size = 9});

  final double size;

  @override
  Widget build(BuildContext context) {
    const colors = [
      AppColors.pastelBlue,
      AppColors.lavender,
      AppColors.mint,
      AppColors.butterYellow,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < colors.length; i++) ...[
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: colors[i],
              shape: BoxShape.circle,
            ),
          ),
          if (i < colors.length - 1) const SizedBox(width: 5),
        ],
      ],
    );
  }
}

/// Subtle branded card displayed in Caregiver Hub and About areas.
class BrandAboutCard extends StatelessWidget {
  const BrandAboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient(isDark: isDark),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outline, width: 1.5),
      ),
      child: Row(
        children: [
          const AutiroutineLogo(size: 58),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Autiroutine',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'Predictable routines, calm timers, and joyful rewards.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    BrandPaletteDots(size: 10),
                    SizedBox(width: 8),
                    Text(
                      'v1.0.0 • Offline-First',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
