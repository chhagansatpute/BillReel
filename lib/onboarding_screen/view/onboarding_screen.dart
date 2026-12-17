import 'package:flutter/material.dart';

import '../../login_screen/view/login_screen.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/onboarding_model.dart';
import '../viewmodel/onboarding_viewmodel.dart';
import 'widgets/onboarding_dots_indicator.dart';
import 'widgets/onboarding_illustration.dart';

/// Responsive MVVM Onboarding screen displayed immediately after SplashScreen.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.viewModel,
    this.nextScreenBuilder,
  });

  final OnboardingViewModel? viewModel;
  final WidgetBuilder? nextScreenBuilder;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final OnboardingViewModel _viewModel;
  late final bool _ownsViewModel;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? OnboardingViewModel();
    _pageController = PageController(
      initialPage: _viewModel.state.currentIndex,
    );
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _pageController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted) return;

    final state = _viewModel.state;
    if (state.shouldNavigateToLogin) {
      _viewModel.markNavigated();
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) =>
              widget.nextScreenBuilder?.call(context) ?? const LoginScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 280),
        ),
      );
      return;
    }

    if (_pageController.hasClients) {
      final currentPage = _pageController.page?.round();
      if (currentPage != state.currentIndex) {
        _pageController.animateToPage(
          state.currentIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            return LayoutBuilder(
              builder: (context, constraints) {
                final maxH = constraints.maxHeight;
                final maxW = constraints.maxWidth;
                final isCompactHeight = maxH < 640;
                final horizontalPadding = (maxW * 0.065).clamp(16.0, 28.0);
                final illustrationSize = isCompactHeight
                    ? (maxH * 0.38).clamp(170.0, 230.0)
                    : (maxW * 0.72).clamp(210.0, 300.0);
                final buttonHeight = isCompactHeight ? 46.0 : 52.0;

                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        isCompactHeight ? 8 : 14,
                        horizontalPadding,
                        0,
                      ),
                      child: _BillReelBrandBadge(
                        compact: isCompactHeight,
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        key: const Key('onboarding_page_view'),
                        controller: _pageController,
                        itemCount: state.totalPages,
                        onPageChanged: _viewModel.onPageChanged,
                        itemBuilder: (context, index) {
                          final page = state.pages[index];
                          return _OnboardingSlideContent(
                            page: page,
                            illustrationSize: illustrationSize,
                            horizontalPadding: horizontalPadding,
                            compact: isCompactHeight,
                          );
                        },
                      ),
                    ),
                    OnboardingDotsIndicator(
                      totalCount: state.totalPages,
                      currentIndex: state.currentIndex,
                      onDotTap: _viewModel.onPageChanged,
                    ),
                    SizedBox(height: isCompactHeight ? 14 : 24),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        0,
                        horizontalPadding,
                        isCompactHeight ? 16 : 24,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: buttonHeight,
                              child: OutlinedButton(
                                key: const Key('onboarding_skip_button'),
                                onPressed: _viewModel.skip,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColor.ink,
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: AppColor.line,
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Skip',
                                  style: AppFont.body(
                                    context,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: SizedBox(
                              height: buttonHeight,
                              child: ElevatedButton(
                                key: const Key('onboarding_next_button'),
                                onPressed: _viewModel.nextPage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColor.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  state.primaryButtonLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFont.body(
                                    context,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _BillReelBrandBadge extends StatelessWidget {
  const _BillReelBrandBadge({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: compact ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: AppColor.primaryTint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                size: 15,
                color: AppColor.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'BillReel',
                style: AppFont.caption(
                  context,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnboardingSlideContent extends StatelessWidget {
  const _OnboardingSlideContent({
    required this.page,
    required this.illustrationSize,
    required this.horizontalPadding,
    required this.compact,
  });

  final OnboardingPageData page;
  final double illustrationSize;
  final double horizontalPadding;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            flex: 5,
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: OnboardingIllustration(
                  slideType: page.slideType,
                  maxSize: illustrationSize,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 12 : 24),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: AppFont.title(
              context,
              color: AppColor.ink,
              fontWeight: FontWeight.w800,
              height: 1.24,
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          Text(
            page.subtitle,
            textAlign: TextAlign.center,
            style: AppFont.body(
              context,
              color: AppColor.muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
