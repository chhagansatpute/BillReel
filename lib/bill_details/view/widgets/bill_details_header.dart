import 'package:flutter/material.dart';

import '../../../my_bills/model/my_bills_model.dart';
import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/bill_details_model.dart';

/// Top bar, Hero bill summary card, and status review banner.
class BillDetailsHeader extends StatelessWidget {
  const BillDetailsHeader({
    super.key,
    required this.bill,
    required this.detail,
    required this.onBack,
  });

  final BillRecordItem bill;
  final BillDetailInfo detail;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final backSize = AppFont.sp(context, 42).clamp(38.0, 46.0);
    final iconBoxSize = AppFont.sp(context, 48).clamp(42.0, 54.0);
    final isRejected = bill.status == BillStatus.rejected;
    final isApproved = bill.status == BillStatus.approved;

    final badgeBg = switch (bill.status) {
      BillStatus.approved => AppColor.successTint,
      BillStatus.pending => AppColor.amberTint,
      BillStatus.rejected => AppColor.dangerTint,
    };
    final badgeFg = switch (bill.status) {
      BillStatus.approved => AppColor.success,
      BillStatus.pending => const Color(0xFF8C5300),
      BillStatus.rejected => AppColor.danger,
    };
    final statusIcon = switch (bill.status) {
      BillStatus.approved => Icons.check_circle_outline_rounded,
      BillStatus.pending => Icons.schedule_rounded,
      BillStatus.rejected => Icons.error_outline_rounded,
    };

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
                key: const Key('bill_details_back_button'),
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
                'Bills details',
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                bill.statusLabel,
                style: AppFont.caption(
                  context,
                  color: badgeFg,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: AppFont.sp(context, 12)),
              ),
            ),
          ],
        ),
        SizedBox(height: AppFont.sp(context, 16)),
        Container(
          padding: EdgeInsets.all(AppFont.sp(context, 16)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColor.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: iconBoxSize,
                    height: iconBoxSize,
                    decoration: BoxDecoration(
                      color: isRejected
                          ? AppColor.dangerTint
                          : AppColor.primaryTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isRejected
                          ? Icons.receipt_outlined
                          : Icons.receipt_long_outlined,
                      color: isRejected ? AppColor.danger : AppColor.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detail.storeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.heading(
                            context,
                            color: AppColor.ink,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: AppFont.sp(context, 16)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${bill.category} · ${detail.billNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.caption(
                            context,
                            color: AppColor.muted,
                          ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppFont.sp(context, 16)),
              const Divider(height: 1, color: AppColor.line),
              SizedBox(height: AppFont.sp(context, 14)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total bill amount',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.caption(
                            context,
                            color: AppColor.muted,
                          ).copyWith(fontSize: AppFont.sp(context, 12)),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            bill.formattedAmount,
                            style: AppFont.display(
                              context,
                              color: AppColor.ink,
                              fontWeight: FontWeight.w800,
                            ).copyWith(fontSize: AppFont.sp(context, 26)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppFont.sp(context, 14),
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isApproved ? AppColor.rewardAmber : AppColor.line,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      bill.points > 0 ? '+${bill.points} pts' : '0 pts',
                      style: AppFont.caption(
                        context,
                        color: isApproved ? AppColor.ink : AppColor.muted,
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: AppFont.sp(context, 13)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: AppFont.sp(context, 14)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(statusIcon, size: 18, color: badgeFg),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  detail.reviewNote,
                  style: AppFont.caption(
                    context,
                    color: badgeFg,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
