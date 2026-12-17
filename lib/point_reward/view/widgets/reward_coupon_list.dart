import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/point_reward_model.dart';

/// 'Redeem coupons' section with 'See all' toggle and balance-validated actions.
class RewardCouponList extends StatelessWidget {
  const RewardCouponList({
    super.key,
    required this.coupons,
    required this.balancePoints,
    required this.showAllCoupons,
    required this.hasMoreCoupons,
    required this.onToggleSeeAll,
    required this.onRedeemTap,
  });

  final List<RewardCouponItem> coupons;
  final int balancePoints;
  final bool showAllCoupons;
  final bool hasMoreCoupons;
  final VoidCallback onToggleSeeAll;
  final ValueChanged<RewardCouponItem> onRedeemTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Redeem coupons',
              style: AppFont.heading(
                context,
                color: AppColor.ink,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: AppFont.sp(context, 16)),
            ),
            if (hasMoreCoupons)
              TextButton(
                key: const Key('rewards_see_all_button'),
                onPressed: onToggleSeeAll,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  showAllCoupons ? 'Show less' : 'See all',
                  style: AppFont.caption(
                    context,
                    color: AppColor.primary,
                    fontWeight: FontWeight.w600,
                  ).copyWith(fontSize: AppFont.sp(context, 13.5)),
                ),
              ),
          ],
        ),
        SizedBox(height: AppFont.sp(context, 12)),
        ...coupons.map(
          (coupon) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CouponCard(
              coupon: coupon,
              balancePoints: balancePoints,
              onTap: () => onRedeemTap(coupon),
            ),
          ),
        ),
      ],
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.coupon,
    required this.balancePoints,
    required this.onTap,
  });

  final RewardCouponItem coupon;
  final int balancePoints;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final canRedeem = balancePoints >= coupon.requiredPoints;
    final needed = coupon.requiredPoints - balancePoints;
    final badgeSize = AppFont.sp(context, 52).clamp(46.0, 58.0);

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
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: AppColor.amberTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    coupon.valueLabel,
                    style: AppFont.body(
                      context,
                      color: const Color(0xFF8C5300),
                      fontWeight: FontWeight.w800,
                    ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppFont.body(
                    context,
                    color: AppColor.ink,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                ),
                const SizedBox(height: 4),
                Text(
                  '${coupon.requiredPoints} points',
                  style: AppFont.caption(
                    context,
                    color: AppColor.muted,
                  ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: AppFont.sp(context, 38).clamp(34.0, 42.0),
            child: FilledButton(
              key: Key('redeem_coupon_${coupon.id}'),
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: canRedeem
                    ? AppColor.rewardAmber
                    : AppColor.primaryTint,
                foregroundColor: canRedeem ? AppColor.ink : AppColor.muted,
                elevation: 0,
                padding: EdgeInsets.symmetric(
                  horizontal: AppFont.sp(context, 14),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                canRedeem ? 'Redeem' : '$needed more',
                style: AppFont.caption(
                  context,
                  color: canRedeem ? AppColor.ink : AppColor.muted,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: AppFont.sp(context, 13)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
