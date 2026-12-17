import 'package:flutter/material.dart';

import '../../../utils/AppFont.dart';
import '../../model/login_model.dart';

/// Displays the three benefit pills in a wrapping responsive layout.
class LoginFeatureChips extends StatelessWidget {
  const LoginFeatureChips({super.key, required this.chips});

  final List<LoginFeatureChip> chips;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips
          .map(
            (chip) => Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppFont.sp(context, 12),
                vertical: AppFont.sp(context, 6),
              ),
              decoration: BoxDecoration(
                color: chip.backgroundColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                chip.label,
                style: AppFont.caption(
                  context,
                  color: chip.textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}
