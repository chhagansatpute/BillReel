import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/videos_model.dart';

/// Top overlay bar with back button, Following/For you tabs, and reward pill.
class VideoTopOverlay extends StatelessWidget {
  const VideoTopOverlay({
    super.key,
    required this.selectedTab,
    required this.watchRewardPoints,
    required this.hasEarnedWatchReward,
    required this.onBack,
    required this.onSelectTab,
  });

  final VideoFeedTab selectedTab;
  final int watchRewardPoints;
  final bool hasEarnedWatchReward;
  final VoidCallback onBack;
  final ValueChanged<VideoFeedTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final backSize = AppFont.sp(context, 40).clamp(34.0, 44.0);

    return Row(
      children: [
        Material(
          color: const Color(0x4DFFFFFF),
          shape: const CircleBorder(),
          child: InkWell(
            key: const Key('videos_back_button'),
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: backSize,
              height: backSize,
              child: Icon(
                Icons.chevron_left_rounded,
                color: Colors.white,
                size: AppFont.sp(context, 24).clamp(20.0, 26.0),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _FeedTabButton(
                  buttonKey: const Key('videos_tab_following'),
                  label: 'Following',
                  isSelected: selectedTab == VideoFeedTab.following,
                  onTap: () => onSelectTab(VideoFeedTab.following),
                ),
                const SizedBox(width: 14),
                _FeedTabButton(
                  buttonKey: const Key('videos_tab_for_you'),
                  label: 'For you',
                  isSelected: selectedTab == VideoFeedTab.forYou,
                  onTap: () => onSelectTab(VideoFeedTab.forYou),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          key: const Key('videos_watch_reward_pill'),
          padding: EdgeInsets.symmetric(
            horizontal: AppFont.sp(context, 11),
            vertical: AppFont.sp(context, 6),
          ),
          decoration: BoxDecoration(
            color: hasEarnedWatchReward
                ? AppColor.successTint
                : AppColor.rewardAmber,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            hasEarnedWatchReward
                ? '+$watchRewardPoints pts earned'
                : '+$watchRewardPoints pts at 30s',
            style: AppFont.caption(
              context,
              color: hasEarnedWatchReward ? AppColor.success : AppColor.ink,
              fontWeight: FontWeight.w700,
            ).copyWith(fontSize: AppFont.sp(context, 11.5)),
          ),
        ),
      ],
    );
  }
}

class _FeedTabButton extends StatelessWidget {
  const _FeedTabButton({
    required this.buttonKey,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: buttonKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppFont.body(
              context,
              color: isSelected ? Colors.white : const Color(0xB3FFFFFF),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ).copyWith(fontSize: AppFont.sp(context, 14.5)),
          ),
          const SizedBox(height: 4),
          Container(
            width: 44,
            height: 2.5,
            decoration: BoxDecoration(
              color: isSelected ? AppColor.rewardAmber : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}
