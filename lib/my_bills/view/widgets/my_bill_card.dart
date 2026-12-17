import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/my_bills_model.dart';
import '../../viewmodel/my_bills_viewmodel.dart';

/// Status-styled bill card with category icon, details, status pill, and points.
class MyBillCard extends StatelessWidget {
  const MyBillCard({
    super.key,
    required this.bill,
    this.onTap,
  });

  final BillRecordItem bill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isRejected = bill.status == BillStatus.rejected;
    final isApproved = bill.status == BillStatus.approved;
    final iconBoxSize = AppFont.sp(context, 48).clamp(42.0, 54.0);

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

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('bill_card_${bill.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: EdgeInsets.all(AppFont.sp(context, 14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColor.line),
          ),
          child: Row(
            children: [
              Container(
                width: iconBoxSize,
                height: iconBoxSize,
                decoration: BoxDecoration(
                  color: isRejected
                      ? AppColor.dangerTint
                      : AppColor.primaryTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isRejected
                      ? Icons.receipt_outlined
                      : Icons.receipt_long_outlined,
                  color: isRejected ? AppColor.danger : AppColor.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.body(
                        context,
                        color: AppColor.ink,
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: AppFont.sp(context, 15)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      bill.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.caption(
                        context,
                        color: AppColor.muted,
                      ).copyWith(fontSize: AppFont.sp(context, 12)),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        bill.statusLabel,
                        style: AppFont.caption(
                          context,
                          color: badgeFg,
                          fontWeight: FontWeight.w600,
                        ).copyWith(fontSize: AppFont.sp(context, 11.5)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppFont.sp(context, 12),
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isApproved ? AppColor.rewardAmber : AppColor.line,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  bill.pointsPillLabel,
                  style: AppFont.caption(
                    context,
                    color: isApproved ? AppColor.ink : AppColor.muted,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom fraud warning notice displayed below the bills list.
class FraudWarningBanner extends StatelessWidget {
  const FraudWarningBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColor.dangerTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColor.danger,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Fake or edited bills lead to rejection and account block.',
              style: AppFont.caption(
                context,
                color: AppColor.danger,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ).copyWith(fontSize: AppFont.sp(context, 12.5)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a validated bottom sheet to upload a new bill or resubmit a rejected one.
Future<void> showBillActionSheet(
  BuildContext context,
  MyBillsViewModel viewModel, {
  BillRecordItem? rejectedBill,
}) async {
  viewModel.clearFormError();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BillActionSheet(
      viewModel: viewModel,
      rejectedBill: rejectedBill,
    ),
  );
}

class _BillActionSheet extends StatefulWidget {
  const _BillActionSheet({
    required this.viewModel,
    this.rejectedBill,
  });

  final MyBillsViewModel viewModel;
  final BillRecordItem? rejectedBill;

  @override
  State<_BillActionSheet> createState() => _BillActionSheetState();
}

class _BillActionSheetState extends State<_BillActionSheet> {
  late final TextEditingController _categoryController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _categoryController = TextEditingController(
      text: widget.rejectedBill?.category ?? '',
    );
    _amountController = TextEditingController(
      text: widget.rejectedBill != null ? '${widget.rejectedBill!.amount}' : '',
    );
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final rejected = widget.rejectedBill;
    final ok = rejected != null
        ? widget.viewModel.resubmitRejectedBill(
            billId: rejected.id,
            category: _categoryController.text,
            amountText: _amountController.text,
          )
        : widget.viewModel.uploadNewBill(
            category: _categoryController.text,
            amountText: _amountController.text,
          );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResubmit = widget.rejectedBill != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final error = widget.viewModel.state.formErrorMessage;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              (bottomInset > 0 ? bottomInset : safeBottom) + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColor.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isResubmit ? 'Resubmit rejected bill' : 'Upload new bill',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('bill_sheet_category_field'),
                    controller: _categoryController,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => widget.viewModel.clearFormError(),
                    decoration: InputDecoration(
                      labelText: 'Category',
                      hintText: 'e.g. Grocery, Beauty',
                      filled: true,
                      fillColor: AppColor.background,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColor.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColor.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('bill_sheet_amount_field'),
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => widget.viewModel.clearFormError(),
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Bill amount (₹)',
                      prefixText: '₹ ',
                      filled: true,
                      fillColor: AppColor.background,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColor.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColor.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.dangerTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        error,
                        style: AppFont.caption(
                          context,
                          color: AppColor.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: AppFont.sp(context, 48).clamp(44.0, 54.0),
                    child: FilledButton(
                      key: const Key('bill_sheet_submit_button'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        isResubmit ? 'Resubmit bill' : 'Submit bill',
                        style: AppFont.body(
                          context,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
