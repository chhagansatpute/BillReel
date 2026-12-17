import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/leaderboard_model.dart';

/// Ranked users card (ranks 4+), highlighted current-user card, and footer note.
class LeaderboardListSection extends StatelessWidget {
  const LeaderboardListSection({
    super.key,
    required this.entries,
    required this.currentUser,
    required this.footerNote,
  });

  final List<LeaderboardEntry> entries;
  final LeaderboardEntry currentUser;
  final String footerNote;

  @override
  Widget build(BuildContext context) {
    final avatarSize = AppFont.sp(context, 36).clamp(30.0, 40.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entries.isNotEmpty) ...[
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColor.line),
            ),
            child: Column(
              children: List.generate(entries.length, (index) {
                final entry = entries[index];
                return Column(
                  children: [
                    if (index > 0)
                      const Divider(height: 1, color: AppColor.line),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppFont.sp(context, 16),
                        vertical: AppFont.sp(context, 12),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${entry.rank}',
                              style: AppFont.body(
                                context,
                                color: AppColor.ink,
                                fontWeight: FontWeight.w700,
                              ).copyWith(fontSize: AppFont.sp(context, 14)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: avatarSize,
                            height: avatarSize,
                            decoration: const BoxDecoration(
                              color: AppColor.primaryTint,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFont.body(
                                context,
                                color: AppColor.ink,
                                fontWeight: FontWeight.w600,
                              ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            entry.formattedScore,
                            style: AppFont.body(
                              context,
                              color: AppColor.ink,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: AppFont.sp(context, 14)),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          SizedBox(height: AppFont.sp(context, 14)),
        ],
        Container(
          key: const Key('leaderboard_current_user_card'),
          padding: EdgeInsets.symmetric(
            horizontal: AppFont.sp(context, 16),
            vertical: AppFont.sp(context, 13),
          ),
          decoration: BoxDecoration(
            color: AppColor.primaryTint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColor.primary, width: 1.25),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${currentUser.rank}',
                  style: AppFont.body(
                    context,
                    color: AppColor.primary,
                    fontWeight: FontWeight.w800,
                  ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: avatarSize / 2,
                backgroundColor: AppColor.primary,
                child: Text(
                  currentUser.initial,
                  style: AppFont.caption(
                    context,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: AppFont.sp(context, 13)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  currentUser.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFont.body(
                    context,
                    color: AppColor.ink,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                currentUser.formattedScore,
                style: AppFont.body(
                  context,
                  color: AppColor.primary,
                  fontWeight: FontWeight.w800,
                ).copyWith(fontSize: AppFont.sp(context, 14.5)),
              ),
            ],
          ),
        ),
        SizedBox(height: AppFont.sp(context, 14)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            footerNote,
            textAlign: TextAlign.center,
            style: AppFont.caption(
              context,
              color: AppColor.muted,
              height: 1.4,
            ).copyWith(fontSize: AppFont.sp(context, 12)),
          ),
        ),
      ],
    );
  }
}
