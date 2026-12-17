import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Displays monthly bill quota usage, progress bar, and reset cadence.
class MonthlyQuotaCard extends StatelessWidget {
  const MonthlyQuotaCard({
    super.key,
    required this.quotaUsageLabel,
    required this.progress,
    required this.resetNote,
  });

  final String quotaUsageLabel;
  final double progress;
  final String resetNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly quota',
                  style: AppFont.body(
                    context,
                    fontWeight: FontWeight.w700,
                    color: AppColor.ink,
                  ),
                ),
              ),
              Text(
                quotaUsageLabel,
                key: const Key('bill_upload_quota_label'),
                style: AppFont.body(
                  context,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColor.primaryTint,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColor.primary),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            resetNote,
            style: AppFont.caption(
              context,
              color: AppColor.muted,
            ),
          ),
        ],
      ),
    );
  }
}
