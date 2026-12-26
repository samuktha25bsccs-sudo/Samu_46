import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Signature Autiroutine logo featuring a friendly routine-themed illustration
/// in soft pastel blue, lavender, mint green, and light yellow.
///
/// Uses a crisp vector [CustomPainter] by default (works everywhere offline),
/// or can display the high-resolution brand illustration asset when [useImageAsset] is true.
class AutiroutineLogo extends StatelessWidget {
  const AutiroutineLogo({
    super.key,
    this.size = 44,
    this.useImageAsset = true,
  });

  final double size;
  final bool useImageAsset;

  static const String assetPath = 'assets/branding/autiroutine_logo.png';

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.lavender.withAlpha(75),
            blurRadius: size * 0.22,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: useImageAsset
            ? Image.asset(
                assetPath,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => CustomPaint(
                  size: Size(size, size),
                  painter: const _AutiroutineLogoPainter(),
                ),
              )
            : CustomPaint(
                size: Size(size, size),
                painter: const _AutiroutineLogoPainter(),
              ),
      ),
    );
  }
}

class _AutiroutineLogoPainter extends CustomPainter {
  const _AutiroutineLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120.0;
    canvas.save();
    canvas.scale(s, s);

    // Soft pastel gradient backdrop (Blue -> Lavender -> Mint)
    final bgRect = const Rect.fromLTWH(0, 0, 120, 120);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(30)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD9EEFC), // pastel blue
            Color(0xFFEBE4FA), // soft lavender
            Color(0xFFDDF5EA), // mint green
          ],
        ).createShader(bgRect),
    );

    const outlineColor = Color(0xFF4F6480);

    // Smiling light-yellow sun tucked behind top-left of schedule card
    final sunCenter = const Offset(36, 36);
    final rayPaint = Paint()
      ..color = const Color(0xFFF6D365)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = i * (math.pi / 4);
      canvas.drawLine(
        sunCenter + Offset(math.cos(angle) * 20, math.sin(angle) * 20),
        sunCenter + Offset(math.cos(angle) * 25, math.sin(angle) * 25),
        rayPaint,
      );
    }
    canvas.drawCircle(sunCenter, 16, Paint()..color = AppColors.butterYellow);
    canvas.drawCircle(
      sunCenter,
      16,
      Paint()
        ..color = const Color(0xFFD4AE46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // Friendly sun eyes & smile
    canvas.drawCircle(const Offset(31, 34), 2.0, Paint()..color = const Color(0xFF5E4A16));
    canvas.drawCircle(const Offset(41, 34), 2.0, Paint()..color = const Color(0xFF5E4A16));
    final smilePath = Path()
      ..moveTo(31.5, 39.5)
      ..quadraticBezierTo(36, 44, 40.5, 39.5);
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = const Color(0xFF5E4A16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // Crisp rounded visual schedule card
    final cardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 44, 72, 58),
      const Radius.circular(16),
    );
    canvas.drawRRect(cardRect, Paint()..color = const Color(0xFFFFFEFA));
    canvas.drawRRect(
      cardRect,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Row 1: Mint green checked tile + bar
    final checkBox1 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(34, 56, 17, 17),
      const Radius.circular(5.5),
    );
    canvas.drawRRect(checkBox1, Paint()..color = AppColors.mint);
    final tickPath = Path()
      ..moveTo(38, 64.5)
      ..lineTo(41.5, 68)
      ..lineTo(47.5, 61);
    canvas.drawPath(
      tickPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 60, 28, 8.5),
        const Radius.circular(4.25),
      ),
      Paint()..color = const Color(0xFFCAEADB),
    );

    // Row 2: Lavender tile + pastel blue bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 79, 17, 17),
        const Radius.circular(5.5),
      ),
      Paint()..color = AppColors.lavender,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 83, 22, 8.5),
        const Radius.circular(4.25),
      ),
      Paint()..color = const Color(0xFFCDE3F7),
    );

    // Floating Pastel Blue clock badge (top-right)
    final clockCenter = const Offset(90, 42);
    canvas.drawCircle(clockCenter, 15, Paint()..color = AppColors.pastelBlue);
    canvas.drawCircle(
      clockCenter,
      15,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    canvas.drawCircle(clockCenter, 10.5, Paint()..color = Colors.white);
    canvas.drawLine(
      clockCenter,
      clockCenter + const Offset(0, -6),
      Paint()
        ..color = AppColors.pastelBlueDeep
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      clockCenter,
      clockCenter + const Offset(5, 2),
      Paint()
        ..color = AppColors.pastelBlueDeep
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Soft Lavender sparkle star (top center)
    final star = _fourPointStar(const Offset(66, 25), 9.5, 3.6);
    canvas.drawPath(star, Paint()..color = AppColors.lavender);
    canvas.drawPath(
      star,
      Paint()
        ..color = AppColors.lavenderDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Tiny mint dot accent (bottom-right)
    canvas.drawCircle(const Offset(102, 88), 4.5, Paint()..color = AppColors.butterYellow);

    canvas.restore();
  }

  Path _fourPointStar(Offset c, double outer, double inner) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * (math.pi / 4);
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Horizontal brand lockup combining the Autiroutine logo with wordmark & tagline.
class AutiroutineWordmark extends StatelessWidget {
  const AutiroutineWordmark({
    super.key,
    this.logoSize = 38,
    this.showSubtitle = true,
  });

  final double logoSize;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AutiroutineLogo(size: logoSize),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Auti',
                  style: TextStyle(
                    fontSize: logoSize * 0.48,
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'routine',
                  style: TextStyle(
                    fontSize: logoSize * 0.48,
                    fontWeight: FontWeight.w800,
                    color: scheme.tertiary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            if (showSubtitle)
              Text(
                'Calm Visual Schedules',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
