import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Top bar with circular back button, step label, and 3-segment progress bar.
class ProfileHeaderProgress extends StatelessWidget {
  const ProfileHeaderProgress({
    super.key,
    required this.stepLabel,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  final String stepLabel;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final backSize = AppFont.sp(context, 42).clamp(38.0, 46.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              color: Colors.white,
              shape: const CircleBorder(
                side: BorderSide(color: AppColor.line),
              ),
              child: InkWell(
                key: const Key('profile_back_button'),
                onTap: onBack,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: backSize,
                  height: backSize,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColor.ink,
                    size: AppFont.sp(context, 24).clamp(20.0, 26.0),
                  ),
                ),
              ),
            ),
            Text(
              stepLabel,
              style: AppFont.caption(
                context,
                color: AppColor.muted,
                fontWeight: FontWeight.w500,
              ).copyWith(fontSize: AppFont.sp(context, 13)),
            ),
          ],
        ),
        SizedBox(height: AppFont.sp(context, 16).clamp(12.0, 20.0)),
        Row(
          children: List.generate(totalSteps, (index) {
            final isCompleted = index < currentStep;
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index < totalSteps - 1 ? 8 : 0),
                decoration: BoxDecoration(
                  color: isCompleted ? AppColor.primary : AppColor.line,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
