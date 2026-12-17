import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/verify_otp_model.dart';

/// Displays validation/lockout alerts and the amber attempts-policy banner.
class OtpNoticeBanner extends StatelessWidget {
  const OtpNoticeBanner({
    super.key,
    required this.state,
    required this.warningMessage,
  });

  final VerifyOtpUiState state;
  final String warningMessage;

  @override
  Widget build(BuildContext context) {
    final hasError = state.errorMessage != null;
    final errorText = state.isLocked
        ? '${state.errorMessage} Retry in ${state.formattedLockoutTimer}.'
        : state.errorMessage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasError && errorText != null) ...[
          Container(
            key: const Key('otp_error_banner'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColor.dangerTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: AppColor.danger,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    errorText,
                    style: AppFont.caption(
                      context,
                      color: AppColor.danger,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColor.amberTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: Color(0xFF8C5300),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  warningMessage,
                  style: AppFont.caption(
                    context,
                    color: const Color(0xFF6B4400),
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
