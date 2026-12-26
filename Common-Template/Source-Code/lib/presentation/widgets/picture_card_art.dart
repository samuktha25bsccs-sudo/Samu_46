import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/picture_catalog.dart';

/// Reusable illustrated picture card artwork frame with calm color tinting.
class PictureCardArt extends StatelessWidget {
  const PictureCardArt({
    super.key,
    required this.iconId,
    required this.colorKey,
    this.size = 76,
    this.borderRadius = 18,
  });

  final String iconId;
  final String colorKey;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = AppColors.cardColorPair(colorKey, isDark: isDark);
    final option = PictureCatalog.byId(iconId);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: palette.foreground.withAlpha(45),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Icon(
          option.icon,
          size: size * 0.52,
          color: palette.foreground,
        ),
      ),
    );
  }
}
