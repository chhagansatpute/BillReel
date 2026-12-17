import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/dashboard_model.dart';

/// Dark featured sponsored video card with inline demo video playback.
class FeaturedReelCard extends StatefulWidget {
  const FeaturedReelCard({
    super.key,
    required this.reel,
    required this.isPlaying,
    required this.onTogglePlay,
    required this.onToggleLike,
    required this.onShare,
    required this.onWatchRewardEarned,
  });

  final ReelVideoItem reel;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleLike;
  final VoidCallback onShare;
  final VoidCallback onWatchRewardEarned;

  @override
  State<FeaturedReelCard> createState() => _FeaturedReelCardState();
}

class _FeaturedReelCardState extends State<FeaturedReelCard> {
  VideoPlayerController? _controller;
  bool _isInitializing = false;
  bool _hasStreamError = false;
  bool _rewardNotified = false;

  @override
  void didUpdateWidget(covariant FeaturedReelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      _syncPlayback();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    _controller = null;
  }

  void _onVideoTick() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (!_rewardNotified &&
        controller.value.position >= const Duration(seconds: 30)) {
      _rewardNotified = true;
      widget.onWatchRewardEarned();
    }
  }

  Future<void> _syncPlayback() async {
    if (!widget.isPlaying) {
      await _controller?.pause();
      return;
    }

    if (_controller != null && _controller!.value.isInitialized) {
      await _controller!.play();
      return;
    }

    setState(() {
      _isInitializing = true;
      _hasStreamError = false;
    });

    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.reel.videoUrl),
      );
      _controller = controller;
      controller.addListener(_onVideoTick);
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) {
        _disposeController();
        return;
      }
      if (widget.isPlaying) {
        await controller.play();
      }
      setState(() {
        _isInitializing = false;
      });
    } catch (_) {
      if (!mounted) return;
      _disposeController();
      setState(() {
        _isInitializing = false;
        _hasStreamError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardHeight = (MediaQuery.sizeOf(context).width * 0.66).clamp(
      225.0,
      280.0,
    );
    final playButtonSize = AppFont.sp(context, 52).clamp(44.0, 58.0);
    final controller = _controller;
    final showVideo =
        widget.isPlaying &&
        controller != null &&
        controller.value.isInitialized &&
        !_hasStreamError;

    return Container(
      width: double.infinity,
      height: cardHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.reel.thumbnailColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showVideo)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          if (showVideo)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x6614142B),
                    Colors.transparent,
                    Color(0xB314142B),
                  ],
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(AppFont.sp(context, 14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (widget.reel.isSponsored)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3E3D56),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Sponsored',
                          style: AppFont.caption(
                            context,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: AppFont.sp(context, 11)),
                        ),
                      ),
                    if (widget.reel.matchBadgeText != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.rewardAmber,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          widget.reel.matchBadgeText!,
                          style: AppFont.caption(
                            context,
                            color: AppColor.ink,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: AppFont.sp(context, 11)),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: _hasStreamError
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Unable to stream demo video',
                                style: AppFont.caption(
                                  context,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _syncPlayback,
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
                          )
                        : GestureDetector(
                            key: const Key('featured_reel_play_button'),
                            onTap: widget.onTogglePlay,
                            child: Container(
                              width: playButtonSize,
                              height: playButtonSize,
                              decoration: BoxDecoration(
                                color: showVideo
                                    ? const Color(0xB3FFFFFF)
                                    : Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: _isInitializing
                                  ? const Padding(
                                      padding: EdgeInsets.all(14),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppColor.primary,
                                      ),
                                    )
                                  : Icon(
                                      widget.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: AppColor.primary,
                                      size: playButtonSize * 0.58,
                                    ),
                            ),
                          ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.reel.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFont.heading(
                              context,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: AppFont.sp(context, 17)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.reel.metaText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppFont.caption(
                              context,
                              color: const Color(0xFFD6D5E6),
                              height: 1.3,
                            ).copyWith(fontSize: AppFont.sp(context, 11.5)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _CircleActionIcon(
                      buttonKey: const Key('featured_reel_like_button'),
                      icon: widget.reel.isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: widget.reel.isLiked
                          ? AppColor.danger
                          : Colors.white,
                      onTap: widget.onToggleLike,
                    ),
                    const SizedBox(width: 8),
                    _CircleActionIcon(
                      buttonKey: const Key('featured_reel_share_button'),
                      icon: Icons.share_outlined,
                      iconColor: Colors.white,
                      onTap: widget.onShare,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleActionIcon extends StatelessWidget {
  const _CircleActionIcon({
    required this.buttonKey,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = AppFont.sp(context, 38).clamp(34.0, 42.0);
    return Material(
      color: const Color(0xFF3E3D56),
      shape: const CircleBorder(),
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor, size: 18),
        ),
      ),
    );
  }
}
