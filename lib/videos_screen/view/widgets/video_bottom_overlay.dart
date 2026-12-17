import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/videos_model.dart';

/// Bottom creator info, Follow button, caption, progress bar, and offers CTA.
class VideoBottomOverlay extends StatelessWidget {
  const VideoBottomOverlay({
    super.key,
    required this.reel,
    required this.progress,
    required this.onToggleFollow,
    required this.onViewOffers,
  });

  final VideoReelItem reel;
  final double progress;
  final VoidCallback onToggleFollow;
  final VoidCallback onViewOffers;

  @override
  Widget build(BuildContext context) {
    final avatarRadius = AppFont.sp(context, 18).clamp(15.0, 20.0);
    final buttonHeight = AppFont.sp(context, 48).clamp(44.0, 54.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: AppColor.primary,
              child: Text(
                reel.creatorInitial,
                style: AppFont.caption(
                  context,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: AppFont.sp(context, 14)),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                reel.creatorHandle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFont.body(
                  context,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: AppFont.sp(context, 14.5)),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              key: const Key('video_follow_button'),
              onPressed: onToggleFollow,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: reel.isFollowing
                    ? const Color(0x33FFFFFF)
                    : Colors.transparent,
                side: const BorderSide(color: Colors.white, width: 1.1),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(
                reel.isFollowing ? 'Following' : 'Follow',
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
        Text(
          reel.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppFont.body(
            context,
            color: Colors.white,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ).copyWith(fontSize: AppFont.sp(context, 14)),
        ),
        if (reel.hashtags.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            reel.hashtags,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFont.caption(
              context,
              color: const Color(0xB3FFFFFF),
            ).copyWith(fontSize: AppFont.sp(context, 12)),
          ),
        ],
        SizedBox(height: AppFont.sp(context, 12)),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 4,
            backgroundColor: const Color(0x33FFFFFF),
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColor.rewardAmber,
            ),
          ),
        ),
        SizedBox(height: AppFont.sp(context, 14)),
        SizedBox(
          width: double.infinity,
          height: buttonHeight,
          child: FilledButton(
            key: const Key('view_related_offers_button'),
            onPressed: onViewOffers,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColor.ink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'View related offers',
              style: AppFont.body(
                context,
                color: AppColor.ink,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: AppFont.sp(context, 14.5)),
            ),
          ),
        ),
      ],
    );
  }
}
