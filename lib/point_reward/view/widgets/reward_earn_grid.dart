import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/point_reward_model.dart';

/// Responsive 3-column 'How to earn' points grid.
class RewardEarnGrid extends StatelessWidget {
  const RewardEarnGrid({
    super.key,
    required this.earnWays,
    required this.onEarnWayTap,
  });

  final List<EarnWayItem> earnWays;
  final ValueChanged<EarnWayItem> onEarnWayTap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < earnWays.length; i += 3) {
      final rowItems = <Widget>[];
      for (var col = 0; col < 3; col++) {
        final itemIndex = i + col;
        if (col > 0) {
          rowItems.add(const SizedBox(width: 10));
        }
        rowItems.add(
          Expanded(
            child: itemIndex < earnWays.length
                ? _EarnTile(
                    item: earnWays[itemIndex],
                    onTap: () => onEarnWayTap(earnWays[itemIndex]),
                  )
                : const SizedBox.shrink(),
          ),
        );
      }
      rows.add(Row(children: rowItems));
      if (i + 3 < earnWays.length) {
        rows.add(const SizedBox(height: 10));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How to earn',
          style: AppFont.heading(
            context,
            color: AppColor.ink,
            fontWeight: FontWeight.w700,
          ).copyWith(fontSize: AppFont.sp(context, 16)),
        ),
        SizedBox(height: AppFont.sp(context, 12)),
        Column(children: rows),
      ],
    );
  }
}

class _EarnTile extends StatelessWidget {
  const _EarnTile({required this.item, required this.onTap});

  final EarnWayItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = item.isHighlighted;
    return Material(
      color: isHighlighted ? AppColor.primaryTint : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('earn_tile_${item.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: AppFont.sp(context, 13),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHighlighted ? AppColor.primaryTint : AppColor.line,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.valueLabel,
                  style: AppFont.heading(
                    context,
                    color: AppColor.primary,
                    fontWeight: FontWeight.w800,
                  ).copyWith(fontSize: AppFont.sp(context, 17)),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.title,
                  maxLines: 1,
                  style: AppFont.caption(
                    context,
                    color: isHighlighted ? AppColor.primary : AppColor.muted,
                    fontWeight: isHighlighted
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ).copyWith(fontSize: AppFont.sp(context, 11.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
