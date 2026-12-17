import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Custom shopping-bag + play-button icon paired with the BillReel title & tagline.
class SplashBrandLogo extends StatelessWidget {
  const SplashBrandLogo({
    super.key,
    required this.appName,
    required this.tagline,
    required this.iconScale,
  });

  final String appName;
  final String tagline;
  final double iconScale;

  @override
  Widget build(BuildContext context) {
    final bagWidth = 92.0 * iconScale;
    final bagHeight = 96.0 * iconScale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: bagWidth,
          height: bagHeight,
          child: CustomPaint(
            painter: _ShoppingPlayIconPainter(),
          ),
        ),
        SizedBox(height: 18 * iconScale),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            appName,
            style: AppFont.display(
              context,
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ).copyWith(fontSize: AppFont.sp(context, 40)),
          ),
        ),
        SizedBox(height: 8 * iconScale),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            tagline,
            style: AppFont.body(
              context,
              color: const Color(0xFFEBE8FF),
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ).copyWith(fontSize: AppFont.sp(context, 15.5)),
          ),
        ),
      ],
    );
  }
}

class _ShoppingPlayIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top shopping bag handle.
    final handlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [AppColor.rewardAmber, Color(0xFFFFD479)],
      ).createShader(Rect.fromLTWH(w * 0.28, 0, w * 0.44, h * 0.34));

    final handleRect = Rect.fromLTWH(w * 0.31, h * 0.06, w * 0.38, h * 0.40);
    canvas.drawArc(handleRect, 3.14159, 3.14159, false, handlePaint);

    // Tapered shopping bag body.
    final bagPath = Path()
      ..moveTo(w * 0.17, h * 0.29)
      ..quadraticBezierTo(w * 0.17, h * 0.24, w * 0.23, h * 0.24)
      ..lineTo(w * 0.77, h * 0.24)
      ..quadraticBezierTo(w * 0.83, h * 0.24, w * 0.83, h * 0.29)
      ..lineTo(w * 0.90, h * 0.84)
      ..quadraticBezierTo(w * 0.91, h * 0.93, w * 0.81, h * 0.93)
      ..lineTo(w * 0.19, h * 0.93)
      ..quadraticBezierTo(w * 0.09, h * 0.93, w * 0.10, h * 0.84)
      ..close();

    final bagShadow = Paint()
      ..color = const Color(0x3614142B)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(bagPath.shift(const Offset(0, 5)), bagShadow);

    final bagPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFD875), AppColor.rewardAmber, AppColor.primaryTint],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, h * 0.24, w, h * 0.7));
    canvas.drawPath(bagPath, bagPaint);

    // Inner rounded play tile using app primary colors.
    final playTileRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.26, h * 0.40, w * 0.48, h * 0.38),
      Radius.circular(w * 0.11),
    );
    final playTilePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColor.primary, AppColor.primaryDark],
      ).createShader(playTileRect.outerRect);
    canvas.drawRRect(playTileRect, playTilePaint);

    // White play triangle centered inside the tile.
    final cx = w * 0.52;
    final cy = h * 0.59;
    final triRadius = w * 0.125;
    final triPath = Path()
      ..moveTo(cx - triRadius * 0.75, cy - triRadius * 0.85)
      ..lineTo(cx + triRadius * 0.95, cy)
      ..lineTo(cx - triRadius * 0.75, cy + triRadius * 0.85)
      ..close();
    canvas.drawPath(triPath, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
