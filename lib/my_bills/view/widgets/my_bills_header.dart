import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Top bar with circular back button, 'My bills' title, and 2 summary stat cards.
class MyBillsHeader extends StatelessWidget {
  const MyBillsHeader({
    super.key,
    required this.uploadedThisMonth,
    required this.maxBillsPerMonth,
    required this.pointsFromBills,
    required this.onBack,
  });

  final int uploadedThisMonth;
  final int maxBillsPerMonth;
  final int pointsFromBills;
  final VoidCallback onBack;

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
                key: const Key('my_bills_back_button'),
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
                'My bills',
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
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Uploaded this month',
                value: '$uploadedThisMonth / $maxBillsPerMonth',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Points from bills',
                value: '$pointsFromBills',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppFont.sp(context, 14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFont.caption(
              context,
              color: AppColor.muted,
            ).copyWith(fontSize: AppFont.sp(context, 12.5)),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppFont.title(
                context,
                color: AppColor.ink,
                fontWeight: FontWeight.w800,
              ).copyWith(fontSize: AppFont.sp(context, 22)),
            ),
          ),
        ],
      ),
    );
  }
}
