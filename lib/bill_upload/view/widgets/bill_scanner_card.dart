import 'dart:io';

import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/bill_upload_model.dart';

/// Dark receipt viewfinder frame with dashed capture guide and camera/gallery/scan buttons.
class BillScannerCard extends StatelessWidget {
  const BillScannerCard({
    super.key,
    required this.detectedBill,
    required this.isLiveScanActive,
    required this.isPickingImage,
    required this.onGalleryTap,
    required this.onCameraShutterTap,
    required this.onLiveScanTap,
    required this.onRemovePhotoTap,
    this.isQuotaFull = false,
    this.compact = false,
  });

  final DetectedBillData detectedBill;
  final bool isLiveScanActive;
  final bool isPickingImage;
  final VoidCallback onGalleryTap;
  final VoidCallback onCameraShutterTap;
  final VoidCallback onLiveScanTap;
  final VoidCallback onRemovePhotoTap;
  final bool isQuotaFull;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final frameHeight = compact ? 150.0 : 178.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        color: AppColor.ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          CustomPaint(
            painter: _DashedFramePainter(
              color: isLiveScanActive
                  ? AppColor.rewardAmber.withValues(alpha: 0.78)
                  : Colors.white.withValues(alpha: 0.28),
            ),
            child: SizedBox(
              width: double.infinity,
              height: frameHeight,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: _buildFrameContent(context),
              ),
            ),
          ),
          SizedBox(height: compact ? 14 : 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ScannerSquareButton(
                key: const Key('bill_upload_gallery_button'),
                icon: Icons.photo_outlined,
                tooltip: 'Choose bill from gallery',
                isActive: false,
                onTap: (isPickingImage || isQuotaFull) ? null : onGalleryTap,
              ),
              const SizedBox(width: 22),
              GestureDetector(
                key: const Key('bill_upload_camera_shutter_button'),
                onTap:
                    (isPickingImage || isQuotaFull) ? null : onCameraShutterTap,
                child: Opacity(
                  opacity: isQuotaFull ? 0.45 : 1.0,
                  child: Semantics(
                    button: !isQuotaFull,
                    label: 'Capture bill photo',
                    child: Container(
                      width: 54,
                      height: 54,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isQuotaFull ? AppColor.muted : AppColor.primary,
                          shape: BoxShape.circle,
                        ),
                        child: isPickingImage
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 22),
              _ScannerSquareButton(
                key: const Key('bill_upload_video_scan_button'),
                icon: Icons.videocam_outlined,
                tooltip: 'Toggle live scan guide',
                isActive: isLiveScanActive && !isQuotaFull,
                onTap: isQuotaFull ? null : onLiveScanTap,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFrameContent(BuildContext context) {
    if (isQuotaFull) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.block_rounded,
            size: 32,
            color: AppColor.danger,
          ),
          const SizedBox(height: 10),
          Text(
            'Monthly limit of 10 bills reached. Upload is disabled until next month.',
            textAlign: TextAlign.center,
            style: AppFont.caption(
              context,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
        ],
      );
    }

    if (detectedBill.hasPhoto) {
      final path = detectedBill.imagePath!;
      final file = File(path);
      return Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: file.existsSync()
                ? Image.file(file, fit: BoxFit.cover)
                : Container(
                    color: const Color(0xFF232142),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.receipt_long_rounded,
                          color: AppColor.rewardAmber,
                          size: 32,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Receipt photo attached',
                          style: AppFont.caption(
                            context,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              key: const Key('bill_upload_remove_photo_button'),
              onTap: onRemovePhotoTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColor.ink.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Retake',
                  style: AppFont.caption(
                    context,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.receipt_long_outlined,
          size: 30,
          color: isLiveScanActive ? AppColor.rewardAmber : Colors.white,
        ),
        const SizedBox(height: 10),
        Text(
          isLiveScanActive
              ? 'Live scan guide active — keep the bill flat and well-lit.'
              : 'Keep the full bill inside the frame. Text and date must be clear.',
          textAlign: TextAlign.center,
          style: AppFont.caption(
            context,
            color: Colors.white.withValues(alpha: 0.88),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _ScannerSquareButton extends StatelessWidget {
  const _ScannerSquareButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isActive ? AppColor.primary : const Color(0xFF282742),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: onTap == null ? Colors.white38 : Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _DashedFramePainter extends CustomPainter {
  const _DashedFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 6.0;
    const dashSpace = 5.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedFramePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
