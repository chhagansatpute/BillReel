import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/videos_model.dart';

/// Signature for loading raw videos JSON content.
typedef VideosJsonLoader = Future<String> Function();

/// ViewModel managing vertical video reels, URL validation, comments, and rewards.
class VideosViewModel extends ChangeNotifier {
  VideosViewModel({
    VideosJsonLoader? loadJsonString,
    this.initialReelId,
    bool autoLoad = true,
  }) : _loadJsonString = loadJsonString ?? _defaultLoadJson {
    if (autoLoad) {
      loadVideos();
    }
  }

  static const String demoAssetPath = 'assets/data/videos_demo.json';

  final VideosJsonLoader _loadJsonString;
  final String? initialReelId;
  VideosUiState _state = const VideosUiState(isLoading: true);
  bool _isDisposed = false;

  VideosUiState get state => _state;

  static Future<String> _defaultLoadJson() {
    return rootBundle.loadString(demoAssetPath);
  }

  /// Loads and validates video reels and stream URLs from demo JSON.
  Future<void> loadVideos() async {
    _updateState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final rawJson = await _loadJsonString();
      if (_isDisposed) return;

      final decoded = jsonDecode(rawJson);
      if (decoded is! List<dynamic>) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Videos data must be a JSON list.',
          ),
        );
        return;
      }

      final parsed = decoded
          .map(VideoReelItem.tryFromJson)
          .whereType<VideoReelItem>()
          .toList(growable: false);

      if (decoded.isNotEmpty && parsed.isEmpty) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'No valid video reels found in JSON.',
          ),
        );
        return;
      }

      var startIndex = 0;
      if (initialReelId != null) {
        final forYouList = parsed
            .where((r) => r.feeds.contains(_state.selectedTab))
            .toList(growable: false);
        final matchIndex = forYouList.indexWhere((r) => r.id == initialReelId);
        if (matchIndex != -1) {
          startIndex = matchIndex;
        }
      }

      _updateState(
        _state.copyWith(
          reels: parsed,
          currentIndex: startIndex,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (_isDisposed) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load video reels.',
        ),
      );
    }
  }

  /// Validates stream URL before starting playback.
  String? validateVideoUrl(String url) {
    if (!VideoReelItem.isValidStreamUrl(url)) {
      return 'Invalid video stream URL.';
    }
    return null;
  }

  /// Switches between 'Following' and 'For you' feeds.
  void selectTab(VideoFeedTab tab) {
    if (_state.selectedTab == tab) return;
    _updateState(
      _state.copyWith(
        selectedTab: tab,
        currentIndex: 0,
        isPlaying: false,
        clearStatusMessage: true,
      ),
    );
  }

  /// Updates current active page index on vertical swipe.
  void setPageIndex(int index) {
    final maxIdx = _state.filteredReels.length - 1;
    final safeIndex = maxIdx < 0 ? 0 : index.clamp(0, maxIdx);
    _updateState(
      _state.copyWith(
        currentIndex: safeIndex,
        isPlaying: false,
        clearStatusMessage: true,
      ),
    );
  }

  /// Toggles play/pause after validating the active reel's stream URL.
  bool togglePlay() {
    final reel = _state.activeReel;
    if (reel == null) return false;

    final urlError = validateVideoUrl(reel.videoUrl);
    if (urlError != null) {
      _updateState(_state.copyWith(statusMessage: urlError));
      return false;
    }

    _updateState(
      _state.copyWith(
        isPlaying: !_state.isPlaying,
        clearStatusMessage: true,
      ),
    );
    return true;
  }

  /// Toggles heart like state on [reelId].
  void toggleLike(String reelId) {
    _mutateReel(reelId, (reel) {
      final nextLiked = !reel.isLiked;
      final nextCount = nextLiked
          ? reel.likesCount + 1
          : (reel.likesCount - 1).clamp(0, 1 << 30);
      return reel.copyWith(isLiked: nextLiked, likesCount: nextCount);
    });
  }

  /// Toggles creator follow state on [reelId].
  void toggleFollow(String reelId) {
    String? feedback;
    _mutateReel(reelId, (reel) {
      final nextFollow = !reel.isFollowing;
      feedback = nextFollow
          ? 'Following ${reel.creatorHandle}'
          : 'Unfollowed ${reel.creatorHandle}';
      return reel.copyWith(isFollowing: nextFollow);
    });
    if (feedback != null) {
      _updateState(_state.copyWith(statusMessage: feedback));
    }
  }

  /// Validates a comment before posting.
  String? validateComment(String text) {
    if (text.trim().length < 2) {
      return 'Please enter at least 2 characters.';
    }
    return null;
  }

  /// Validates and appends a comment to [reelId].
  bool addComment(String reelId, String text) {
    final error = validateComment(text);
    if (error != null) {
      _updateState(_state.copyWith(commentError: error));
      return false;
    }

    final cleaned = text.trim();
    _mutateReel(reelId, (reel) {
      return reel.copyWith(
        commentsCount: reel.commentsCount + 1,
        comments: [cleaned, ...reel.comments],
      );
    });
    _updateState(
      _state.copyWith(
        clearCommentError: true,
        statusMessage: 'Comment posted!',
      ),
    );
    return true;
  }

  /// Awards share bonus points once per reel.
  bool shareReel(String reelId) {
    final reel = _state.reels.where((r) => r.id == reelId).firstOrNull;
    if (reel == null) return false;

    if (_state.claimedShareReelIds.contains(reelId)) {
      _updateState(
        _state.copyWith(
          statusMessage: 'Shared ${reel.creatorHandle}\'s reel!',
        ),
      );
      return false;
    }

    final updatedIds = Set<String>.from(_state.claimedShareReelIds)
      ..add(reelId);
    _updateState(
      _state.copyWith(
        claimedShareReelIds: updatedIds,
        earnedPoints: _state.earnedPoints + reel.shareRewardPoints,
        statusMessage:
            'Shared reel! +${reel.shareRewardPoints} pts earned',
      ),
    );
    return true;
  }

  /// Credits watch-30s reward once per reel.
  bool claimWatchReward(String reelId) {
    final reel = _state.reels.where((r) => r.id == reelId).firstOrNull;
    if (reel == null || _state.claimedWatchReelIds.contains(reelId)) {
      return false;
    }

    final updatedIds = Set<String>.from(_state.claimedWatchReelIds)
      ..add(reelId);
    _updateState(
      _state.copyWith(
        claimedWatchReelIds: updatedIds,
        earnedPoints: _state.earnedPoints + reel.watchRewardPoints,
        statusMessage:
            'Watched 30s! +${reel.watchRewardPoints} pts earned',
      ),
    );
    return true;
  }

  /// Claims a related offer once for [reelId].
  bool claimRelatedOffer(String reelId, String offerId) {
    var claimed = false;
    var alreadyClaimed = false;
    String? offerTitle;

    _mutateReel(reelId, (reel) {
      final updatedOffers = reel.relatedOffers.map((offer) {
        if (offer.id != offerId) return offer;
        offerTitle = offer.title;
        if (offer.isClaimed) {
          alreadyClaimed = true;
          return offer;
        }
        claimed = true;
        return offer.copyWith(isClaimed: true);
      }).toList(growable: false);
      return reel.copyWith(relatedOffers: updatedOffers);
    });

    if (claimed && offerTitle != null) {
      _updateState(
        _state.copyWith(statusMessage: 'Claimed "$offerTitle"!'),
      );
      return true;
    }
    if (alreadyClaimed) {
      _updateState(
        _state.copyWith(statusMessage: 'Offer already claimed!'),
      );
    }
    return false;
  }

  /// Clears comment validation error when typing.
  void clearCommentError() {
    if (_state.commentError == null) return;
    _updateState(_state.copyWith(clearCommentError: true));
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _mutateReel(String reelId, VideoReelItem Function(VideoReelItem) mapper) {
    final index = _state.reels.indexWhere((r) => r.id == reelId);
    if (index == -1) return;
    final updated = List<VideoReelItem>.from(_state.reels);
    updated[index] = mapper(updated[index]);
    _updateState(_state.copyWith(reels: updated));
  }

  void _updateState(VideosUiState next) {
    if (_isDisposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
