import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/dashboard_model.dart';

/// Highlighted offer card with Claim validation state.
class OfferBannerCard extends StatelessWidget {
  const OfferBannerCard({
    super.key,
    required this.offer,
    required this.onClaim,
  });

  final OfferItem offer;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final iconBoxSize = AppFont.sp(context, 44).clamp(40.0, 50.0);

    return Container(
      padding: EdgeInsets.all(AppFont.sp(context, 14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.line),
      ),
      child: Row(
        children: [
          Container(
            width: iconBoxSize,
            height: iconBoxSize,
            decoration: BoxDecoration(
              color: AppColor.amberTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: Color(0xFF8C5300),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  style: AppFont.body(
                    context,
                    color: AppColor.ink,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                ),
                const SizedBox(height: 4),
                Text(
                  offer.validityLabel,
                  style: AppFont.caption(
                    context,
                    color: AppColor.muted,
                  ).copyWith(fontSize: AppFont.sp(context, 12)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: AppFont.sp(context, 38).clamp(34.0, 42.0),
            child: FilledButton(
              key: const Key('offer_claim_button'),
              onPressed: onClaim,
              style: FilledButton.styleFrom(
                backgroundColor: offer.isClaimed
                    ? AppColor.successTint
                    : AppColor.primary,
                foregroundColor: offer.isClaimed
                    ? AppColor.success
                    : Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: AppFont.sp(context, 16),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                offer.isClaimed ? 'Claimed' : 'Claim',
                style: AppFont.caption(
                  context,
                  color: offer.isClaimed ? AppColor.success : Colors.white,
                  fontWeight: FontWeight.w600,
                ).copyWith(fontSize: AppFont.sp(context, 13)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
