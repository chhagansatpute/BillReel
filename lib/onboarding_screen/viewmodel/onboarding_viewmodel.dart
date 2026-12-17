import 'package:flutter/foundation.dart';

import '../model/onboarding_model.dart';

/// Default BillReel onboarding carousel content matching the 4-dot layout.
const List<OnboardingPageData> kDefaultBillReelOnboardingPages = [
  OnboardingPageData(
    id: 'earn_rewards',
    badgeText: 'BillReel',
    title: 'Earn Rewards\nfrom Your Daily Shopping',
    subtitle:
        'Upload shopping bills, watch useful\nvideos on BillReel and earn exciting rewards.',
    slideType: OnboardingSlideType.earnRewards,
  ),
  OnboardingPageData(
    id: 'upload_bills',
    badgeText: 'BillReel Bills',
    title: 'Snap & Upload\nBills in Seconds',
    subtitle:
        'Scan up to 10 shopping bills every month\non BillReel and collect instant points.',
    slideType: OnboardingSlideType.uploadBills,
  ),
  OnboardingPageData(
    id: 'watch_videos',
    badgeText: 'BillReel Reels',
    title: 'Watch Honest\nProduct Reviews',
    subtitle:
        'Discover trending reels from real shoppers\non BillReel and earn bonus watch points.',
    slideType: OnboardingSlideType.watchVideos,
  ),
  OnboardingPageData(
    id: 'redeem_gifts',
    badgeText: 'BillReel Rewards',
    title: 'Redeem Coupons\n& Win Top Gifts',
    subtitle:
        'Convert BillReel points into shopping\ncoupons and climb the monthly leaderboard.',
    slideType: OnboardingSlideType.redeemGifts,
  ),
];

/// ViewModel managing pagination, validation, and navigation from OnboardingScreen.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({List<OnboardingPageData>? pages}) {
    final resolvedPages = pages ?? kDefaultBillReelOnboardingPages;
    if (resolvedPages.isEmpty) {
      throw ArgumentError.value(
        resolvedPages,
        'pages',
        'Onboarding requires at least one page.',
      );
    }
    _state = OnboardingUiState(pages: List.unmodifiable(resolvedPages));
  }

  late OnboardingUiState _state;
  bool _isDisposed = false;

  OnboardingUiState get state => _state;

  /// Updates the active slide when the user swipes the PageView.
  void onPageChanged(int index) {
    if (_isDisposed) return;
    if (index < 0 || index >= _state.totalPages) return;
    if (_state.currentIndex == index) return;

    _state = _state.copyWith(currentIndex: index);
    notifyListeners();
  }

  /// Advances to the next slide, or triggers navigation on the final slide.
  void nextPage() {
    if (_isDisposed || _state.shouldNavigateToLogin) return;

    if (_state.isLastPage) {
      _state = _state.copyWith(shouldNavigateToLogin: true);
      notifyListeners();
      return;
    }

    _state = _state.copyWith(currentIndex: _state.currentIndex + 1);
    notifyListeners();
  }

  /// Skips remaining slides and requests navigation to login.
  void skip() {
    if (_isDisposed || _state.shouldNavigateToLogin) return;
    _state = _state.copyWith(shouldNavigateToLogin: true);
    notifyListeners();
  }

  /// Marks login navigation as completed to prevent duplicate pushes.
  void markNavigated() {
    if (_isDisposed || _state.hasNavigated) return;
    _state = _state.copyWith(
      shouldNavigateToLogin: false,
      hasNavigated: true,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
