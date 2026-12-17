import 'package:flutter/material.dart';

import '../../bill_details/view/bill_details_screen.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/my_bills_model.dart';
import '../viewmodel/my_bills_viewmodel.dart';
import 'widgets/my_bill_card.dart';
import 'widgets/my_bills_filter_bar.dart';
import 'widgets/my_bills_header.dart';

/// Responsive MVVM My Bills screen backed by validated demo JSON.
class MyBillsScreen extends StatefulWidget {
  const MyBillsScreen({super.key, this.viewModel, this.billDetailsBuilder});

  final MyBillsViewModel? viewModel;
  final Widget Function(BillRecordItem bill)? billDetailsBuilder;

  @override
  State<MyBillsScreen> createState() => _MyBillsScreenState();
}

class _MyBillsScreenState extends State<MyBillsScreen> {
  late final MyBillsViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? MyBillsViewModel();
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

  Future<void> _openBillDetails(BillRecordItem bill) async {
    final updatedBill = await Navigator.of(context).push<BillRecordItem>(
      MaterialPageRoute(
        builder: (_) =>
            widget.billDetailsBuilder?.call(bill) ??
            BillDetailsScreen(bill: bill),
      ),
    );
    if (updatedBill != null && mounted) {
      _viewModel.applyUpdatedBill(updatedBill);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      bottomNavigationBar: _MyBillsBottomBar(
        onBackToTab: () => Navigator.of(context).maybePop(),
        onAddBillTap: () => showBillActionSheet(context, _viewModel),
      ),
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);
            final sectionGap = AppFont.sp(context, 14).clamp(10.0, 18.0);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                AppFont.sp(context, 14).clamp(10.0, 20.0),
                horizontalPad,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MyBillsHeader(
                    uploadedThisMonth: state.uploadedThisMonth,
                    maxBillsPerMonth: state.maxBillsPerMonth,
                    pointsFromBills: state.pointsFromBills,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  SizedBox(height: sectionGap),
                  MyBillsFilterBar(
                    selectedFilter: state.selectedFilter,
                    onSelectFilter: _viewModel.selectFilter,
                  ),
                  SizedBox(height: sectionGap),
                  Expanded(child: _buildBody(context, state)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, MyBillsUiState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.primary),
      );
    }

    if (state.errorMessage != null) {
      return Center(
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
                onPressed: _viewModel.loadBills,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColor.primary,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = state.filteredBills;

    return ListView(
      padding: EdgeInsets.only(bottom: AppFont.sp(context, 24)),
      children: [
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(22),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColor.line),
            ),
            child: Center(
              child: Text(
                'No bills in this category.',
                style: AppFont.body(context, color: AppColor.muted),
              ),
            ),
          )
        else
          ...filtered.map(
            (bill) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MyBillCard(
                bill: bill,
                onTap: () => _openBillDetails(bill),
              ),
            ),
          ),
        const SizedBox(height: 4),
        const FraudWarningBanner(),
      ],
    );
  }
}

class _MyBillsBottomBar extends StatelessWidget {
  const _MyBillsBottomBar({
    required this.onBackToTab,
    required this.onAddBillTap,
  });

  final VoidCallback onBackToTab;
  final VoidCallback onAddBillTap;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final fabSize = AppFont.sp(context, 50).clamp(44.0, 54.0);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColor.line)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D14142B),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(8, 6, 8, safeBottom + 6),
      child: Row(
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            isSelected: false,
            onTap: onBackToTab,
          ),
          _NavItem(
            icon: Icons.local_offer_outlined,
            label: 'Offers',
            isSelected: false,
            onTap: onBackToTab,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Transform.translate(
              offset: const Offset(0, -10),
              child: Material(
                color: AppColor.primary,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: const Color(0x4D5B3DF5),
                child: InkWell(
                  key: const Key('my_bills_add_fab'),
                  onTap: onAddBillTap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: fabSize,
                    height: fabSize,
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _NavItem(
            icon: Icons.card_giftcard_outlined,
            label: 'Rewards',
            isSelected: false,
            onTap: onBackToTab,
          ),
          _NavItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            isSelected: true,
            onTap: onBackToTab,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColor.primary : AppColor.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppFont.caption(
                    context,
                    color: color,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ).copyWith(fontSize: AppFont.sp(context, 11)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
