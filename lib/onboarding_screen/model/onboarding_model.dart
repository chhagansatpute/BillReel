/// Visual slide archetypes corresponding to the onboarding carousel pages.
enum OnboardingSlideType {
  earnRewards,
  uploadBills,
  watchVideos,
  redeemGifts,
}

/// Immutable data representing a single onboarding slide.
class OnboardingPageData {
  const OnboardingPageData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.slideType,
    required this.badgeText,
  });

  final String id;
  final String title;
  final String subtitle;
  final OnboardingSlideType slideType;
  final String badgeText;
}

/// Immutable UI state consumed by [OnboardingScreen].
class OnboardingUiState {
  const OnboardingUiState({
    required this.pages,
    this.currentIndex = 0,
    this.shouldNavigateToLogin = false,
    this.hasNavigated = false,
  });

  final List<OnboardingPageData> pages;
  final int currentIndex;
  final bool shouldNavigateToLogin;
  final bool hasNavigated;

  int get totalPages => pages.length;

  bool get isFirstPage => currentIndex == 0;

  bool get isLastPage => currentIndex >= pages.length - 1;

  OnboardingPageData get currentPage => pages[currentIndex];

  String get primaryButtonLabel => isLastPage ? 'Get Started' : 'Next';

  OnboardingUiState copyWith({
    List<OnboardingPageData>? pages,
    int? currentIndex,
    bool? shouldNavigateToLogin,
    bool? hasNavigated,
  }) {
    return OnboardingUiState(
      pages: pages ?? this.pages,
      currentIndex: currentIndex ?? this.currentIndex,
      shouldNavigateToLogin:
          shouldNavigateToLogin ?? this.shouldNavigateToLogin,
      hasNavigated: hasNavigated ?? this.hasNavigated,
    );
  }
}
