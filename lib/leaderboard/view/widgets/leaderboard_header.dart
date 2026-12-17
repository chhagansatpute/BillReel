import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/leaderboard_model.dart';

/// Top bar with circular back button, 'Leaderboard' title, and segmented switcher.
class LeaderboardHeader extends StatelessWidget {
  const LeaderboardHeader({
    super.key,
    required this.selectedTab,
    required this.onBack,
    required this.onSelectTab,
  });

  final LeaderboardTab selectedTab;
  final VoidCallback onBack;
  final ValueChanged<LeaderboardTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final backSize = AppFont.sp(context, 42).clamp(38.0, 46.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Material(
              color: Colors.white,
              shape: const CircleBorder(
                side: BorderSide(color: AppColor.line),
              ),
              child: InkWell(
                key: const Key('leaderboard_back_button'),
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
                'Leaderboard',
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
          ],
        ),
        SizedBox(height: AppFont.sp(context, 16)),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColor.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: _TabPill(
                  pillKey: const Key('leaderboard_tab_shoppers'),
                  label: 'Top shoppers',
                  isSelected: selectedTab == LeaderboardTab.topShoppers,
                  onTap: () => onSelectTab(LeaderboardTab.topShoppers),
                ),
              ),
              Expanded(
                child: _TabPill(
                  pillKey: const Key('leaderboard_tab_reviewers'),
                  label: 'Top reviewers',
                  isSelected: selectedTab == LeaderboardTab.topReviewers,
                  onTap: () => onSelectTab(LeaderboardTab.topReviewers),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.pillKey,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Key pillKey;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColor.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: pillKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: AppFont.sp(context, 9),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppFont.caption(
                  context,
                  color: isSelected ? Colors.white : AppColor.muted,
                  fontWeight: FontWeight.w600,
                ).copyWith(fontSize: AppFont.sp(context, 13)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
