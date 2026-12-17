import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/profile_model.dart';

/// Primary header banner with overlapping white profile summary and stats card.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.data,
    required this.user,
    required this.horizontalPadding,
    required this.onSettingsTap,
    required this.onEditTap,
  });

  final ProfileScreenData data;
  final ProfileUserData user;
  final double horizontalPadding;
  final VoidCallback onSettingsTap;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final topSafe = MediaQuery.paddingOf(context).top;
    final settingsSize = AppFont.sp(context, 40).clamp(36.0, 44.0);
    final avatarSize = AppFont.sp(context, 56).clamp(48.0, 62.0);
    final headerBackdropHeight = topSafe + AppFont.sp(context, 128);

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: headerBackdropHeight,
          child: const ColoredBox(color: AppColor.primary),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            topSafe + 12,
            horizontalPadding,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    data.headerTitle,
                    style: AppFont.title(
                      context,
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ).copyWith(fontSize: AppFont.sp(context, 22)),
                  ),
                  Material(
                    color: const Color(0x33FFFFFF),
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const Key('profile_settings_button'),
                      onTap: onSettingsTap,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: settingsSize,
                        height: settingsSize,
                        child: Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                          size: AppFont.sp(context, 21).clamp(18.0, 24.0),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppFont.sp(context, 16)),
              Container(
                padding: EdgeInsets.all(AppFont.sp(context, 16)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1214142B),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: avatarSize,
                          height: avatarSize,
                          decoration: const BoxDecoration(
                            color: AppColor.primaryTint,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              user.avatarInitial,
                              style: AppFont.title(
                                context,
                                color: AppColor.primary,
                                fontWeight: FontWeight.w800,
                              ).copyWith(fontSize: AppFont.sp(context, 22)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppFont.heading(
                                  context,
                                  color: AppColor.ink,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: AppFont.sp(context, 17)),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user.formattedPhoneAndCity,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppFont.caption(
                                  context,
                                  color: AppColor.muted,
                                ).copyWith(fontSize: AppFont.sp(context, 12.5)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          key: const Key('profile_edit_button'),
                          onPressed: onEditTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColor.primary,
                            side: const BorderSide(color: AppColor.primary),
                            padding: EdgeInsets.symmetric(
                              horizontal: AppFont.sp(context, 14),
                              vertical: AppFont.sp(context, 8),
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            data.editButtonLabel,
                            style: AppFont.caption(
                              context,
                              color: AppColor.primary,
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: AppFont.sp(context, 13)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppFont.sp(context, 16)),
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            value:
                                '${user.billsUploaded}/${user.maxBillsPerMonth}',
                            label: data.billsStatLabel,
                            backgroundColor: AppColor.background,
                            valueColor: AppColor.ink,
                            labelColor: AppColor.muted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatTile(
                            value: '${user.points}',
                            label: data.pointsStatLabel,
                            backgroundColor: AppColor.amberTint,
                            valueColor: const Color(0xFF8C5300),
                            labelColor: const Color(0xFF8C5300),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatTile(
                            value: '${user.reviewsCount}',
                            label: data.reviewsStatLabel,
                            backgroundColor: AppColor.background,
                            valueColor: AppColor.ink,
                            labelColor: AppColor.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.backgroundColor,
    required this.valueColor,
    required this.labelColor,
  });

  final String value;
  final String label;
  final Color backgroundColor;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 6,
        vertical: AppFont.sp(context, 12),
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppFont.heading(
                context,
                color: valueColor,
                fontWeight: FontWeight.w800,
              ).copyWith(fontSize: AppFont.sp(context, 17)),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppFont.caption(
                context,
                color: labelColor,
                fontWeight: FontWeight.w500,
              ).copyWith(fontSize: AppFont.sp(context, 11.5)),
            ),
          ),
        ],
      ),
    );
  }
}
