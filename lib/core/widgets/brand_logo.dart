import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Official Alnokhba Cars ("النخبة للسيارات") geometric brand emblem.
///
/// Renders the exact same Arabic Kufic "ن" inside an open 360° / steering-wheel
/// ring with the signature burnt-orange dot (`#E85D1A`) used for the app
/// launcher icons across Android, iOS, and Web.
class BrandLogoMark extends StatelessWidget {
  const BrandLogoMark({
    super.key,
    this.size = 44,
    this.showBackgroundBadge = true,
    this.forceDarkBadge = false,
  });

  final double size;
  final bool showBackgroundBadge;
  final bool forceDarkBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final useDarkBadge = forceDarkBadge || context.isDarkMode;
    final primaryStrokeColor = showBackgroundBadge
        ? (useDarkBadge ? Colors.white : AppColors.midnightBg)
        : colors.textPrimary;

    final emblem = CustomPaint(
      size: Size.square(size),
      painter: _BrandMarkPainter(
        strokeColor: primaryStrokeColor,
        accentColor: AppColors.primaryOrange,
        accentLightColor: const Color(0xFFFF7B39),
      ),
    );

    if (!showBackgroundBadge) {
      return SizedBox.square(dimension: size, child: emblem);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: useDarkBadge
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xFF1B253A),
                  AppColors.midnightBg,
                ],
              )
            : LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.white,
                  colors.surfaceMuted,
                ],
              ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: useDarkBadge
              ? AppColors.midnightBorder
              : colors.border,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.1),
      child: emblem,
    );
  }
}

/// Full Alnokhba brand lockup combining [BrandLogoMark] with the Arabic wordmark.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.markSize = 42,
    this.showSubtitle = true,
    this.vertical = false,
  });

  final double markSize;
  final bool showSubtitle;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          vertical ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          'النخبة',
          style: textTheme.titleLarge?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w800,
            height: 1.05,
            letterSpacing: -0.2,
          ),
        ),
        if (showSubtitle)
          Text(
            'للسيارات',
            style: textTheme.labelSmall?.copyWith(
              color: colors.primary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );

    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandLogoMark(size: markSize, forceDarkBadge: true),
          const SizedBox(height: 6),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandLogoMark(size: markSize, forceDarkBadge: true),
        const SizedBox(width: 10),
        wordmark,
      ],
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({
    required this.strokeColor,
    required this.accentColor,
    required this.accentLightColor,
  });

  final Color strokeColor;
  final Color accentColor;
  final Color accentLightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h) / 1024.0;

    canvas.save();
    canvas.translate((w - 1024 * s) / 2, (h - 1024 * s) / 2);
    canvas.scale(s);

    final accentShader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [accentLightColor, accentColor],
    ).createShader(const Rect.fromLTWH(160, 160, 704, 704));

    // 1. Outer 360° / Steering-Wheel Open Geometric Ring (Primary Arc)
    final outerRect = Rect.fromCircle(
      center: const Offset(512, 512),
      radius: 336,
    );
    final ringPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 50
      ..strokeCap = StrokeCap.round;

    // Sweeps from 30° clockwise around bottom, left, and top (~245°)
    canvas.drawArc(
      outerRect,
      30 * math.pi / 180,
      265 * math.pi / 180,
      false,
      ringPaint,
    );

    // 2. Kinetic Burnt-Orange 360° Motion Arc Segment (Upper-Right)
    final orangeArcPaint = Paint()
      ..shader = accentShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 50
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      outerRect,
      -48 * math.pi / 180,
      60 * math.pi / 180,
      false,
      orangeArcPaint,
    );

    // 3. Bold Modern Geometric Kufic Arabic Letter 'ن' (Noon)
    final kuficNoon = Path()
      ..moveTo(672, 444)
      ..lineTo(672, 586)
      ..quadraticBezierTo(672, 652, 606, 652)
      ..lineTo(418, 652)
      ..quadraticBezierTo(352, 652, 352, 586)
      ..lineTo(352, 496);

    final noonPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 72
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(kuficNoon, noonPaint);

    // 4. Signature Burnt-Orange Geometric Kufic Diamond Dot (نقطة حرف النون)
    canvas.save();
    canvas.translate(512, 428);
    canvas.rotate(math.pi / 4);
    final dotRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-52, -52, 104, 104),
      const Radius.circular(24),
    );
    canvas.drawRRect(
      dotRRect,
      Paint()..shader = accentShader,
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.accentLightColor != accentLightColor;
  }
}
