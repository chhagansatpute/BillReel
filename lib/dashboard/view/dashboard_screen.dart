import 'package:flutter/material.dart';

import '../../bill_upload/model/bill_upload_model.dart';
import '../../bill_upload/view/bill_upload_screen.dart';
import '../../notification_screen/view/notification_screen.dart';
import '../../point_reward/view/point_reward_screen.dart';
import '../../point_reward/viewmodel/point_reward_viewmodel.dart';
import '../../profile_screen/view/profile_screen.dart';
import '../../profile_screen/viewmodel/profile_viewmodel.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../../videos_screen/view/videos_screen.dart';
import '../model/dashboard_model.dart';
import '../viewmodel/dashboard_viewmodel.dart';
import 'widgets/bills_progress_card.dart';
import 'widgets/dashboard_category_bar.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/featured_reel_card.dart';
import 'widgets/offer_banner_card.dart';
import 'widgets/reel_grid_section.dart';

/// Responsive MVVM Dashboard screen matching the BillReel home design.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.viewModel,
    this.rewardViewModel,
  });

  final DashboardViewModel? viewModel;
  final PointRewardViewModel? rewardViewModel;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardViewModel _viewModel;
  late final ProfileViewModel _profileViewModel;
  late final PointRewardViewModel _rewardViewModel;
  late final bool _ownsViewModel;
  late final bool _ownsRewardViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _ownsRewardViewModel = widget.rewardViewModel == null;
    _viewModel = widget.viewModel ?? DashboardViewModel();
    _profileViewModel = ProfileViewModel();
    _rewardViewModel = widget.rewardViewModel ?? PointRewardViewModel();
    _syncMetrics();
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _profileViewModel.dispose();
    if (_ownsRewardViewModel) {
      _rewardViewModel.dispose();
    }
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _syncMetrics() {
    final s = _viewModel.state;
    _profileViewModel.syncDashboardMetrics(
      billsUploaded: s.billsUploaded,
      maxBills: s.maxBillsPerMonth,
      points: s.points,
    );
    _rewardViewModel.syncBalance(s.points);
  }

  void _onStateChanged() {
    _syncMetrics();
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

  Future<void> _openNotifications() async {
    final unreadCount = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => const NotificationScreen()),
    );
    if (unreadCount != null && mounted) {
      _viewModel.setUnreadNotifications(unreadCount > 0);
      _profileViewModel.setUnreadNotifications(unreadCount);
    }
  }

  Future<void> _openMiniReel(ReelVideoItem reel) async {
    final urlError = _viewModel.validateVideoUrl(reel.videoUrl);
    if (urlError != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(urlError),
            backgroundColor: AppColor.danger,
          ),
        );
      return;
    }

    final earnedPoints = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => VideosScreen(initialReelId: reel.id),
      ),
    );
    if (earnedPoints != null && earnedPoints > 0 && mounted) {
      _viewModel.setPoints(_viewModel.state.points + earnedPoints);
    }
  }

  Future<void> _openBillUploadScreen() async {
    if (!_viewModel.state.canUploadMoreBills) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Monthly limit of ${_viewModel.state.maxBillsPerMonth} bills reached. Cannot upload more bills.',
              style: AppFont.caption(context, color: Colors.white),
            ),
            backgroundColor: AppColor.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final result = await Navigator.of(context).push<BillUploadResult>(
      MaterialPageRoute(
        builder: (_) => BillUploadScreen(
          initialQuotaUsed: _viewModel.state.billsUploaded,
        ),
      ),
    );
    if (result != null && mounted) {
      _viewModel.submitBillUpload(
        storeName: result.storeName,
        amountText: '${result.amount}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _viewModel.screenData;

    return Scaffold(
      backgroundColor: AppColor.background,
      bottomNavigationBar: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return _DashboardBottomBar(
            selectedTab: _viewModel.state.selectedTab,
            isUploadLimitReached: !_viewModel.state.canUploadMoreBills,
            onSelectTab: _viewModel.selectTab,
            onCenterUploadTap: _openBillUploadScreen,
          );
        },
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final state = _viewModel.state;
          if (state.selectedTab == DashboardTab.profile) {
            return ProfileScreen(
              viewModel: _profileViewModel,
              embedded: true,
              onUnreadNotificationsChanged: (unreadCount) {
                _viewModel.setUnreadNotifications(unreadCount > 0);
              },
            );
          }

          if (state.selectedTab == DashboardTab.rewards) {
            return PointRewardScreen(
              viewModel: _rewardViewModel,
              embedded: true,
              onBalanceChanged: _viewModel.setPoints,
            );
          }

          final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);
          final sectionGap = AppFont.sp(context, 14).clamp(10.0, 18.0);

          return SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                AppFont.sp(context, 10),
                horizontalPad,
                AppFont.sp(context, 24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardHeader(
                    brandName: data.brandName,
                    points: state.points,
                    hasUnreadNotifications: state.hasUnreadNotifications,
                    onNotificationTap: _openNotifications,
                  ),
                  SizedBox(height: sectionGap),
                  if (state.selectedTab == DashboardTab.home) ...[
                    DashboardCategoryBar(
                      categories: data.categories,
                      selectedCategory: state.selectedCategory,
                      onSelectCategory: _viewModel.selectCategory,
                    ),
                    SizedBox(height: sectionGap),
                    BillsProgressCard(
                      title: data.billsTitle,
                      billsUploaded: state.billsUploaded,
                      maxBills: state.maxBillsPerMonth,
                      progress: state.billsProgress,
                      uploadLabel: data.uploadLabel,
                      onUploadTap: _openBillUploadScreen,
                    ),
                    SizedBox(height: sectionGap),
                    FeaturedReelCard(
                      reel: state.featuredReel,
                      isPlaying: state.isFeaturedPlaying,
                      onTogglePlay: _viewModel.toggleFeaturedPlay,
                      onToggleLike: _viewModel.toggleFeaturedLike,
                      onShare: _viewModel.shareFeaturedReel,
                      onWatchRewardEarned: () => _viewModel.claimWatchReward(
                        state.featuredReel.id,
                        state.featuredReel.rewardPoints,
                      ),
                    ),
                    SizedBox(height: sectionGap),
                    OfferBannerCard(
                      offer: state.offer,
                      onClaim: _viewModel.claimOffer,
                    ),
                    SizedBox(height: sectionGap),
                    ReelGridSection(
                      reels: _viewModel.filteredGridReels,
                      onSelectReel: _openMiniReel,
                    ),
                  ] else
                    _SecondaryTabCard(
                      tab: state.selectedTab,
                      points: state.points,
                      billsUploaded: state.billsUploaded,
                      maxBills: state.maxBillsPerMonth,
                      offer: state.offer,
                      onClaimOffer: _viewModel.claimOffer,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SecondaryTabCard extends StatelessWidget {
  const _SecondaryTabCard({
    required this.tab,
    required this.points,
    required this.billsUploaded,
    required this.maxBills,
    required this.offer,
    required this.onClaimOffer,
  });

  final DashboardTab tab;
  final int points;
  final int billsUploaded;
  final int maxBills;
  final OfferItem offer;
  final VoidCallback onClaimOffer;

  @override
  Widget build(BuildContext context) {
    if (tab == DashboardTab.offers) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Offers',
            style: AppFont.heading(context, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          OfferBannerCard(offer: offer, onClaim: onClaimOffer),
        ],
      );
    }

    final isRewards = tab == DashboardTab.rewards;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRewards ? 'Rewards Wallet' : 'Your Profile',
            style: AppFont.heading(context, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            isRewards
                ? 'You have $points pts ready to redeem on gift cards.'
                : 'Bills uploaded this month: $billsUploaded / $maxBills',
            style: AppFont.body(context, color: AppColor.muted),
          ),
        ],
      ),
    );
  }
}

class _DashboardBottomBar extends StatelessWidget {
  const _DashboardBottomBar({
    required this.selectedTab,
    required this.isUploadLimitReached,
    required this.onSelectTab,
    required this.onCenterUploadTap,
  });

  final DashboardTab selectedTab;
  final bool isUploadLimitReached;
  final ValueChanged<DashboardTab> onSelectTab;
  final VoidCallback onCenterUploadTap;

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
            itemKey: const Key('nav_tab_home'),
            icon: selectedTab == DashboardTab.home
                ? Icons.home_rounded
                : Icons.home_outlined,
            label: 'Home',
            isSelected: selectedTab == DashboardTab.home,
            onTap: () => onSelectTab(DashboardTab.home),
          ),
          _NavItem(
            itemKey: const Key('nav_tab_offers'),
            icon: Icons.local_offer_outlined,
            label: 'Offers',
            isSelected: selectedTab == DashboardTab.offers,
            onTap: () => onSelectTab(DashboardTab.offers),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Transform.translate(
              offset: const Offset(0, -10),
              child: Material(
                color:
                    isUploadLimitReached ? AppColor.line : AppColor.primary,
                shape: const CircleBorder(),
                elevation: isUploadLimitReached ? 0 : 4,
                shadowColor: const Color(0x4D5B3DF5),
                child: InkWell(
                  key: const Key('nav_center_upload_fab'),
                  onTap: onCenterUploadTap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: fabSize,
                    height: fabSize,
                    child: Icon(
                      isUploadLimitReached
                          ? Icons.block_rounded
                          : Icons.add_rounded,
                      color: isUploadLimitReached
                          ? AppColor.muted
                          : Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _NavItem(
            itemKey: const Key('nav_tab_rewards'),
            icon: Icons.card_giftcard_outlined,
            label: 'Rewards',
            isSelected: selectedTab == DashboardTab.rewards,
            onTap: () => onSelectTab(DashboardTab.rewards),
          ),
          _NavItem(
            itemKey: const Key('nav_tab_profile'),
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            isSelected: selectedTab == DashboardTab.profile,
            onTap: () => onSelectTab(DashboardTab.profile),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.itemKey,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Key itemKey;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColor.primary : AppColor.muted;
    return Expanded(
      child: InkWell(
        key: itemKey,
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
