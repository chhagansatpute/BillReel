import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/point_reward_model.dart';
import '../viewmodel/point_reward_viewmodel.dart';
import 'widgets/reward_balance_card.dart';
import 'widgets/reward_coupon_list.dart';
import 'widgets/reward_earn_grid.dart';

/// Responsive MVVM Points & Rewards screen (standalone or embedded in Dashboard).
class PointRewardScreen extends StatefulWidget {
  const PointRewardScreen({
    super.key,
    this.viewModel,
    this.embedded = false,
    this.onBalanceChanged,
  });

  final PointRewardViewModel? viewModel;
  final bool embedded;
  final ValueChanged<int>? onBalanceChanged;

  @override
  State<PointRewardScreen> createState() => _PointRewardScreenState();
}

class _PointRewardScreenState extends State<PointRewardScreen> {
  late final PointRewardViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? PointRewardViewModel();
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

  void _handleRedeem(RewardCouponItem coupon) {
    final redeemed = _viewModel.redeemCoupon(coupon.id);
    if (redeemed) {
      widget.onBalanceChanged?.call(_viewModel.state.balancePoints);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      bottom: !widget.embedded,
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
                        onPressed: _viewModel.loadRewards,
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

          final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);
          final sectionGap = AppFont.sp(context, 20).clamp(14.0, 24.0);

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              AppFont.sp(context, 14).clamp(10.0, 20.0),
              horizontalPad,
              AppFont.sp(context, 24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RewardBalanceCard(
                  balancePoints: state.balancePoints,
                  rank: state.rank,
                  balanceCaption: state.balanceCaption,
                  onTrophyTap: _viewModel.onTrophyTap,
                ),
                SizedBox(height: sectionGap),
                RewardEarnGrid(
                  earnWays: state.earnWays,
                  onEarnWayTap: _viewModel.onEarnWayTap,
                ),
                SizedBox(height: sectionGap),
                RewardCouponList(
                  coupons: state.visibleCoupons,
                  balancePoints: state.balancePoints,
                  showAllCoupons: state.showAllCoupons,
                  hasMoreCoupons: state.coupons.length > 2,
                  onToggleSeeAll: _viewModel.toggleSeeAllCoupons,
                  onRedeemTap: _handleRedeem,
                ),
              ],
            ),
          );
        },
      ),
    );

    if (widget.embedded) {
      return ColoredBox(color: AppColor.background, child: body);
    }

    return Scaffold(
      backgroundColor: AppColor.background,
      body: body,
    );
  }
}
