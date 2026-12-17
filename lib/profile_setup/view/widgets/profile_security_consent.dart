import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Biometric unlock card and data-personalisation consent checkbox.
class ProfileSecurityConsent extends StatelessWidget {
  const ProfileSecurityConsent({
    super.key,
    required this.biometricTitle,
    required this.biometricSubtitle,
    required this.isBiometricEnabled,
    required this.onBiometricChanged,
    required this.consentText,
    required this.isConsentAccepted,
    required this.consentError,
    required this.onConsentChanged,
  });

  final String biometricTitle;
  final String biometricSubtitle;
  final bool isBiometricEnabled;
  final ValueChanged<bool> onBiometricChanged;
  final String consentText;
  final bool isConsentAccepted;
  final String? consentError;
  final ValueChanged<bool> onConsentChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppFont.sp(context, 14),
            vertical: AppFont.sp(context, 12),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.line),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColor.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  color: AppColor.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      biometricTitle,
                      style: AppFont.body(
                        context,
                        color: AppColor.ink,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: AppFont.sp(context, 14)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      biometricSubtitle,
                      style: AppFont.caption(
                        context,
                        color: AppColor.muted,
                      ).copyWith(fontSize: AppFont.sp(context, 12)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                key: const Key('biometric_switch'),
                value: isBiometricEnabled,
                activeTrackColor: AppColor.primary,
                activeThumbColor: Colors.white,
                onChanged: onBiometricChanged,
              ),
            ],
          ),
        ),
        SizedBox(height: AppFont.sp(context, 16)),
        InkWell(
          key: const Key('consent_checkbox'),
          onTap: () => onConsentChanged(!isConsentAccepted),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: isConsentAccepted ? AppColor.primary : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isConsentAccepted
                          ? AppColor.primary
                          : (consentError != null
                                ? AppColor.danger
                                : AppColor.line),
                      width: 1.5,
                    ),
                  ),
                  child: isConsentAccepted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    consentText,
                    style: AppFont.caption(
                      context,
                      color: AppColor.muted,
                      height: 1.45,
                    ).copyWith(fontSize: AppFont.sp(context, 12)),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (consentError != null) ...[
          const SizedBox(height: 6),
          Text(
            consentError!,
            style: AppFont.caption(
              context,
              color: AppColor.danger,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
