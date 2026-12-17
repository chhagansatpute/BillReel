import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/bill_upload_model.dart';

/// Card showing extracted bill fields (Amount, Bill date, Items found) and category confirmation.
class DetectedBillCard extends StatelessWidget {
  const DetectedBillCard({
    super.key,
    required this.detectedBill,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    this.onEditDetailsTap,
  });

  final DetectedBillData detectedBill;
  final List<CategoryQuota> categories;
  final String selectedCategory;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback? onEditDetailsTap;

  @override
  Widget build(BuildContext context) {
    final statusBadgeColors = _badgeColors(detectedBill.scanStatus);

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
                  'Detected from your bill',
                  style: AppFont.body(
                    context,
                    fontWeight: FontWeight.w700,
                    color: AppColor.ink,
                  ),
                ),
              ),
              Container(
                key: const Key('bill_upload_scan_status_badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusBadgeColors.background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  detectedBill.scanStatus.label,
                  style: AppFont.caption(
                    context,
                    fontWeight: FontWeight.w700,
                    color: statusBadgeColors.foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onEditDetailsTap,
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                Expanded(
                  child: _DetectedFieldColumn(
                    label: 'Amount',
                    value: detectedBill.formattedAmount,
                  ),
                ),
                Expanded(
                  child: _DetectedFieldColumn(
                    label: 'Bill date',
                    value: detectedBill.billDate,
                  ),
                ),
                Expanded(
                  child: _DetectedFieldColumn(
                    label: 'Items found',
                    value: '${detectedBill.itemsFound}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Confirm category',
            style: AppFont.caption(
              context,
              fontWeight: FontWeight.w700,
              color: AppColor.ink,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColor.line),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const Key('bill_upload_category_dropdown'),
                value: categories.any((c) => c.name == selectedCategory)
                    ? selectedCategory
                    : (categories.isNotEmpty ? categories.first.name : null),
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColor.ink,
                ),
                style: AppFont.body(
                  context,
                  fontWeight: FontWeight.w600,
                  color: AppColor.ink,
                ),
                items: categories
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat.name,
                        child: Text(
                          cat.isFull ? '${cat.name} (2/2 full)' : cat.name,
                          style: AppFont.body(
                            context,
                            color: cat.isFull ? AppColor.muted : AppColor.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: onCategoryChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ({Color background, Color foreground}) _badgeColors(BillScanStatus status) {
    switch (status) {
      case BillScanStatus.scanOk:
        return (
          background: AppColor.successTint,
          foreground: AppColor.success,
        );
      case BillScanStatus.needsReview:
        return (
          background: AppColor.amberTint,
          foreground: const Color(0xFF945D00),
        );
      case BillScanStatus.invalid:
        return (
          background: AppColor.dangerTint,
          foreground: AppColor.danger,
        );
    }
  }
}

class _DetectedFieldColumn extends StatelessWidget {
  const _DetectedFieldColumn({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFont.caption(
            context,
            color: AppColor.muted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFont.body(
            context,
            fontWeight: FontWeight.w700,
            color: AppColor.ink,
          ),
        ),
      ],
    );
  }
}
