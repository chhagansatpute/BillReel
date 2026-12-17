import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/videos_model.dart';
import '../viewmodel/videos_viewmodel.dart';
import 'widgets/video_action_rail.dart';
import 'widgets/video_bottom_overlay.dart';
import 'widgets/video_sheets.dart';
import 'widgets/video_top_overlay.dart';

/// Full-screen vertical MVVM Video Reels screen backed by validated demo JSON.
class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key, this.viewModel, this.initialReelId});

  final VideosViewModel? viewModel;
  final String? initialReelId;

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  static const Color _reelBackdrop = Color(0xFF1B1847);

  late final VideosViewModel _viewModel;
  late final bool _ownsViewModel;
  late final PageController _pageController;

  VideoPlayerController? _videoController;
  String? _activeVideoId;
  bool _isVideoInitializing = false;
  bool _hasVideoError = false;
  double _liveProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ??
        VideosViewModel(initialReelId: widget.initialReelId);
    _pageController = PageController(
      initialPage: _viewModel.state.currentIndex,
    );
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _disposeVideoController();
    _pageController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _disposeVideoController() {
    _videoController?.removeListener(_onVideoTick);
    _videoController?.dispose();
    _videoController = null;
    _activeVideoId = null;
  }

  void _onStateChanged() {
    final state = _viewModel.state;
    final message = state.statusMessage;
    if (message != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: AppFont.caption(
                context,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: AppColor.ink,
            behavior: SnackBarBehavior.floating,
          ),
        );
      _viewModel.clearStatusMessage();
    }
    _syncVideoPlayback();
  }

  void _onVideoTick() {
    final controller = _videoController;
    final activeReel = _viewModel.state.activeReel;
    if (controller == null ||
        !controller.value.isInitialized ||
        activeReel == null) {
      return;
    }

    final durationMs = controller.value.duration.inMilliseconds;
    final pos = controller.value.position;
    if (durationMs > 0 && mounted) {
      setState(() {
        _liveProgress = (pos.inMilliseconds / durationMs).clamp(0.0, 1.0);
      });
    }

    if (pos >= const Duration(seconds: 30)) {
      _viewModel.claimWatchReward(activeReel.id);
    }
  }

  Future<void> _syncVideoPlayback() async {
    final state = _viewModel.state;
    final activeReel = state.activeReel;
    if (activeReel == null || !state.isPlaying) {
      if (_videoController != null && _videoController!.value.isPlaying) {
        await _videoController!.pause();
      }
      return;
    }

    if (_activeVideoId == activeReel.id &&
        _videoController != null &&
        _videoController!.value.isInitialized) {
      await _videoController!.play();
      return;
    }

    _disposeVideoController();
    _activeVideoId = activeReel.id;
    if (mounted) {
      setState(() {
        _isVideoInitializing = true;
        _hasVideoError = false;
      });
    }

    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(activeReel.videoUrl),
      );
      _videoController = controller;
      controller.addListener(_onVideoTick);
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted || _activeVideoId != activeReel.id) {
        controller.removeListener(_onVideoTick);
        await controller.dispose();
        return;
      }
      if (_viewModel.state.isPlaying) {
        await controller.play();
      }
      setState(() {
        _isVideoInitializing = false;
      });
    } catch (_) {
      if (!mounted) return;
      _disposeVideoController();
      setState(() {
        _isVideoInitializing = false;
        _hasVideoError = true;
      });
    }
  }

  void _skipToNext(int totalReels) {
    final current = _viewModel.state.currentIndex;
    if (current + 1 < totalReels && _pageController.hasClients) {
      _pageController.animateToPage(
        current + 1,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('No more videos in this feed.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _popWithPoints() {
    Navigator.of(context).pop(_viewModel.state.earnedPoints);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _popWithPoints();
        }
      },
      child: Scaffold(
        backgroundColor: _reelBackdrop,
        body: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            if (state.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColor.rewardAmber),
              );
            }

            if (state.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColor.dangerTint,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage!,
                          textAlign: TextAlign.center,
                          style: AppFont.body(
                            context,
                            color: AppColor.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _viewModel.loadVideos,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColor.primary,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final reels = state.filteredReels;
            final activeReel = state.activeReel;
            if (reels.isEmpty || activeReel == null) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      VideoTopOverlay(
                        selectedTab: state.selectedTab,
                        watchRewardPoints: 5,
                        hasEarnedWatchReward: false,
                        onBack: _popWithPoints,
                        onSelectTab: _viewModel.selectTab,
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'No videos available in this feed.',
                            style: AppFont.body(context, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: reels.length,
              onPageChanged: (index) {
                _disposeVideoController();
                _liveProgress = 0.0;
                _viewModel.setPageIndex(index);
              },
              itemBuilder: (context, index) {
                final reel = reels[index];
                return _buildReelPage(context, state, reel, reels.length);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildReelPage(
    BuildContext context,
    VideosUiState state,
    VideoReelItem reel,
    int totalReels,
  ) {
    final horizontalPad = AppFont.sp(context, 16).clamp(12.0, 22.0);
    final playSize = AppFont.sp(context, 64).clamp(52.0, 72.0);
    final controller = _videoController;
    final showVideo =
        state.isPlaying &&
        _activeVideoId == reel.id &&
        controller != null &&
        controller.value.isInitialized &&
        !_hasVideoError;
    final progress = showVideo ? _liveProgress : reel.initialProgress;

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E1A4D), Color(0xFF14142B)],
            ),
          ),
        ),
        if (showVideo)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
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
        Center(
          child: _hasVideoError && _activeVideoId == reel.id
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unable to stream video.',
                      style: AppFont.caption(context, color: Colors.white),
                    ),
                    TextButton(
                      onPressed: _syncVideoPlayback,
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
                  key: Key('video_play_button_${reel.id}'),
                  onTap: _viewModel.togglePlay,
                  child: Container(
                    width: playSize,
                    height: playSize,
                    decoration: const BoxDecoration(
                      color: Color(0x4DFFFFFF),
                      shape: BoxShape.circle,
                    ),
                    child: _isVideoInitializing && _activeVideoId == reel.id
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            state.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: playSize * 0.56,
                          ),
                  ),
                ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              AppFont.sp(context, 10),
              horizontalPad,
              AppFont.sp(context, 14),
            ),
            child: Column(
              children: [
                VideoTopOverlay(
                  selectedTab: state.selectedTab,
                  watchRewardPoints: reel.watchRewardPoints,
                  hasEarnedWatchReward: state.hasClaimedWatchForActive,
                  onBack: _popWithPoints,
                  onSelectTab: (tab) {
                    _disposeVideoController();
                    _viewModel.selectTab(tab);
                    if (_pageController.hasClients) {
                      _pageController.jumpToPage(0);
                    }
                  },
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              VideoActionRail(
                                reel: reel,
                                onToggleLike: () =>
                                    _viewModel.toggleLike(reel.id),
                                onOpenComments: () => showVideoCommentsSheet(
                                  context,
                                  _viewModel,
                                  reel.id,
                                ),
                                onShare: () => _viewModel.shareReel(reel.id),
                                onSkip: () => _skipToNext(totalReels),
                              ),
                            ],
                          ),
                          SizedBox(height: AppFont.sp(context, 8)),
                          VideoBottomOverlay(
                            reel: reel,
                            progress: progress,
                            onToggleFollow: () =>
                                _viewModel.toggleFollow(reel.id),
                            onViewOffers: () => showVideoOffersSheet(
                              context,
                              _viewModel,
                              reel.id,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
