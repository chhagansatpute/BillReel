import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/login_model.dart';

/// Top hero banner featuring the BillReel brand and receipt-to-reel artwork.
class LoginHeroSection extends StatelessWidget {
  const LoginHeroSection({
    super.key,
    required this.data,
    required this.height,
  });

  final LoginScreenData data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final illustrationScale = (height / 315.0).clamp(0.68, 1.08);
    final horizontalPadding = AppFont.sp(context, 22);

    return Container(
      width: double.infinity,
      height: height,
      color: AppColor.primary,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14 * illustrationScale,
        horizontalPadding,
        22 * illustrationScale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.brandName,
            style: AppFont.heading(
              context,
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ).copyWith(fontSize: AppFont.sp(context, 20)),
          ),
          Expanded(
            child: Center(
              child: Transform.scale(
                scale: illustrationScale,
                child: _ReceiptReelArtwork(data: data),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptReelArtwork extends StatelessWidget {
  const _ReceiptReelArtwork({required this.data});

  final LoginScreenData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: 215,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 16,
            top: 16,
            child: Transform.rotate(
              angle: -0.14,
              child: _ReceiptCard(
                totalLabel: data.receiptTotalLabel,
                totalAmount: data.receiptTotalAmount,
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 8,
            child: Transform.rotate(
              angle: 0.11,
              child: const _ReelCard(),
            ),
          ),
          Positioned(
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: AppColor.rewardAmber,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3314142B),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                data.rewardBadgeText,
                style: AppFont.caption(
                  context,
                  color: AppColor.ink,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.totalLabel,
    required this.totalAmount,
  });

  final String totalLabel;
  final String totalAmount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 152,
      height: 174,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2414142B),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 6,
            decoration: BoxDecoration(
              color: AppColor.ink,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 12),
          const _ReceiptLine(widthFactor: 0.92),
          const SizedBox(height: 7),
          const _ReceiptLine(widthFactor: 0.80),
          const SizedBox(height: 7),
          const _ReceiptLine(widthFactor: 0.86),
          const SizedBox(height: 7),
          const _ReceiptLine(widthFactor: 0.62),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    totalLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColor.muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    totalAmount,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColor.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: AppColor.line,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _ReelCard extends StatelessWidget {
  const _ReelCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 136,
      height: 184,
      decoration: BoxDecoration(
        color: AppColor.ink,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3614142B),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: AppColor.primary,
            size: 28,
          ),
        ),
      ),
    );
  }
}
