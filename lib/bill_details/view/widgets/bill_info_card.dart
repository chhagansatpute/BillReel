import 'package:flutter/material.dart';

import '../../../my_bills/model/my_bills_model.dart';
import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/bill_details_model.dart';

/// Grouped bill metadata card and itemized receipt breakdown card.
class BillInfoCard extends StatelessWidget {
  const BillInfoCard({
    super.key,
    required this.bill,
    required this.detail,
  });

  final BillRecordItem bill;
  final BillDetailInfo detail;

  @override
  Widget build(BuildContext context) {
    final sectionGap = AppFont.sp(context, 14).clamp(10.0, 18.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(AppFont.sp(context, 16)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColor.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Receipt information',
                style: AppFont.heading(
                  context,
                  color: AppColor.ink,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: AppFont.sp(context, 15.5)),
              ),
              const SizedBox(height: 12),
              _DetailRow(label: 'Store name', value: detail.storeName),
              const Divider(height: 18, color: AppColor.line),
              _DetailRow(label: 'Category', value: bill.category),
              const Divider(height: 18, color: AppColor.line),
              _DetailRow(label: 'Bill date', value: bill.dateLabel),
              const Divider(height: 18, color: AppColor.line),
              _DetailRow(label: 'Payment mode', value: detail.paymentMode),
              const Divider(height: 18, color: AppColor.line),
              _DetailRow(label: 'Details', value: bill.detailLabel),
            ],
          ),
        ),
        if (detail.lineItems.isNotEmpty) ...[
          SizedBox(height: sectionGap),
          Container(
            padding: EdgeInsets.all(AppFont.sp(context, 16)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColor.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Items in this bill',
                  style: AppFont.heading(
                    context,
                    color: AppColor.ink,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: AppFont.sp(context, 15.5)),
                ),
                const SizedBox(height: 12),
                ...List.generate(detail.lineItems.length, (index) {
                  final item = detail.lineItems[index];
                  return Column(
                    children: [
                      if (index > 0)
                        const Divider(height: 18, color: AppColor.line),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: AppFont.body(
                                    context,
                                    color: AppColor.ink,
                                    fontWeight: FontWeight.w600,
                                  ).copyWith(
                                    fontSize: AppFont.sp(context, 14),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Qty: ${item.quantity}',
                                  style: AppFont.caption(
                                    context,
                                    color: AppColor.muted,
                                  ).copyWith(
                                    fontSize: AppFont.sp(context, 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            item.formattedPrice,
                            style: AppFont.body(
                              context,
                              color: AppColor.ink,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: AppFont.sp(context, 14)),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFont.caption(
              context,
              color: AppColor.muted,
            ).copyWith(fontSize: AppFont.sp(context, 13)),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFont.body(
              context,
              color: AppColor.ink,
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: AppFont.sp(context, 13.5)),
          ),
        ),
      ],
    );
  }
}
