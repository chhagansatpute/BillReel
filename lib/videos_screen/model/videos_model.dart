/// Feed filter tabs on [VideosScreen].
enum VideoFeedTab { following, forYou }

/// Related offer shown inside the 'View related offers' bottom sheet.
class VideoOfferItem {
  const VideoOfferItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.isClaimed = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool isClaimed;

  /// Parses and validates a related offer JSON object.
  static VideoOfferItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final id = raw['id'];
    final title = raw['title'];
    final subtitle = raw['subtitle'];
    final isClaimed = raw['isClaimed'];

    if (id is! String || id.trim().isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;
    if (subtitle is! String || subtitle.trim().isEmpty) return null;

    return VideoOfferItem(
      id: id.trim(),
      title: title.trim(),
      subtitle: subtitle.trim(),
      isClaimed: isClaimed is bool ? isClaimed : false,
    );
  }

  VideoOfferItem copyWith({bool? isClaimed}) {
    return VideoOfferItem(
      id: id,
      title: title,
      subtitle: subtitle,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}

/// Full-screen reel video item parsed and validated from demo JSON.
class VideoReelItem {
  const VideoReelItem({
    required this.id,
    required this.feeds,
    required this.creatorHandle,
    required this.creatorInitial,
    required this.caption,
    required this.hashtags,
    required this.videoUrl,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.isFollowing,
    required this.watchRewardPoints,
    required this.shareRewardPoints,
    required this.initialProgress,
    required this.comments,
    required this.relatedOffers,
  });

  final String id;
  final Set<VideoFeedTab> feeds;
  final String creatorHandle;
  final String creatorInitial;
  final String caption;
  final String hashtags;
  final String videoUrl;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final bool isFollowing;
  final int watchRewardPoints;
  final int shareRewardPoints;
  final double initialProgress;
  final List<String> comments;
  final List<VideoOfferItem> relatedOffers;

  /// Formats [likesCount] concisely (e.g. `1200` -> `1.2k`, `840` -> `840`).
  String get formattedLikes {
    if (likesCount >= 1000) {
      final value = (likesCount / 1000).toStringAsFixed(1);
      return value.endsWith('.0')
          ? '${value.substring(0, value.length - 2)}k'
          : '${value}k';
    }
    return '$likesCount';
  }

  static bool isValidStreamUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Parses and validates a reel JSON object, returning `null` if invalid.
  static VideoReelItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final id = raw['id'];
    final feedsRaw = raw['feeds'];
    final creatorHandle = raw['creatorHandle'];
    final creatorInitial = raw['creatorInitial'];
    final caption = raw['caption'];
    final hashtags = raw['hashtags'];
    final videoUrl = raw['videoUrl'];
    final likesRaw = raw['likesCount'];
    final commentsRaw = raw['commentsCount'];
    final isLiked = raw['isLiked'];
    final isFollowing = raw['isFollowing'];
    final watchPtsRaw = raw['watchRewardPoints'];
    final sharePtsRaw = raw['shareRewardPoints'];
    final progressRaw = raw['initialProgress'];
    final commentsListRaw = raw['comments'];
    final offersRaw = raw['relatedOffers'];

    if (id is! String || id.trim().isEmpty) return null;
    if (feedsRaw is! List<dynamic> || feedsRaw.isEmpty) return null;
    if (creatorHandle is! String || creatorHandle.trim().isEmpty) return null;
    if (creatorInitial is! String || creatorInitial.trim().isEmpty) return null;
    if (caption is! String || caption.trim().isEmpty) return null;
    if (hashtags is! String) return null;
    if (videoUrl is! String || !isValidStreamUrl(videoUrl)) return null;
    if (likesRaw is! num || likesRaw < 0) return null;
    if (commentsRaw is! num || commentsRaw < 0) return null;

    final feeds = <VideoFeedTab>{};
    for (final entry in feedsRaw) {
      if (entry == 'following') feeds.add(VideoFeedTab.following);
      if (entry == 'forYou') feeds.add(VideoFeedTab.forYou);
    }
    if (feeds.isEmpty) return null;

    final parsedComments = commentsListRaw is List<dynamic>
        ? commentsListRaw.whereType<String>().toList(growable: false)
        : const <String>[];
    final parsedOffers = offersRaw is List<dynamic>
        ? offersRaw
              .map(VideoOfferItem.tryFromJson)
              .whereType<VideoOfferItem>()
              .toList(growable: false)
        : const <VideoOfferItem>[];

    return VideoReelItem(
      id: id.trim(),
      feeds: feeds,
      creatorHandle: creatorHandle.trim(),
      creatorInitial: creatorInitial.trim()[0].toUpperCase(),
      caption: caption.trim(),
      hashtags: hashtags.trim(),
      videoUrl: videoUrl.trim(),
      likesCount: likesRaw.round(),
      commentsCount: commentsRaw.round(),
      isLiked: isLiked is bool ? isLiked : false,
      isFollowing: isFollowing is bool ? isFollowing : false,
      watchRewardPoints: watchPtsRaw is num && watchPtsRaw >= 0
          ? watchPtsRaw.round()
          : 5,
      shareRewardPoints: sharePtsRaw is num && sharePtsRaw >= 0
          ? sharePtsRaw.round()
          : 10,
      initialProgress: progressRaw is num
          ? progressRaw.toDouble().clamp(0.0, 1.0)
          : 0.0,
      comments: parsedComments,
      relatedOffers: parsedOffers,
    );
  }

  VideoReelItem copyWith({
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    bool? isFollowing,
    List<String>? comments,
    List<VideoOfferItem>? relatedOffers,
  }) {
    return VideoReelItem(
      id: id,
      feeds: feeds,
      creatorHandle: creatorHandle,
      creatorInitial: creatorInitial,
      caption: caption,
      hashtags: hashtags,
      videoUrl: videoUrl,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      isFollowing: isFollowing ?? this.isFollowing,
      watchRewardPoints: watchRewardPoints,
      shareRewardPoints: shareRewardPoints,
      initialProgress: initialProgress,
      comments: comments ?? this.comments,
      relatedOffers: relatedOffers ?? this.relatedOffers,
    );
  }
}

/// Immutable UI state managed by [VideosViewModel].
class VideosUiState {
  const VideosUiState({
    this.selectedTab = VideoFeedTab.forYou,
    this.reels = const <VideoReelItem>[],
    this.currentIndex = 0,
    this.isPlaying = false,
    this.earnedPoints = 0,
    this.claimedWatchReelIds = const <String>{},
    this.claimedShareReelIds = const <String>{},
    this.isLoading = false,
    this.errorMessage,
    this.commentError,
    this.statusMessage,
  });

  final VideoFeedTab selectedTab;
  final List<VideoReelItem> reels;
  final int currentIndex;
  final bool isPlaying;
  final int earnedPoints;
  final Set<String> claimedWatchReelIds;
  final Set<String> claimedShareReelIds;
  final bool isLoading;
  final String? errorMessage;
  final String? commentError;
  final String? statusMessage;

  List<VideoReelItem> get filteredReels => reels
      .where((reel) => reel.feeds.contains(selectedTab))
      .toList(growable: false);

  VideoReelItem? get activeReel {
    final list = filteredReels;
    if (list.isEmpty) return null;
    final safeIndex = currentIndex.clamp(0, list.length - 1);
    return list[safeIndex];
  }

  bool get hasClaimedWatchForActive {
    final reel = activeReel;
    return reel != null && claimedWatchReelIds.contains(reel.id);
  }

  VideosUiState copyWith({
    VideoFeedTab? selectedTab,
    List<VideoReelItem>? reels,
    int? currentIndex,
    bool? isPlaying,
    int? earnedPoints,
    Set<String>? claimedWatchReelIds,
    Set<String>? claimedShareReelIds,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? commentError,
    bool clearCommentError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return VideosUiState(
      selectedTab: selectedTab ?? this.selectedTab,
      reels: reels ?? this.reels,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      earnedPoints: earnedPoints ?? this.earnedPoints,
      claimedWatchReelIds: claimedWatchReelIds ?? this.claimedWatchReelIds,
      claimedShareReelIds: claimedShareReelIds ?? this.claimedShareReelIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      commentError: clearCommentError
          ? null
          : (commentError ?? this.commentError),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
