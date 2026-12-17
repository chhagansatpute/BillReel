import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Top bar with BillReel logo, points pill, and notification bell.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.brandName,
    required this.points,
    required this.hasUnreadNotifications,
    required this.onNotificationTap,
  });

  final String brandName;
  final int points;
  final bool hasUnreadNotifications;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final bellSize = AppFont.sp(context, 40).clamp(36.0, 44.0);

    return Row(
      children: [
        Expanded(
          child: Text(
            brandName,
            style: AppFont.title(
              context,
              color: AppColor.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ).copyWith(fontSize: AppFont.sp(context, 22)),
          ),
        ),
        Container(
          key: const Key('dashboard_points_pill'),
          padding: EdgeInsets.symmetric(
            horizontal: AppFont.sp(context, 14),
            vertical: AppFont.sp(context, 7),
          ),
          decoration: BoxDecoration(
            color: AppColor.rewardAmber,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$points pts',
            style: AppFont.caption(
              context,
              color: AppColor.ink,
              fontWeight: FontWeight.w700,
            ).copyWith(fontSize: AppFont.sp(context, 13)),
          ),
        ),
        const SizedBox(width: 10),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white,
              shape: const CircleBorder(
                side: BorderSide(color: AppColor.line),
              ),
              child: InkWell(
                key: const Key('dashboard_notification_button'),
                onTap: onNotificationTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: bellSize,
                  height: bellSize,
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: AppColor.ink,
                    size: AppFont.sp(context, 21).clamp(18.0, 24.0),
                  ),
                ),
              ),
            ),
            if (hasUnreadNotifications)
              Positioned(
                right: 3,
                top: 3,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColor.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
