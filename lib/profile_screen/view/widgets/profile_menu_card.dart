import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/profile_model.dart';

/// Grouped white card displaying the 5 profile menu options.
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({
    super.key,
    required this.user,
    required this.onMenuTap,
  });

  final ProfileUserData user;
  final ValueChanged<ProfileMenuType> onMenuTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.line),
      ),
      child: Column(
        children: [
          _MenuRow(
            rowKey: const Key('profile_menu_bills'),
            icon: Icons.receipt_long_outlined,
            title: 'My bills',
            trailing: Text(
              '${user.billsUploaded} this month',
              style: AppFont.caption(
                context,
                color: AppColor.muted,
              ).copyWith(fontSize: AppFont.sp(context, 12.5)),
            ),
            onTap: () => onMenuTap(ProfileMenuType.bills),
          ),
          const Divider(height: 1, color: AppColor.line),
          _MenuRow(
            rowKey: const Key('profile_menu_reviews'),
            icon: Icons.star_outline_rounded,
            title: 'My reviews',
            trailing: Text(
              '${user.reviewsCount} reviews',
              style: AppFont.caption(
                context,
                color: AppColor.muted,
              ).copyWith(fontSize: AppFont.sp(context, 12.5)),
            ),
            onTap: () => onMenuTap(ProfileMenuType.reviews),
          ),
          const Divider(height: 1, color: AppColor.line),
          _MenuRow(
            rowKey: const Key('profile_menu_channel'),
            icon: Icons.videocam_outlined,
            title: 'My channel',
            trailing: Text(
              '${user.videosCount} videos',
              style: AppFont.caption(
                context,
                color: AppColor.muted,
              ).copyWith(fontSize: AppFont.sp(context, 12.5)),
            ),
            onTap: () => onMenuTap(ProfileMenuType.channel),
          ),
          const Divider(height: 1, color: AppColor.line),
          _MenuRow(
            rowKey: const Key('profile_menu_leaderboard'),
            icon: Icons.emoji_events_outlined,
            title: 'Leaderboard',
            trailing: Text(
              'Rank #${user.rank}',
              style: AppFont.caption(
                context,
                color: AppColor.muted,
              ).copyWith(fontSize: AppFont.sp(context, 12.5)),
            ),
            onTap: () => onMenuTap(ProfileMenuType.leaderboard),
          ),
          const Divider(height: 1, color: AppColor.line),
          _MenuRow(
            rowKey: const Key('profile_menu_refer'),
            icon: Icons.person_add_alt_1_outlined,
            title: 'Refer a friend',
            trailing: Text(
              '+${user.referBonusPoints} pts',
              style: AppFont.caption(
                context,
                color: AppColor.muted,
              ).copyWith(fontSize: AppFont.sp(context, 12.5)),
            ),
            onTap: () => onMenuTap(ProfileMenuType.referFriend),
          ),
          const Divider(height: 1, color: AppColor.line),
          _MenuRow(
            rowKey: const Key('profile_menu_notifications'),
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            trailing: user.unreadNotifications > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.danger,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${user.unreadNotifications}',
                      style: AppFont.caption(
                        context,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: 11),
                    ),
                  )
                : Text(
                    'All read',
                    style: AppFont.caption(
                      context,
                      color: AppColor.muted,
                    ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                  ),
            onTap: () => onMenuTap(ProfileMenuType.notifications),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.rowKey,
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final Key rowKey;
  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: rowKey,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppFont.sp(context, 16),
          vertical: AppFont.sp(context, 14),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.primary, size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: AppFont.body(
                  context,
                  color: AppColor.ink,
                  fontWeight: FontWeight.w500,
                ).copyWith(fontSize: AppFont.sp(context, 14.5)),
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
