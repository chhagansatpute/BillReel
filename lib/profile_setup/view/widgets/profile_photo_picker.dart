import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';

/// Optional profile photo picker supporting Camera and Gallery sources.
class ProfilePhotoPicker extends StatelessWidget {
  const ProfilePhotoPicker({
    super.key,
    required this.photoPath,
    required this.photoError,
    required this.promptLabel,
    required this.selectedLabel,
    required this.cameraLabel,
    required this.galleryLabel,
    required this.removeLabel,
    required this.onPickSource,
    required this.onRemovePhoto,
  });

  final String? photoPath;
  final String? photoError;
  final String promptLabel;
  final String selectedLabel;
  final String cameraLabel;
  final String galleryLabel;
  final String removeLabel;
  final ValueChanged<ImageSource> onPickSource;
  final VoidCallback onRemovePhoto;

  void _openSourceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColor.line,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Profile photo',
                    style: AppFont.heading(
                      context,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SheetOptionTile(
                  optionKey: const Key('pick_photo_camera'),
                  icon: Icons.camera_alt_rounded,
                  iconColor: AppColor.primary,
                  iconBackground: AppColor.primaryTint,
                  title: cameraLabel,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onPickSource(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
                _SheetOptionTile(
                  optionKey: const Key('pick_photo_gallery'),
                  icon: Icons.photo_library_rounded,
                  iconColor: AppColor.primary,
                  iconBackground: AppColor.primaryTint,
                  title: galleryLabel,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onPickSource(ImageSource.gallery);
                  },
                ),
                if (photoPath != null) ...[
                  const SizedBox(height: 8),
                  _SheetOptionTile(
                    optionKey: const Key('remove_photo_button'),
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColor.danger,
                    iconBackground: AppColor.dangerTint,
                    title: removeLabel,
                    titleColor: AppColor.danger,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onRemovePhoto();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarPreview(double avatarSize) {
    final fallback = Icon(
      Icons.person_outline_rounded,
      color: AppColor.primary,
      size: avatarSize * 0.44,
    );

    if (photoPath == null || photoPath!.isEmpty) {
      return fallback;
    }

    return ClipOval(
      child: SizedBox(
        width: avatarSize,
        height: avatarSize,
        child: kIsWeb
            ? Image.network(
                photoPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : Image.file(
                File(photoPath!),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = AppFont.sp(context, 68).clamp(58.0, 74.0);
    final badgeSize = AppFont.sp(context, 24).clamp(22.0, 28.0);
    final hasPhoto = photoPath != null && photoPath!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: const Key('profile_photo_picker'),
          onTap: () => _openSourceSheet(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: avatarSize + 4,
                  height: avatarSize + 4,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: avatarSize,
                        height: avatarSize,
                        decoration: const BoxDecoration(
                          color: AppColor.primaryTint,
                          shape: BoxShape.circle,
                        ),
                        child: _buildAvatarPreview(avatarSize),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: badgeSize,
                          height: badgeSize,
                          decoration: BoxDecoration(
                            color: AppColor.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(
                            hasPhoto ? Icons.edit_rounded : Icons.add_rounded,
                            color: Colors.white,
                            size: badgeSize * 0.58,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppFont.sp(context, 14)),
                Expanded(
                  child: Text(
                    hasPhoto ? selectedLabel : promptLabel,
                    style: AppFont.body(
                      context,
                      color: hasPhoto ? AppColor.primary : AppColor.muted,
                      fontWeight: hasPhoto ? FontWeight.w600 : FontWeight.w400,
                    ).copyWith(fontSize: AppFont.sp(context, 13.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (photoError != null) ...[
          const SizedBox(height: 6),
          Text(
            photoError!,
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

class _SheetOptionTile extends StatelessWidget {
  const _SheetOptionTile({
    required this.optionKey,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.onTap,
    this.titleColor = AppColor.ink,
  });

  final Key optionKey;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final Color titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: optionKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppFont.body(
                    context,
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColor.muted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
