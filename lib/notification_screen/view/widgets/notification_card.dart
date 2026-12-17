import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/notification_model.dart';

/// Notification card highlighting unread entries with a primary border.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final NotificationItem item;
  final VoidCallback onTap;

  ({IconData icon, Color bg, Color fg}) _badgeVisual(NotificationType type) {
    return switch (type) {
      NotificationType.reward => (
        icon: Icons.card_giftcard_rounded,
        bg: AppColor.amberTint,
        fg: const Color(0xFF8C5300),
      ),
      NotificationType.billApproved => (
        icon: Icons.check_rounded,
        bg: AppColor.successTint,
        fg: AppColor.success,
      ),
      NotificationType.offer => (
        icon: Icons.local_offer_outlined,
        bg: AppColor.primaryTint,
        fg: AppColor.primary,
      ),
      NotificationType.billSlot => (
        icon: Icons.receipt_long_outlined,
        bg: AppColor.primaryTint,
        fg: AppColor.primary,
      ),
      NotificationType.referral => (
        icon: Icons.person_add_alt_1_outlined,
        bg: AppColor.amberTint,
        fg: const Color(0xFF8C5300),
      ),
      NotificationType.like => (
        icon: Icons.favorite_border_rounded,
        bg: AppColor.primaryTint,
        fg: AppColor.primary,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final badge = _badgeVisual(item.type);
    final iconBoxSize = AppFont.sp(context, 42).clamp(38.0, 46.0);
    final isUnread = !item.isRead;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('notification_card_${item.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.all(AppFont.sp(context, 14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnread ? AppColor.primary : AppColor.line,
              width: isUnread ? 1.25 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: iconBoxSize,
                height: iconBoxSize,
                decoration: BoxDecoration(
                  color: badge.bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(badge.icon, color: badge.fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppFont.body(
                        context,
                        color: AppColor.ink,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: AppFont.caption(
                        context,
                        color: AppColor.muted,
                        height: 1.4,
                      ).copyWith(fontSize: AppFont.sp(context, 13)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.timeAgo,
                      style: AppFont.caption(
                        context,
                        color: AppColor.muted,
                      ).copyWith(fontSize: AppFont.sp(context, 11.5)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
