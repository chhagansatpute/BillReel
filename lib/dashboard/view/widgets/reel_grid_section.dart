import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/dashboard_model.dart';

/// Responsive 2-column grid of category reels with modal video playback.
class ReelGridSection extends StatelessWidget {
  const ReelGridSection({
    super.key,
    required this.reels,
    required this.onSelectReel,
  });

  final List<ReelVideoItem> reels;
  final ValueChanged<ReelVideoItem> onSelectReel;

  @override
  Widget build(BuildContext context) {
    if (reels.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColor.line),
        ),
        child: Center(
          child: Text(
            'No reels available in this category yet.',
            style: AppFont.body(context, color: AppColor.muted),
          ),
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < reels.length; i += 2) {
      final left = reels[i];
      final right = i + 1 < reels.length ? reels[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MiniReelCard(
                reel: left,
                onTap: () => onSelectReel(left),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: right != null
                  ? _MiniReelCard(
                      reel: right,
                      onTap: () => onSelectReel(right),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
      if (i + 2 < reels.length) {
        rows.add(const SizedBox(height: 12));
      }
    }

    return Column(children: rows);
  }
}

class _MiniReelCard extends StatelessWidget {
  const _MiniReelCard({required this.reel, required this.onTap});

  final ReelVideoItem reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumbHeight = AppFont.sp(context, 108).clamp(92.0, 126.0);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('grid_reel_${reel.id}'),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColor.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: thumbHeight,
                color: reel.thumbnailColor,
                child: const Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reel.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.body(
                        context,
                        color: AppColor.ink,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ).copyWith(fontSize: AppFont.sp(context, 13.5)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      reel.metaText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.caption(
                        context,
                        color: AppColor.muted,
                      ).copyWith(fontSize: AppFont.sp(context, 11.5)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a modal sheet playing a demo video stream for the tapped reel.
Future<void> showReelVideoSheet(
  BuildContext context, {
  required ReelVideoItem reel,
  required VoidCallback onWatchRewardEarned,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.ink,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReelVideoSheet(
      reel: reel,
      onWatchRewardEarned: onWatchRewardEarned,
    ),
  );
}

class _ReelVideoSheet extends StatefulWidget {
  const _ReelVideoSheet({
    required this.reel,
    required this.onWatchRewardEarned,
  });

  final ReelVideoItem reel;
  final VoidCallback onWatchRewardEarned;

  @override
  State<_ReelVideoSheet> createState() => _ReelVideoSheetState();
}

class _ReelVideoSheetState extends State<_ReelVideoSheet> {
  VideoPlayerController? _controller;
  bool _isLoading = true;
  bool _hasError = false;
  bool _rewardNotified = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  void _onTick() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (!_rewardNotified && c.value.position >= const Duration(seconds: 30)) {
      _rewardNotified = true;
      widget.onWatchRewardEarned();
    }
  }

  Future<void> _initPlayer() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.reel.videoUrl),
      );
      _controller = controller;
      controller.addListener(_onTick);
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isReady =
        !_isLoading &&
        !_hasError &&
        controller != null &&
        controller.value.isInitialized;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF3E3D56),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.reel.title,
                    style: AppFont.heading(
                      context,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ],
            ),
            Text(
              widget.reel.metaText,
              style: AppFont.caption(context, color: const Color(0xFFD6D5E6)),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: isReady ? controller.value.aspectRatio : 16 / 9,
                child: ColoredBox(
                  color: Colors.black,
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primary,
                          ),
                        )
                      : _hasError
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Could not load video stream.',
                                style: AppFont.caption(
                                  context,
                                  color: Colors.white,
                                ),
                              ),
                              TextButton(
                                onPressed: _initPlayer,
                                child: Text(
                                  'Retry',
                                  style: AppFont.caption(
                                    context,
                                    color: AppColor.rewardAmber,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : GestureDetector(
                          onTap: () {
                            final active = controller;
                            if (active == null) return;
                            setState(() {
                              if (active.value.isPlaying) {
                                active.pause();
                              } else {
                                active.play();
                              }
                            });
                          },
                          child: controller == null
                              ? const SizedBox.shrink()
                              : VideoPlayer(controller),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
