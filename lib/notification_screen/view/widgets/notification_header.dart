import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Top bar with circular back button, Notifications title, and Mark all read action.
class NotificationHeader extends StatelessWidget {
  const NotificationHeader({
    super.key,
    required this.hasUnread,
    required this.onBack,
    required this.onMarkAllRead,
  });

  final bool hasUnread;
  final VoidCallback onBack;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final backSize = AppFont.sp(context, 42).clamp(38.0, 46.0);

    return Row(
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(
            side: BorderSide(color: AppColor.line),
          ),
          child: InkWell(
            key: const Key('notifications_back_button'),
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: backSize,
              height: backSize,
              child: Icon(
                Icons.chevron_left_rounded,
                color: AppColor.ink,
                size: AppFont.sp(context, 24).clamp(20.0, 26.0),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Notifications',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFont.title(
              context,
              color: AppColor.ink,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ).copyWith(fontSize: AppFont.sp(context, 21)),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          key: const Key('mark_all_read_button'),
          onPressed: onMarkAllRead,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Mark all read',
            style: AppFont.caption(
              context,
              color: hasUnread ? AppColor.primary : AppColor.muted,
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: AppFont.sp(context, 13)),
          ),
        ),
      ],
    );
  }
}
