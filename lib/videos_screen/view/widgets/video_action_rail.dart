import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/videos_model.dart';

/// Right vertical action rail with Like, Comment, Share (+10 pts), and Skip.
class VideoActionRail extends StatelessWidget {
  const VideoActionRail({
    super.key,
    required this.reel,
    required this.onToggleLike,
    required this.onOpenComments,
    required this.onShare,
    required this.onSkip,
  });

  final VideoReelItem reel;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenComments;
  final VoidCallback onShare;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final gap = AppFont.sp(context, 12).clamp(8.0, 16.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          buttonKey: const Key('video_like_button'),
          icon: reel.isLiked
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          iconColor: reel.isLiked ? AppColor.rewardAmber : Colors.white,
          label: reel.formattedLikes,
          onTap: onToggleLike,
        ),
        SizedBox(height: gap),
        _ActionButton(
          buttonKey: const Key('video_comment_button'),
          icon: Icons.chat_bubble_outline_rounded,
          iconColor: Colors.white,
          label: '${reel.commentsCount}',
          onTap: onOpenComments,
        ),
        SizedBox(height: gap),
        _ActionButton(
          buttonKey: const Key('video_share_button'),
          icon: Icons.share_outlined,
          iconColor: Colors.white,
          label: '+${reel.shareRewardPoints} pts',
          onTap: onShare,
        ),
        SizedBox(height: gap),
        _ActionButton(
          buttonKey: const Key('video_skip_button'),
          icon: Icons.block_rounded,
          iconColor: Colors.white,
          label: 'Skip',
          onTap: onSkip,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.buttonKey,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final circleSize = AppFont.sp(context, 44).clamp(38.0, 48.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: const Color(0x4DFFFFFF),
          shape: const CircleBorder(),
          child: InkWell(
            key: buttonKey,
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: circleSize,
              height: circleSize,
              child: Icon(icon, color: iconColor, size: 22),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppFont.caption(
            context,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ).copyWith(fontSize: AppFont.sp(context, 11.5)),
        ),
      ],
    );
  }
}
