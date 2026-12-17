import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';

/// Tilted gift box with amber ribbon, floating coins, and sparkle star.
class SplashGiftArtwork extends StatelessWidget {
  const SplashGiftArtwork({super.key, required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final width = 200.0 * scale;
    final height = 148.0 * scale;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 12 * scale,
            top: 24 * scale,
            child: _CoinBadge(size: 28 * scale),
          ),
          Positioned(
            right: 10 * scale,
            bottom: 16 * scale,
            child: _CoinBadge(size: 32 * scale),
          ),
          Positioned(
            right: 26 * scale,
            top: 38 * scale,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColor.rewardAmber,
              size: 16 * scale,
            ),
          ),
          Transform.rotate(
            angle: -0.18,
            child: SizedBox(
              width: 106 * scale,
              height: 106 * scale,
              child: CustomPaint(
                painter: _GiftBoxPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinBadge extends StatelessWidget {
  const _CoinBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFDA7B), AppColor.rewardAmber],
        ),
        border: Border.all(
          color: const Color(0xFFFFF4DB),
          width: (size * 0.08).clamp(1.2, 2.5),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3314142B),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

class _GiftBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft drop shadow.
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.34, w * 0.76, h * 0.62),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(
      shadowRect.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x4014142B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Gift box base using AppColor primary/tint palette.
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.33, w * 0.76, h * 0.60),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(
      boxRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8C76FF), AppColor.primary],
        ).createShader(boxRect.outerRect),
    );

    // Gift box lid.
    final lidRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.07, h * 0.21, w * 0.86, h * 0.17),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(
      lidRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.primaryTint, Color(0xFF9F8CFF)],
        ).createShader(lidRect.outerRect),
    );

    // Vertical & horizontal amber ribbons.
    final ribbonPaint = Paint()..color = AppColor.rewardAmber;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.43, h * 0.21, w * 0.14, h * 0.72),
      ribbonPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, h * 0.56, w * 0.76, h * 0.12),
      ribbonPaint,
    );

    // Top bow loops.
    final bowPaint = Paint()
      ..color = AppColor.rewardAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(
      Rect.fromLTWH(w * 0.24, h * 0.05, w * 0.24, h * 0.16),
      bowPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.52, h * 0.05, w * 0.24, h * 0.16),
      bowPaint,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.17),
      w * 0.065,
      Paint()..color = const Color(0xFFFFD875),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
