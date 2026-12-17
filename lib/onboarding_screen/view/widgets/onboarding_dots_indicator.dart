import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';

/// 4-dot animated pagination indicator matching the onboarding design.
class OnboardingDotsIndicator extends StatelessWidget {
  const OnboardingDotsIndicator({
    super.key,
    required this.totalCount,
    required this.currentIndex,
    this.onDotTap,
  });

  final int totalCount;
  final int currentIndex;
  final ValueChanged<int>? onDotTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('onboarding_dots_indicator'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalCount, (index) {
        final isActive = index == currentIndex;
        return GestureDetector(
          onTap: onDotTap == null ? null : () => onDotTap!(index),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: isActive ? 10 : 8,
              height: isActive ? 10 : 8,
              decoration: BoxDecoration(
                color: isActive ? AppColor.primary : AppColor.line,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      }),
    );
  }
}
