import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Personalised ads toggle card and Privacy & security settings CTA button.
class ProfileAdsPrivacy extends StatelessWidget {
  const ProfileAdsPrivacy({
    super.key,
    required this.adsTitle,
    required this.adsSubtitle,
    required this.showPersonalisedAds,
    required this.onAdsChanged,
    required this.privacyButtonLabel,
    required this.onPrivacyTap,
  });

  final String adsTitle;
  final String adsSubtitle;
  final bool showPersonalisedAds;
  final ValueChanged<bool> onAdsChanged;
  final String privacyButtonLabel;
  final VoidCallback onPrivacyTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppFont.sp(context, 16),
            vertical: AppFont.sp(context, 12),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      adsTitle,
                      style: AppFont.body(
                        context,
                        color: AppColor.ink,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: AppFont.sp(context, 14.5)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      adsSubtitle,
                      style: AppFont.caption(
                        context,
                        color: AppColor.muted,
                      ).copyWith(fontSize: AppFont.sp(context, 12)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Switch.adaptive(
                key: const Key('personalised_ads_switch'),
                value: showPersonalisedAds,
                activeTrackColor: AppColor.primary,
                activeThumbColor: Colors.white,
                onChanged: onAdsChanged,
              ),
            ],
          ),
        ),
        SizedBox(height: AppFont.sp(context, 14)),
        SizedBox(
          height: AppFont.sp(context, 48).clamp(44.0, 54.0),
          child: FilledButton(
            key: const Key('privacy_security_button'),
            onPressed: onPrivacyTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColor.primaryTint,
              foregroundColor: AppColor.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              privacyButtonLabel,
              style: AppFont.body(
                context,
                color: AppColor.primary,
                fontWeight: FontWeight.w600,
              ).copyWith(fontSize: AppFont.sp(context, 14)),
            ),
          ),
        ),
      ],
    );
  }
}
