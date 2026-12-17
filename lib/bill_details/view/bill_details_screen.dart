import 'package:flutter/material.dart';

import '../../my_bills/model/my_bills_model.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/bill_details_model.dart';
import '../viewmodel/bill_details_viewmodel.dart';
import 'widgets/bill_action_sheet.dart';
import 'widgets/bill_details_header.dart';
import 'widgets/bill_info_card.dart';

/// Responsive MVVM Bills Details screen opened when tapping a bill in [MyBillsScreen].
class BillDetailsScreen extends StatefulWidget {
  const BillDetailsScreen({
    super.key,
    required this.bill,
    this.viewModel,
  });

  final BillRecordItem bill;
  final BillDetailsViewModel? viewModel;

  @override
  State<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends State<BillDetailsScreen> {
  late final BillDetailsViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? BillDetailsViewModel(bill: widget.bill);
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    final message = _viewModel.state.statusMessage;
    if (message == null || !mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppFont.caption(
              context,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppColor.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    _viewModel.clearStatusMessage();
  }

  void _popWithResult() {
    final state = _viewModel.state;
    Navigator.of(context).pop(state.hasResubmitted ? state.bill : null);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _popWithResult();
        }
      },
      child: Scaffold(
        backgroundColor: AppColor.background,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final state = _viewModel.state;
              if (state.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColor.primary),
                );
              }

              if (state.errorMessage != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColor.dangerTint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                            style: AppFont.body(
                              context,
                              color: AppColor.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _viewModel.loadDetails,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColor.primary,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final detail =
                  state.detail ?? BillDetailInfo.fallbackFor(state.bill);
              final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);
              final sectionGap = AppFont.sp(context, 14).clamp(10.0, 18.0);
              final buttonHeight = AppFont.sp(context, 50).clamp(46.0, 56.0);
              final isRejected = state.bill.status == BillStatus.rejected;

              return CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        AppFont.sp(context, 14).clamp(10.0, 20.0),
                        horizontalPad,
                        AppFont.sp(context, 20).clamp(14.0, 28.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BillDetailsHeader(
                            bill: state.bill,
                            detail: detail,
                            onBack: _popWithResult,
                          ),
                          SizedBox(height: sectionGap),
                          BillInfoCard(bill: state.bill, detail: detail),
                          const Spacer(),
                          SizedBox(height: AppFont.sp(context, 20)),
                          SizedBox(
                            width: double.infinity,
                            height: buttonHeight,
                            child: isRejected
                                ? FilledButton(
                                    key: const Key('details_resubmit_button'),
                                    onPressed: () => showBillResubmitSheet(
                                      context,
                                      _viewModel,
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColor.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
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
                                  )
                                : OutlinedButton(
                                    key: const Key(
                                      'details_report_issue_button',
                                    ),
                                    onPressed: () => showReportIssueSheet(
                                      context,
                                      _viewModel,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColor.primary,
                                      side: const BorderSide(
                                        color: AppColor.primary,
                                        width: 1.2,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Report an issue',
                                      style: AppFont.body(
                                        context,
                                        color: AppColor.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
