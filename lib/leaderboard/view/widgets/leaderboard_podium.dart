import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/leaderboard_model.dart';

/// Top-3 podium display ordering rank 2 (left), rank 1 (center), rank 3 (right).
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({super.key, required this.topThree});

  final List<LeaderboardEntry> topThree;

  @override
  Widget build(BuildContext context) {
    if (topThree.isEmpty) {
      return const SizedBox.shrink();
    }

    final first = topThree.isNotEmpty ? topThree[0] : null;
    final second = topThree.length > 1 ? topThree[1] : null;
    final third = topThree.length > 2 ? topThree[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: second != null
              ? _PodiumColumn(
                  entry: second,
                  podiumHeight: AppFont.sp(context, 78).clamp(66.0, 90.0),
                  avatarRadius: AppFont.sp(context, 22).clamp(18.0, 25.0),
                  isFirstPlace: false,
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: first != null
              ? _PodiumColumn(
                  entry: first,
                  podiumHeight: AppFont.sp(context, 108).clamp(92.0, 124.0),
                  avatarRadius: AppFont.sp(context, 27).clamp(22.0, 31.0),
                  isFirstPlace: true,
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: third != null
              ? _PodiumColumn(
                  entry: third,
                  podiumHeight: AppFont.sp(context, 64).clamp(54.0, 74.0),
                  avatarRadius: AppFont.sp(context, 21).clamp(17.0, 24.0),
                  isFirstPlace: false,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.podiumHeight,
    required this.avatarRadius,
    required this.isFirstPlace,
  });

  final LeaderboardEntry entry;
  final double podiumHeight;
  final double avatarRadius;
  final bool isFirstPlace;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: avatarRadius,
          backgroundColor: isFirstPlace
              ? AppColor.rewardAmber
              : AppColor.primaryTint,
          child: Text(
            entry.initial,
            style: AppFont.heading(
              context,
              color: isFirstPlace ? AppColor.ink : AppColor.primary,
              fontWeight: FontWeight.w800,
            ).copyWith(fontSize: AppFont.sp(context, isFirstPlace ? 18 : 15)),
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            entry.name,
            maxLines: 1,
            style: AppFont.caption(
              context,
              color: AppColor.ink,
              fontWeight: FontWeight.w700,
            ).copyWith(fontSize: AppFont.sp(context, 12.5)),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: podiumHeight,
          decoration: BoxDecoration(
            color: isFirstPlace ? AppColor.primary : AppColor.line,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${entry.rank}',
                style: AppFont.title(
                  context,
                  color: isFirstPlace ? Colors.white : AppColor.ink,
                  fontWeight: FontWeight.w800,
                ).copyWith(fontSize: AppFont.sp(context, 20)),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  entry.formattedScore,
                  style: AppFont.caption(
                    context,
                    color: isFirstPlace ? Colors.white : AppColor.muted,
                    fontWeight: FontWeight.w500,
                  ).copyWith(fontSize: AppFont.sp(context, 12)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
