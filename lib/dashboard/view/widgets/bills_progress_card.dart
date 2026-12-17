import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../viewmodel/dashboard_viewmodel.dart';

/// Monthly bill progress card with linear indicator and Upload action.
class BillsProgressCard extends StatelessWidget {
  const BillsProgressCard({
    super.key,
    required this.title,
    required this.billsUploaded,
    required this.maxBills,
    required this.progress,
    required this.uploadLabel,
    required this.onUploadTap,
  });

  final String title;
  final int billsUploaded;
  final int maxBills;
  final double progress;
  final String uploadLabel;
  final VoidCallback onUploadTap;

  @override
  Widget build(BuildContext context) {
    final isLimitReached = billsUploaded >= maxBills;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppFont.sp(context, 14),
        vertical: AppFont.sp(context, 12),
      ),
      decoration: BoxDecoration(
        color: isLimitReached ? AppColor.dangerTint : AppColor.primaryTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            style: AppFont.caption(
                              context,
                              color: AppColor.ink,
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: AppFont.sp(context, 13)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$billsUploaded / $maxBills',
                          style: AppFont.caption(
                            context,
                            color: isLimitReached
                                ? AppColor.danger
                                : AppColor.primary,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: AppFont.sp(context, 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: Colors.white,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isLimitReached ? AppColor.danger : AppColor.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLimitReached) ...[
                const SizedBox(width: 12),
                SizedBox(
                  height: AppFont.sp(context, 36).clamp(34.0, 42.0),
                  child: FilledButton(
                    key: const Key('dashboard_upload_button'),
                    onPressed: onUploadTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppFont.sp(context, 16),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      uploadLabel,
                      style: AppFont.caption(
                        context,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: AppFont.sp(context, 13)),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (isLimitReached) ...[
            const SizedBox(height: 10),
            Row(
              key: const Key('dashboard_bill_limit_error'),
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: AppColor.danger,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Monthly limit of $maxBills bills reached. Cannot upload more bills.',
                    style: AppFont.caption(
                      context,
                      color: AppColor.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens a validated modal bottom sheet to log/upload a monthly bill.
Future<void> showUploadBillSheet(
  BuildContext context,
  DashboardViewModel viewModel,
) async {
  viewModel.clearBillUploadError();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _UploadBillSheet(viewModel: viewModel),
  );
}

class _UploadBillSheet extends StatefulWidget {
  const _UploadBillSheet({required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  State<_UploadBillSheet> createState() => _UploadBillSheetState();
}

class _UploadBillSheetState extends State<_UploadBillSheet> {
  final _storeController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _storeController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = widget.viewModel.submitBillUpload(
      storeName: _storeController.text,
      amountText: _amountController.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        final error = state.billUploadError;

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
                    'Upload a bill (${state.billsUploaded}/${state.maxBillsPerMonth})',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add your receipt details to earn +20 pts.',
                    style: AppFont.body(context, color: AppColor.muted),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('upload_bill_store_field'),
                    controller: _storeController,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => widget.viewModel.clearBillUploadError(),
                    decoration: InputDecoration(
                      labelText: 'Store name',
                      hintText: 'e.g. Reliance Fresh',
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
                    key: const Key('upload_bill_amount_field'),
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => widget.viewModel.clearBillUploadError(),
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Bill amount (₹)',
                      hintText: 'e.g. 1240',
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
                      key: const Key('upload_bill_submit_button'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Submit bill',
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
