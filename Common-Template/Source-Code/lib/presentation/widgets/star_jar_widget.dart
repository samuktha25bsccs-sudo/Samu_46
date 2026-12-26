import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Custom-painted visual Star Jar that fills with golden stars toward the next reward.
class StarJarWidget extends StatelessWidget {
  const StarJarWidget({
    super.key,
    required this.stars,
    required this.target,
    this.width = 160,
    this.height = 185,
  });

  final int stars;
  final int target;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = target <= 0 ? 1.0 : (stars / target).clamp(0.0, 1.0);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _StarJarPainter(
          fillRatio: ratio,
          jarBg: scheme.surfaceContainerHighest,
          jarBorder: scheme.outline,
        ),
      ),
    );
  }
}

class _StarJarPainter extends CustomPainter {
  _StarJarPainter({
    required this.fillRatio,
    required this.jarBg,
    required this.jarBorder,
  });

  final double fillRatio;
  final Color jarBg;
  final Color jarBorder;

  static const List<Offset> _starPoints = [
    Offset(0.32, 0.84),
    Offset(0.52, 0.80),
    Offset(0.70, 0.85),
    Offset(0.40, 0.72),
    Offset(0.62, 0.69),
    Offset(0.30, 0.60),
    Offset(0.50, 0.57),
    Offset(0.70, 0.60),
    Offset(0.40, 0.47),
    Offset(0.60, 0.46),
    Offset(0.33, 0.36),
    Offset(0.52, 0.35),
    Offset(0.68, 0.37),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Lid
    final lidRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.28, size.height * 0.06, size.width * 0.44, size.height * 0.11),
      const Radius.circular(8),
    );
    canvas.drawRRect(lidRect, Paint()..color = const Color(0xFF52ABA7));
    canvas.drawRRect(
      lidRect,
      Paint()
        ..color = AppColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final rimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.24, size.height * 0.16, size.width * 0.52, size.height * 0.07),
      const Radius.circular(6),
    );
    canvas.drawRRect(rimRect, Paint()..color = AppColors.teal);

    // Body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.15, size.height * 0.24, size.width * 0.70, size.height * 0.69),
      const Radius.circular(26),
    );
    canvas.drawRRect(bodyRect, Paint()..color = jarBg);

    canvas.save();
    canvas.clipRRect(bodyRect);

    // Soft golden glow fill
    final fillHeight = size.height * 0.69 * fillRatio;
    final fillTop = size.height * 0.93 - fillHeight;
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.12, fillTop, size.width * 0.76, fillHeight + 12),
      Paint()..color = AppColors.honey.withAlpha(65),
    );

    // Individual star tokens
    final count = (fillRatio * _starPoints.length).ceil().clamp(0, _starPoints.length);
    for (var i = 0; i < count; i++) {
      final p = _starPoints[i];
      _drawStar(
        canvas,
        Offset(p.dx * size.width, p.dy * size.height),
        i.isEven ? 11.5 : 9.5,
      );
    }

    canvas.restore();

    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = jarBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Subtle glass highlight
    canvas.drawLine(
      Offset(size.width * 0.24, size.height * 0.34),
      Offset(size.width * 0.24, size.height * 0.78),
      Paint()
        ..color = Colors.white.withAlpha(110)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawStar(Canvas canvas, Offset center, double outerRadius) {
    final path = Path();
    const spikes = 5;
    final innerRadius = outerRadius * 0.45;
    var rot = -math.pi / 2;
    final step = math.pi / spikes;

    path.moveTo(
      center.dx + math.cos(rot) * outerRadius,
      center.dy + math.sin(rot) * outerRadius,
    );
    for (var i = 0; i < spikes; i++) {
      path.lineTo(
        center.dx + math.cos(rot + step) * innerRadius,
        center.dy + math.sin(rot + step) * innerRadius,
      );
      rot += step * 2;
      path.lineTo(
        center.dx + math.cos(rot) * outerRadius,
        center.dy + math.sin(rot) * outerRadius,
      );
    }
    path.close();

    canvas.drawPath(path, Paint()..color = const Color(0xFFF6C453));
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.honeyDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _StarJarPainter oldDelegate) {
    return oldDelegate.fillRatio != fillRatio ||
        oldDelegate.jarBg != jarBg ||
        oldDelegate.jarBorder != jarBorder;
  }
}
