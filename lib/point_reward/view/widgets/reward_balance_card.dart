import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Top header with 'Points and rewards', trophy button, and dark balance card.
class RewardBalanceCard extends StatelessWidget {
  const RewardBalanceCard({
    super.key,
    required this.balancePoints,
    required this.rank,
    required this.balanceCaption,
    required this.onTrophyTap,
  });

  final int balancePoints;
  final int rank;
  final String balanceCaption;
  final VoidCallback onTrophyTap;

  @override
  Widget build(BuildContext context) {
    final trophySize = AppFont.sp(context, 42).clamp(38.0, 46.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Points and rewards',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFont.title(
                  context,
                  color: AppColor.ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ).copyWith(fontSize: AppFont.sp(context, 22)),
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: Colors.white,
              shape: const CircleBorder(
                side: BorderSide(color: AppColor.line),
              ),
              child: InkWell(
                key: const Key('rewards_trophy_button'),
                onTap: onTrophyTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: trophySize,
                  height: trophySize,
                  child: Icon(
                    Icons.emoji_events_outlined,
                    color: AppColor.ink,
                    size: AppFont.sp(context, 21).clamp(18.0, 24.0),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppFont.sp(context, 16)),
        Container(
          padding: EdgeInsets.all(AppFont.sp(context, 18)),
          decoration: BoxDecoration(
            color: AppColor.ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your balance',
                    style: AppFont.body(
                      context,
                      color: const Color(0xFFD6D5E6),
                    ).copyWith(fontSize: AppFont.sp(context, 13.5)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E3D56),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Rank #$rank',
                      style: AppFont.caption(
                        context,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: AppFont.sp(context, 12)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppFont.sp(context, 10)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$balancePoints',
                    style: AppFont.display(
                      context,
                      color: AppColor.rewardAmber,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ).copyWith(fontSize: AppFont.sp(context, 38)),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'points',
                    style: AppFont.heading(
                      context,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: AppFont.sp(context, 16)),
                  ),
                ],
              ),
              SizedBox(height: AppFont.sp(context, 12)),
              Container(
                width: double.infinity,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColor.rewardAmber,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              SizedBox(height: AppFont.sp(context, 12)),
              Text(
                balanceCaption,
                style: AppFont.caption(
                  context,
                  color: const Color(0xFFD6D5E6),
                  height: 1.4,
                ).copyWith(fontSize: AppFont.sp(context, 12)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
