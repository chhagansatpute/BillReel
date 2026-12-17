import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/bill_upload_model.dart';
import '../viewmodel/bill_upload_viewmodel.dart';
import 'widgets/bill_scanner_card.dart';
import 'widgets/detected_bill_card.dart';
import 'widgets/monthly_quota_card.dart';

/// Responsive MVVM screen for scanning, verifying, and uploading bills in BillReel.
class BillUploadScreen extends StatefulWidget {
  const BillUploadScreen({
    super.key,
    this.viewModel,
    this.initialQuotaUsed,
  });

  final BillUploadViewModel? viewModel;
  final int? initialQuotaUsed;

  @override
  State<BillUploadScreen> createState() => _BillUploadScreenState();
}

class _BillUploadScreenState extends State<BillUploadScreen> {
  late final BillUploadViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ??
        BillUploadViewModel(initialQuotaUsed: widget.initialQuotaUsed);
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
    final msg = _viewModel.state.statusMessage;
    if (msg == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: AppFont.caption(context, color: Colors.white),
          ),
          backgroundColor: AppColor.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    _viewModel.clearStatusMessage();
  }

  Future<void> _handleSubmit() async {
    final result = await _viewModel.submitBill();
    if (!mounted || result == null) return;
    Navigator.of(context).pop(result);
  }

  Future<void> _showEditDetectedDialog(BillUploadUiState state) async {
    final amountController = TextEditingController(
      text: '${state.detectedBill.amount}',
    );
    final dateController = TextEditingController(
      text: state.detectedBill.billDate,
    );
    final itemsController = TextEditingController(
      text: '${state.detectedBill.itemsFound}',
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Edit detected bill details',
          style: AppFont.heading(dialogContext),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('bill_upload_edit_amount_field'),
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('bill_upload_edit_date_field'),
              controller: dateController,
              decoration: const InputDecoration(labelText: 'Bill date'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('bill_upload_edit_items_field'),
              controller: itemsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Items found'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('bill_upload_edit_save_button'),
            onPressed: () {
              final parsedAmount = int.tryParse(amountController.text.trim());
              final parsedItems = int.tryParse(itemsController.text.trim());
              _viewModel.updateDetectedDetails(
                amount: parsedAmount ?? 0,
                billDate: dateController.text.trim(),
                itemsFound: parsedItems ?? 0,
              );
              Navigator.of(dialogContext).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    amountController.dispose();
    dateController.dispose();
    itemsController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            if (state.isLoading && state.categories.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColor.primary),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding =
                    (constraints.maxWidth * 0.05).clamp(14.0, 22.0);
                final isCompactHeight = constraints.maxHeight < 640;

                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        isCompactHeight ? 8 : 12,
                        horizontalPadding,
                        8,
                      ),
                      child: _BillUploadHeader(
                        title: state.headerTitle,
                        appName: state.appName,
                        onBackTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          4,
                          horizontalPadding,
                          16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MonthlyQuotaCard(
                              quotaUsageLabel: state.quotaUsageLabel,
                              progress: state.quotaProgress,
                              resetNote: state.quotaResetNote,
                            ),
                            const SizedBox(height: 12),
                            _CategoryQuotaChipsRow(
                              categories: state.categories,
                              selectedCategory: state.selectedCategory,
                              onSelectCategory: _viewModel.selectCategory,
                            ),
                            const SizedBox(height: 14),
                            BillScannerCard(
                              detectedBill: state.detectedBill,
                              isLiveScanActive: state.isLiveScanActive,
                              isPickingImage: state.isPickingImage,
                              isQuotaFull: state.isQuotaFull,
                              compact: isCompactHeight,
                              onGalleryTap: _viewModel.pickBillFromGallery,
                              onCameraShutterTap:
                                  _viewModel.captureBillFromCamera,
                              onLiveScanTap: _viewModel.toggleLiveScan,
                              onRemovePhotoTap: _viewModel.removePickedPhoto,
                            ),
                            const SizedBox(height: 14),
                            DetectedBillCard(
                              detectedBill: state.detectedBill,
                              categories: state.categories,
                              selectedCategory: state.selectedCategory,
                              onCategoryChanged: (val) {
                                if (val != null) {
                                  _viewModel.selectCategory(val);
                                }
                              },
                              onEditDetailsTap: () =>
                                  _showEditDetectedDialog(state),
                            ),
                            if (state.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                key: const Key('bill_upload_error_banner'),
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.dangerTint,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColor.danger.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      size: 18,
                                      color: AppColor.danger,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        state.errorMessage!,
                                        style: AppFont.caption(
                                          context,
                                          color: AppColor.danger,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        isCompactHeight ? 12 : 18,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: isCompactHeight ? 48 : 54,
                        child: ElevatedButton(
                          key: const Key('bill_upload_submit_button'),
                          onPressed: (state.isSubmitting || state.isQuotaFull)
                              ? null
                              : _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColor.line,
                            disabledForegroundColor: AppColor.muted,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: state.isQuotaFull
                              ? Text(
                                  'Monthly limit reached (10/10)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFont.body(
                                    context,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.muted,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Submit bill',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFont.body(
                                          context,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.rewardAmber,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '+${state.rewardPoints} pts',
                                        style: AppFont.caption(
                                          context,
                                          fontWeight: FontWeight.w800,
                                          color: AppColor.ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _BillUploadHeader extends StatelessWidget {
  const _BillUploadHeader({
    required this.title,
    required this.appName,
    required this.onBackTap,
  });

  final String title;
  final String appName;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          key: const Key('bill_upload_back_button'),
          onTap: onBackTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.line),
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: AppColor.ink,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppFont.title(
              context,
              fontWeight: FontWeight.w800,
              color: AppColor.ink,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColor.primaryTint,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            appName,
            style: AppFont.caption(
              context,
              fontWeight: FontWeight.w700,
              color: AppColor.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryQuotaChipsRow extends StatelessWidget {
  const _CategoryQuotaChipsRow({
    required this.categories,
    required this.selectedCategory,
    required this.onSelectCategory,
  });

  final List<CategoryQuota> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < categories.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _CategoryChip(
              key: Key('bill_upload_category_chip_${categories[i].name}'),
              category: categories[i],
              isSelected: categories[i].name == selectedCategory,
              onTap: () => onSelectCategory(categories[i].name),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CategoryQuota category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFull = category.isFull;
    final backgroundColor = isFull
        ? const Color(0xFFE6E4EF)
        : (isSelected ? AppColor.primary : Colors.white);
    final textColor = isFull
        ? AppColor.muted
        : (isSelected ? Colors.white : AppColor.ink);
    final borderColor =
        isSelected && !isFull ? AppColor.primary : AppColor.line;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          category.chipLabel,
          style: AppFont.caption(
            context,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
