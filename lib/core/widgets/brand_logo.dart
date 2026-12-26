import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Official Smart Cars ("سمارت للسيارات") geometric brand emblem.
///
/// Renders the exact same performance car tire (sculpted tread lugs, dual-tone
/// sidewall, and alloy rim) framing a modern Arabic Kufic "س" (Seen) with the
/// signature burnt-orange accent (`#E85D1A`) used for all app launcher icons.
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
        accentLightColor: const Color(0xFFFF7D3B),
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
          color: useDarkBadge ? AppColors.midnightBorder : colors.border,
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
      padding: EdgeInsets.all(size * 0.08),
      child: emblem,
    );
  }
}

/// Full Smart Cars brand lockup combining [BrandLogoMark] with the Arabic wordmark.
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
          'سمارت',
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

  static const List<double> _whiteTreadAnglesDeg = [
    0,
    100,
    120,
    140,
    160,
    180,
    200,
    220,
    240,
    260,
    280,
    300,
    320,
    340,
  ];

  static const List<double> _orangeTreadAnglesDeg = [20, 40, 60, 80];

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
    ).createShader(const Rect.fromLTWH(200, 140, 660, 680));

    final whiteFillPaint = Paint()..color = strokeColor;
    final orangeFillPaint = Paint()..shader = accentShader;

    // 1. Sculpted Performance Car Tire Tread Lugs (18 blocks every 20°)
    final lugRect = RRect.fromLTRBR(
      476,
      118,
      548,
      158,
      const Radius.circular(10),
    );
    for (final deg in _whiteTreadAnglesDeg) {
      canvas.save();
      canvas.translate(512, 512);
      canvas.rotate(deg * math.pi / 180);
      canvas.translate(-512, -512);
      canvas.drawRRect(lugRect, whiteFillPaint);
      canvas.restore();
    }
    for (final deg in _orangeTreadAnglesDeg) {
      canvas.save();
      canvas.translate(512, 512);
      canvas.rotate(deg * math.pi / 180);
      canvas.translate(-512, -512);
      canvas.drawRRect(lugRect, orangeFillPaint);
      canvas.restore();
    }

    // 2. Thick Dual-Tone Car Tire Sidewall Ring
    final tireRect = Rect.fromCircle(
      center: const Offset(512, 512),
      radius: 345,
    );
    final sidewallWhitePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 52
      ..strokeCap = StrokeCap.round;

    // Sweeps from 7° (97° clockwise from top) around bottom, left & top to -87°
    canvas.drawArc(
      tireRect,
      7 * math.pi / 180,
      266 * math.pi / 180,
      false,
      sidewallWhitePaint,
    );

    final sidewallOrangePaint = Paint()
      ..shader = accentShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 52
      ..strokeCap = StrokeCap.round;

    // Upper-right performance tire segment (18° to 82° clockwise from top)
    canvas.drawArc(
      tireRect,
      -72 * math.pi / 180,
      64 * math.pi / 180,
      false,
      sidewallOrangePaint,
    );

    // 3. Inner Precision Alloy Rim Ring & Sport Caliper Accent
    final rimRect = Rect.fromCircle(
      center: const Offset(512, 512),
      radius: 282,
    );
    canvas.drawCircle(
      const Offset(512, 512),
      282,
      Paint()
        ..color = strokeColor.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );
    canvas.drawArc(
      rimRect,
      -70 * math.pi / 180,
      60 * math.pi / 180,
      false,
      Paint()
        ..shader = accentShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    // 4. Bold Modern Geometric Arabic Kufic Letter 'س' (Seen for سمارت)
    final kuficSeenPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 52
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final seenMain = Path()
      ..moveTo(704, 416)
      ..lineTo(704, 508)
      ..quadraticBezierTo(704, 540, 672, 540)
      ..lineTo(508, 540)
      ..lineTo(508, 584)
      ..quadraticBezierTo(508, 652, 440, 652)
      ..lineTo(384, 652)
      ..quadraticBezierTo(316, 652, 316, 584)
      ..lineTo(316, 498);
    canvas.drawPath(seenMain, kuficSeenPaint);

    // Middle & left teeth of 'س'
    canvas.drawLine(const Offset(606, 416), const Offset(606, 536), kuficSeenPaint);
    canvas.drawLine(const Offset(508, 416), const Offset(508, 540), kuficSeenPaint);

    // 5. Signature Burnt-Orange Smart Speed Bar beneath the teeth
    canvas.drawRRect(
      RRect.fromLTRBR(578, 610, 730, 652, const Radius.circular(21)),
      orangeFillPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.accentLightColor != accentLightColor;
  }
}
