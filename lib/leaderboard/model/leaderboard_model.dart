/// Available tabs on [LeaderBoardScreen].
enum LeaderboardTab { topShoppers, topReviewers }

/// Represents a single ranked entry on the leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.initial,
    required this.score,
  });

  final int rank;
  final String name;
  final String initial;
  final int score;

  /// Formats [score] with standard thousands comma grouping (e.g. `1,860`).
  String get formattedScore {
    final digits = score.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Parses and validates a leaderboard entry JSON object.
  static LeaderboardEntry? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final rankRaw = raw['rank'];
    final name = raw['name'];
    final initial = raw['initial'];
    final scoreRaw = raw['score'];

    if (rankRaw is! num || rankRaw <= 0) return null;
    if (name is! String || name.trim().isEmpty) return null;
    if (initial is! String || initial.trim().isEmpty) return null;
    if (scoreRaw is! num || scoreRaw < 0) return null;

    return LeaderboardEntry(
      rank: rankRaw.round(),
      name: name.trim(),
      initial: initial.trim()[0].toUpperCase(),
      score: scoreRaw.round(),
    );
  }
}

/// Complete leaderboard dataset for a single tab.
class LeaderboardBoardData {
  const LeaderboardBoardData({
    required this.entries,
    required this.currentUser,
    required this.footerNote,
  });

  final List<LeaderboardEntry> entries;
  final LeaderboardEntry currentUser;
  final String footerNote;

  /// Parses and validates a single board JSON object.
  static LeaderboardBoardData? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final entriesRaw = raw['entries'];
    final currentUserRaw = raw['currentUser'];
    final footerNote = raw['footerNote'];

    if (entriesRaw is! List<dynamic>) return null;
    final parsedEntries = entriesRaw
        .map(LeaderboardEntry.tryFromJson)
        .whereType<LeaderboardEntry>()
        .toList(growable: false);
    if (entriesRaw.isNotEmpty && parsedEntries.isEmpty) return null;

    final sortedEntries = List<LeaderboardEntry>.from(parsedEntries)
      ..sort((a, b) => a.rank.compareTo(b.rank));

    final parsedCurrentUser = LeaderboardEntry.tryFromJson(currentUserRaw);
    if (parsedCurrentUser == null) return null;
    if (footerNote is! String || footerNote.trim().isEmpty) return null;

    return LeaderboardBoardData(
      entries: sortedEntries,
      currentUser: parsedCurrentUser,
      footerNote: footerNote.trim(),
    );
  }
}

/// Top-level JSON payload for [LeaderBoardScreen].
class LeaderboardPayload {
  const LeaderboardPayload({
    required this.topShoppers,
    required this.topReviewers,
  });

  final LeaderboardBoardData topShoppers;
  final LeaderboardBoardData topReviewers;

  /// Parses and validates the full leaderboard JSON payload.
  static LeaderboardPayload? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final shoppers = LeaderboardBoardData.tryFromJson(raw['topShoppers']);
    final reviewers = LeaderboardBoardData.tryFromJson(raw['topReviewers']);
    if (shoppers == null || reviewers == null) return null;

    return LeaderboardPayload(
      topShoppers: shoppers,
      topReviewers: reviewers,
    );
  }
}

/// Immutable UI state managed by [LeaderboardViewModel].
class LeaderboardUiState {
  const LeaderboardUiState({
    this.selectedTab = LeaderboardTab.topShoppers,
    this.topShoppers,
    this.topReviewers,
    this.isLoading = false,
    this.errorMessage,
  });

  final LeaderboardTab selectedTab;
  final LeaderboardBoardData? topShoppers;
  final LeaderboardBoardData? topReviewers;
  final bool isLoading;
  final String? errorMessage;

  LeaderboardBoardData? get activeBoard =>
      selectedTab == LeaderboardTab.topShoppers ? topShoppers : topReviewers;

  List<LeaderboardEntry> get podiumEntries =>
      activeBoard?.entries.take(3).toList(growable: false) ??
      const <LeaderboardEntry>[];

  List<LeaderboardEntry> get rankedListEntries =>
      activeBoard?.entries.skip(3).toList(growable: false) ??
      const <LeaderboardEntry>[];

  LeaderboardUiState copyWith({
    LeaderboardTab? selectedTab,
    LeaderboardBoardData? topShoppers,
    LeaderboardBoardData? topReviewers,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeaderboardUiState(
      selectedTab: selectedTab ?? this.selectedTab,
      topShoppers: topShoppers ?? this.topShoppers,
      topReviewers: topReviewers ?? this.topReviewers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
