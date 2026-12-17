import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../model/onboarding_model.dart';

/// Scalable custom vector illustration for each [OnboardingSlideType]
/// using the BillReel brand palette.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.slideType,
    this.maxSize = 270,
  });

  final OnboardingSlideType slideType;
  final double maxSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: maxSize,
      height: maxSize * 0.86,
      child: CustomPaint(
        painter: _OnboardingIllustrationPainter(slideType: slideType),
      ),
    );
  }
}

class _OnboardingIllustrationPainter extends CustomPainter {
  const _OnboardingIllustrationPainter({required this.slideType});

  final OnboardingSlideType slideType;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawOrganicBackdrop(canvas, w, h);
    _drawSparkle(canvas, Offset(w * 0.56, h * 0.09), w * 0.042);
    _drawSparkle(canvas, Offset(w * 0.13, h * 0.42), w * 0.036);
    _drawFadedCoins(canvas, w, h);

    switch (slideType) {
      case OnboardingSlideType.earnRewards:
        _drawEarnRewardsScene(canvas, w, h);
      case OnboardingSlideType.uploadBills:
        _drawUploadBillsScene(canvas, w, h);
      case OnboardingSlideType.watchVideos:
        _drawWatchVideosScene(canvas, w, h);
      case OnboardingSlideType.redeemGifts:
        _drawRedeemGiftsScene(canvas, w, h);
    }
  }

  void _drawOrganicBackdrop(Canvas canvas, double w, double h) {
    final blobPaint = Paint()..color = AppColor.primaryTint;
    final path = Path()
      ..moveTo(w * 0.18, h * 0.25)
      ..cubicTo(w * 0.30, h * 0.06, w * 0.62, h * 0.14, w * 0.72, h * 0.26)
      ..cubicTo(w * 0.90, h * 0.32, w * 0.94, h * 0.62, w * 0.78, h * 0.78)
      ..cubicTo(w * 0.58, h * 0.94, w * 0.22, h * 0.90, w * 0.12, h * 0.72)
      ..cubicTo(w * 0.04, h * 0.56, w * 0.08, h * 0.36, w * 0.18, h * 0.25)
      ..close();
    canvas.drawPath(path, blobPaint);
  }

  void _drawFadedCoins(Canvas canvas, double w, double h) {
    final coinOuter = Paint()
      ..color = AppColor.rewardAmber.withValues(alpha: 0.48);
    final coinFaint = Paint()..color = AppColor.amberTint;
    canvas.drawCircle(Offset(w * 0.76, h * 0.17), w * 0.055, coinOuter);
    canvas.drawCircle(Offset(w * 0.84, h * 0.15), w * 0.048, coinFaint);
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius) {
    final sparklePaint = Paint()..color = AppColor.rewardAmber;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + radius * 0.22,
        center.dy - radius * 0.22,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.22,
        center.dy + radius * 0.22,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.22,
        center.dy + radius * 0.22,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.22,
        center.dy - radius * 0.22,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(path, sparklePaint);
  }

  void _drawStarCoin(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center + Offset(0, radius * 0.12),
      radius,
      Paint()..color = AppColor.ink.withValues(alpha: 0.08),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFFE08B00),
    );
    canvas.drawCircle(
      center,
      radius * 0.84,
      Paint()..color = AppColor.rewardAmber,
    );
    canvas.drawCircle(
      center,
      radius * 0.72,
      Paint()
        ..color = AppColor.amberTint.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.09,
    );

    final starPath = Path();
    const points = 5;
    final outer = radius * 0.44;
    final inner = radius * 0.2;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outer : inner;
      final angle = (math.pi / points) * i - math.pi / 2;
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = Colors.white);
  }

  void _drawBillCard(
    Canvas canvas,
    Offset center,
    double cardW,
    double cardH,
    double angle, {
    bool showScanBeam = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: cardW,
      height: cardH,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cardW * 0.14));

    canvas.drawRRect(
      rrect.shift(Offset(0, cardH * 0.04)),
      Paint()..color = AppColor.ink.withValues(alpha: 0.08),
    );
    canvas.drawRRect(rrect, Paint()..color = Colors.white);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = AppColor.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = cardW * 0.032,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: 'BILL',
        style: TextStyle(
          color: AppColor.ink,
          fontSize: cardW * 0.17,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -cardH * 0.36));

    final linePaint = Paint()
      ..color = AppColor.primaryTint
      ..strokeWidth = cardH * 0.045
      ..strokeCap = StrokeCap.round;
    final activeLinePaint = Paint()
      ..color = AppColor.primary.withValues(alpha: 0.35)
      ..strokeWidth = cardH * 0.045
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 4; i++) {
      final y = -cardH * 0.12 + i * (cardH * 0.12);
      canvas.drawLine(
        Offset(-cardW * 0.28, y),
        Offset(cardW * 0.28, y),
        i == 0 ? activeLinePaint : linePaint,
      );
    }

    canvas.drawLine(
      Offset(cardW * 0.08, cardH * 0.33),
      Offset(cardW * 0.28, cardH * 0.33),
      activeLinePaint,
    );

    if (showScanBeam) {
      final beamPaint = Paint()
        ..color = AppColor.primary
        ..strokeWidth = cardH * 0.03
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(-cardW * 0.38, -cardH * 0.04),
        Offset(cardW * 0.38, -cardH * 0.04),
        beamPaint,
      );
    }

    canvas.restore();
  }

  void _drawShoppingBag(Canvas canvas, Rect rect) {
    final bodyPath = Path()
      ..moveTo(rect.left + rect.width * 0.10, rect.top + rect.height * 0.22)
      ..lineTo(rect.right - rect.width * 0.10, rect.top + rect.height * 0.22)
      ..lineTo(rect.right, rect.bottom - rect.height * 0.08)
      ..quadraticBezierTo(
        rect.right,
        rect.bottom,
        rect.right - rect.width * 0.08,
        rect.bottom,
      )
      ..lineTo(rect.left + rect.width * 0.08, rect.bottom)
      ..quadraticBezierTo(
        rect.left,
        rect.bottom,
        rect.left,
        rect.bottom - rect.height * 0.08,
      )
      ..close();

    canvas.drawPath(
      bodyPath.shift(Offset(0, rect.height * 0.06)),
      Paint()..color = AppColor.ink.withValues(alpha: 0.08),
    );
    canvas.drawPath(bodyPath, Paint()..color = AppColor.rewardAmber);

    final sideFold = Path()
      ..moveTo(rect.right - rect.width * 0.10, rect.top + rect.height * 0.22)
      ..lineTo(rect.right, rect.bottom - rect.height * 0.08)
      ..lineTo(rect.right - rect.width * 0.20, rect.bottom)
      ..lineTo(rect.right - rect.width * 0.22, rect.top + rect.height * 0.22)
      ..close();
    canvas.drawPath(sideFold, Paint()..color = const Color(0xFFE89600));

    final handlePaint = Paint()
      ..color = AppColor.rewardAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = rect.width * 0.075
      ..strokeCap = StrokeCap.round;
    final handleRect = Rect.fromCenter(
      center: Offset(rect.center.dx - rect.width * 0.06, rect.top + rect.height * 0.22),
      width: rect.width * 0.42,
      height: rect.height * 0.42,
    );
    canvas.drawArc(handleRect, math.pi, math.pi, false, handlePaint);
  }

  void _drawEarnRewardsScene(Canvas canvas, double w, double h) {
    // Tilted BILL card on right
    _drawBillCard(
      canvas,
      Offset(w * 0.69, h * 0.47),
      w * 0.29,
      h * 0.46,
      0.24,
    );

    // Character torso (BillReel primary purple shirt)
    final shirtPaint = Paint()..color = AppColor.primary;
    final torsoPath = Path()
      ..moveTo(w * 0.18, h * 0.78)
      ..quadraticBezierTo(w * 0.18, h * 0.49, w * 0.34, h * 0.49)
      ..quadraticBezierTo(w * 0.48, h * 0.49, w * 0.50, h * 0.78)
      ..close();
    canvas.drawPath(torsoPath, shirtPaint);

    // Shirt darker sleeve shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.22, h * 0.64),
        width: w * 0.09,
        height: h * 0.16,
      ),
      Paint()..color = AppColor.primaryDark,
    );

    // Skin & head
    const skinColor = Color(0xFFFFC7A6);
    final skinPaint = Paint()..color = skinColor;

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.34, h * 0.48),
          width: w * 0.075,
          height: h * 0.08,
        ),
        Radius.circular(w * 0.02),
      ),
      skinPaint,
    );

    // Head
    canvas.drawCircle(Offset(w * 0.345, h * 0.36), w * 0.095, skinPaint);

    // Hair
    final hairPaint = Paint()..color = AppColor.ink;
    final hairPath = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.32, h * 0.28),
          width: w * 0.20,
          height: h * 0.13,
        ),
      )
      ..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.255, h * 0.35),
          width: w * 0.06,
          height: h * 0.11,
        ),
      );
    canvas.drawPath(hairPath, hairPaint);

    // Eyes & smile
    canvas.drawCircle(Offset(w * 0.37, h * 0.365), w * 0.009, hairPaint);
    canvas.drawCircle(Offset(w * 0.415, h * 0.365), w * 0.009, hairPaint);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.388, h * 0.405),
        width: w * 0.042,
        height: w * 0.028,
      ),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = AppColor.danger
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.009
        ..strokeCap = StrokeCap.round,
    );

    // Forearm holding phone
    canvas.drawLine(
      Offset(w * 0.25, h * 0.65),
      Offset(w * 0.47, h * 0.52),
      Paint()
        ..color = skinColor
        ..strokeWidth = w * 0.068
        ..strokeCap = StrokeCap.round,
    );

    // Smartphone
    canvas.save();
    canvas.translate(w * 0.515, h * 0.45);
    canvas.rotate(0.28);
    final phoneRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.10, height: h * 0.22),
      Radius.circular(w * 0.022),
    );
    canvas.drawRRect(phoneRRect, Paint()..color = AppColor.ink);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.076, height: h * 0.175),
        Radius.circular(w * 0.015),
      ),
      Paint()..color = const Color(0xFF28264C),
    );
    canvas.restore();

    // Amber shopping bag overlapping center-bottom
    _drawShoppingBag(
      canvas,
      Rect.fromLTWH(w * 0.44, h * 0.57, w * 0.24, h * 0.28),
    );

    // Star coin at bottom-right
    _drawStarCoin(canvas, Offset(w * 0.77, h * 0.74), w * 0.095);
  }

  void _drawUploadBillsScene(Canvas canvas, double w, double h) {
    // Centered tilted bill + phone frame scanning it
    _drawBillCard(
      canvas,
      Offset(w * 0.47, h * 0.49),
      w * 0.34,
      h * 0.54,
      -0.06,
      showScanBeam: true,
    );

    // Phone scanner corners around bill
    final cornerPaint = Paint()
      ..color = AppColor.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;

    final frame = Rect.fromCenter(
      center: Offset(w * 0.47, h * 0.49),
      width: w * 0.46,
      height: h * 0.62,
    );
    final arm = w * 0.075;
    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(frame.left, frame.top + arm)
        ..lineTo(frame.left, frame.top)
        ..lineTo(frame.left + arm, frame.top),
      cornerPaint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(frame.right - arm, frame.top)
        ..lineTo(frame.right, frame.top)
        ..lineTo(frame.right, frame.top + arm),
      cornerPaint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(frame.left, frame.bottom - arm)
        ..lineTo(frame.left, frame.bottom)
        ..lineTo(frame.left + arm, frame.bottom),
      cornerPaint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(frame.right - arm, frame.bottom)
        ..lineTo(frame.right, frame.bottom)
        ..lineTo(frame.right, frame.bottom - arm),
      cornerPaint,
    );

    // Approved green check badge
    final badgeCenter = Offset(w * 0.71, h * 0.30);
    canvas.drawCircle(badgeCenter, w * 0.08, Paint()..color = AppColor.success);
    canvas.drawPath(
      Path()
        ..moveTo(badgeCenter.dx - w * 0.032, badgeCenter.dy)
        ..lineTo(badgeCenter.dx - w * 0.008, badgeCenter.dy + w * 0.026)
        ..lineTo(badgeCenter.dx + w * 0.036, badgeCenter.dy - w * 0.024),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    _drawStarCoin(canvas, Offset(w * 0.74, h * 0.72), w * 0.09);
  }

  void _drawWatchVideosScene(Canvas canvas, double w, double h) {
    // Vertical Reel player card
    final cardRect = Rect.fromCenter(
      center: Offset(w * 0.48, h * 0.50),
      width: w * 0.36,
      height: h * 0.64,
    );
    final rrect = RRect.fromRectAndRadius(cardRect, Radius.circular(w * 0.06));
    canvas.drawRRect(
      rrect.shift(Offset(0, h * 0.03)),
      Paint()..color = AppColor.ink.withValues(alpha: 0.12),
    );
    canvas.drawRRect(rrect, Paint()..color = AppColor.ink);

    // Inner purple reel gradient screen
    final screenRect = Rect.fromCenter(
      center: Offset(w * 0.48, h * 0.50),
      width: w * 0.31,
      height: h * 0.56,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(screenRect, Radius.circular(w * 0.04)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.primary, AppColor.primaryDark],
        ).createShader(screenRect),
    );

    // Play circle & triangle
    final playCenter = Offset(w * 0.48, h * 0.48);
    canvas.drawCircle(playCenter, w * 0.075, Paint()..color = Colors.white);
    final tri = Path()
      ..moveTo(playCenter.dx - w * 0.02, playCenter.dy - w * 0.03)
      ..lineTo(playCenter.dx + w * 0.034, playCenter.dy)
      ..lineTo(playCenter.dx - w * 0.02, playCenter.dy + w * 0.03)
      ..close();
    canvas.drawPath(tri, Paint()..color = AppColor.primary);

    // Amber progress bar inside reel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.35, h * 0.72, w * 0.18, h * 0.018),
        Radius.circular(h * 0.01),
      ),
      Paint()..color = AppColor.rewardAmber,
    );

    // Floating coin & shopping bag accent
    _drawStarCoin(canvas, Offset(w * 0.74, h * 0.42), w * 0.085);
    _drawShoppingBag(
      canvas,
      Rect.fromLTWH(w * 0.62, h * 0.57, w * 0.20, h * 0.24),
    );
  }

  void _drawRedeemGiftsScene(Canvas canvas, double w, double h) {
    // Coupon ticket behind gift
    canvas.save();
    canvas.translate(w * 0.36, h * 0.42);
    canvas.rotate(-0.18);
    final couponRect = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.32,
      height: h * 0.24,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(couponRect, Radius.circular(w * 0.035)),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(couponRect, Radius.circular(w * 0.035)),
      Paint()
        ..color = AppColor.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.014,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '₹50 OFF',
        style: TextStyle(
          color: AppColor.primary,
          fontSize: w * 0.055,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();

    // Gift box in BillReel primary + amber ribbon
    final boxRect = Rect.fromCenter(
      center: Offset(w * 0.53, h * 0.61),
      width: w * 0.30,
      height: h * 0.30,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, Radius.circular(w * 0.035)),
      Paint()..color = AppColor.primary,
    );
    final lidRect = Rect.fromCenter(
      center: Offset(w * 0.53, h * 0.46),
      width: w * 0.34,
      height: h * 0.09,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(lidRect, Radius.circular(w * 0.025)),
      Paint()..color = AppColor.primaryDark,
    );
    // Vertical ribbon
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(w * 0.53, h * 0.58),
        width: w * 0.06,
        height: h * 0.34,
      ),
      Paint()..color = AppColor.rewardAmber,
    );
    // Ribbon bow loops
    final bowPaint = Paint()
      ..color = AppColor.rewardAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.47, h * 0.39),
        width: w * 0.09,
        height: h * 0.07,
      ),
      bowPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.59, h * 0.39),
        width: w * 0.09,
        height: h * 0.07,
      ),
      bowPaint,
    );

    _drawStarCoin(canvas, Offset(w * 0.77, h * 0.69), w * 0.09);
  }

  @override
  bool shouldRepaint(covariant _OnboardingIllustrationPainter oldDelegate) {
    return oldDelegate.slideType != slideType;
  }
}
