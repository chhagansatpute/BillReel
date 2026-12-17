import 'package:flutter/material.dart';

import '../../leaderboard/view/leaderboard_screen.dart';
import '../../my_bills/view/my_bills_screen.dart';
import '../../notification_screen/view/notification_screen.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../../videos_screen/view/videos_screen.dart';
import '../model/profile_model.dart';
import '../viewmodel/profile_viewmodel.dart';
import 'widgets/edit_profile_sheet.dart';
import 'widgets/profile_ads_privacy.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_menu_card.dart';

/// Responsive MVVM Profile screen (can be displayed standalone or embedded).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.viewModel,
    this.embedded = false,
    this.onUnreadNotificationsChanged,
    this.leaderBoardBuilder,
  });

  final ProfileViewModel? viewModel;
  final bool embedded;
  final ValueChanged<int>? onUnreadNotificationsChanged;
  final WidgetBuilder? leaderBoardBuilder;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? ProfileViewModel();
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

  Future<void> _handleMenuTap(ProfileMenuType type) async {
    final user = _viewModel.state.user;
    switch (type) {
      case ProfileMenuType.bills:
        await Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => const MyBillsScreen()),
        );
      case ProfileMenuType.reviews:
        _viewModel.showInfoMessage(
          'You have written ${user.reviewsCount} product reviews.',
        );
      case ProfileMenuType.channel:
        await Navigator.of(context).push<int>(
          MaterialPageRoute(builder: (_) => const VideosScreen()),
        );
      case ProfileMenuType.leaderboard:
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: widget.leaderBoardBuilder ?? (_) => const LeaderBoardScreen(),
          ),
        );
      case ProfileMenuType.referFriend:
        await showReferFriendSheet(context, _viewModel);
      case ProfileMenuType.notifications:
        final unreadCount = await Navigator.of(context).push<int>(
          MaterialPageRoute(builder: (_) => const NotificationScreen()),
        );
        if (unreadCount != null && mounted) {
          _viewModel.setUnreadNotifications(unreadCount);
          widget.onUnreadNotificationsChanged?.call(unreadCount);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _viewModel.screenData;

    final content = ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);
        final sectionGap = AppFont.sp(context, 16).clamp(12.0, 20.0);

        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: AppFont.sp(context, 24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileHeaderCard(
                data: data,
                user: state.user,
                horizontalPadding: horizontalPad,
                onSettingsTap: () => showPrivacySettingsSheet(context),
                onEditTap: () => showEditProfileSheet(context, _viewModel),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  sectionGap,
                  horizontalPad,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileMenuCard(
                      user: state.user,
                      onMenuTap: _handleMenuTap,
                    ),
                    SizedBox(height: sectionGap),
                    ProfileAdsPrivacy(
                      adsTitle: data.adsTitle,
                      adsSubtitle: data.adsSubtitle,
                      showPersonalisedAds: state.showPersonalisedAds,
                      onAdsChanged: _viewModel.togglePersonalisedAds,
                      privacyButtonLabel: data.privacyButtonLabel,
                      onPrivacyTap: () => showPrivacySettingsSheet(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (widget.embedded) {
      return ColoredBox(color: AppColor.background, child: content);
    }

    return Scaffold(
      backgroundColor: AppColor.background,
      body: content,
    );
  }
}
