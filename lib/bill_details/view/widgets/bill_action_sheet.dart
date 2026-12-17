import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../viewmodel/bill_details_viewmodel.dart';

/// Opens a validated bottom sheet to resubmit a rejected bill.
Future<void> showBillResubmitSheet(
  BuildContext context,
  BillDetailsViewModel viewModel,
) async {
  viewModel.clearFormError();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ResubmitSheet(viewModel: viewModel),
  );
}

/// Opens a validated bottom sheet to report an issue on a bill.
Future<void> showReportIssueSheet(
  BuildContext context,
  BillDetailsViewModel viewModel,
) async {
  viewModel.clearFormError();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReportIssueSheet(viewModel: viewModel),
  );
}

class _ResubmitSheet extends StatefulWidget {
  const _ResubmitSheet({required this.viewModel});

  final BillDetailsViewModel viewModel;

  @override
  State<_ResubmitSheet> createState() => _ResubmitSheetState();
}

class _ResubmitSheetState extends State<_ResubmitSheet> {
  late final TextEditingController _categoryController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    final bill = widget.viewModel.state.bill;
    _categoryController = TextEditingController(text: bill.category);
    _amountController = TextEditingController(text: '${bill.amount}');
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = widget.viewModel.resubmitBill(
      category: _categoryController.text,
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
                    'Resubmit bill',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('details_resubmit_category_field'),
                    controller: _categoryController,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => widget.viewModel.clearFormError(),
                    decoration: InputDecoration(
                      labelText: 'Category',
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
                    key: const Key('details_resubmit_amount_field'),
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
                    _ErrorBanner(message: error),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: AppFont.sp(context, 48).clamp(44.0, 54.0),
                    child: FilledButton(
                      key: const Key('details_resubmit_submit_button'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Resubmit bill',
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

class _ReportIssueSheet extends StatefulWidget {
  const _ReportIssueSheet({required this.viewModel});

  final BillDetailsViewModel viewModel;

  @override
  State<_ReportIssueSheet> createState() => _ReportIssueSheetState();
}

class _ReportIssueSheetState extends State<_ReportIssueSheet> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = widget.viewModel.submitIssueReport(_noteController.text);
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
                    'Report an issue',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('details_issue_note_field'),
                    controller: _noteController,
                    maxLines: 3,
                    onChanged: (_) => widget.viewModel.clearFormError(),
                    decoration: InputDecoration(
                      hintText: 'Describe the issue with this bill...',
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
                    _ErrorBanner(message: error),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: AppFont.sp(context, 48).clamp(44.0, 54.0),
                    child: FilledButton(
                      key: const Key('details_issue_submit_button'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Submit report',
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.dangerTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: AppFont.caption(
          context,
          color: AppColor.danger,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
