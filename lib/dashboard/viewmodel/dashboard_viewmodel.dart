import 'package:flutter/foundation.dart';

import '../model/dashboard_model.dart';

/// ViewModel managing dashboard feed, demo video validation, offers, and bill uploads.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({DashboardScreenData data = DashboardScreenData.initial})
    : _data = data,
      _state = DashboardUiState(
        points: data.initialPoints,
        billsUploaded: data.initialBillsUploaded,
        maxBillsPerMonth: data.maxBillsPerMonth,
        selectedCategory: data.categories.first,
        selectedTab: DashboardTab.home,
        hasUnreadNotifications: true,
        featuredReel: data.featuredReel,
        gridReels: data.gridReels,
        offer: data.offer,
      );

  final DashboardScreenData _data;
  DashboardUiState _state;
  bool _isDisposed = false;

  DashboardUiState get state => _state;

  DashboardScreenData get screenData => _data;

  /// Returns grid reels matching [state.selectedCategory].
  List<ReelVideoItem> get filteredGridReels {
    if (_state.selectedCategory == 'All') {
      return _state.gridReels;
    }
    return _state.gridReels
        .where((reel) => reel.category == _state.selectedCategory)
        .toList(growable: false);
  }

  /// Validates that a reel's video URL is a valid HTTP/HTTPS stream URL.
  String? validateVideoUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return 'Video URL is missing.';
    }
    final uri = Uri.tryParse(trimmed);
    final isHttp =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (!isHttp) {
      return 'Invalid video stream URL.';
    }
    return null;
  }

  /// Validates bill upload fields and monthly cap (`10 bills a month`).
  String? validateBillUpload({
    required String storeName,
    required String amountText,
  }) {
    if (!_state.canUploadMoreBills) {
      return 'Monthly limit of ${_state.maxBillsPerMonth} bills reached.';
    }
    if (storeName.trim().length < 2) {
      return 'Enter a valid store name (at least 2 characters).';
    }
    final amount = double.tryParse(amountText.trim());
    if (amount == null || amount <= 0) {
      return 'Enter a valid bill amount greater than 0.';
    }
    return null;
  }

  /// Switches the active category filter chip.
  void selectCategory(String category) {
    _updateState(
      _state.copyWith(selectedCategory: category, clearStatusMessage: true),
    );
  }

  /// Switches the active bottom navigation tab.
  void selectTab(DashboardTab tab) {
    _updateState(_state.copyWith(selectedTab: tab, clearStatusMessage: true));
  }

  /// Updates unread indicator state after returning from [NotificationScreen].
  void setUnreadNotifications(bool hasUnread) {
    _updateState(
      _state.copyWith(
        hasUnreadNotifications: hasUnread,
        clearStatusMessage: true,
      ),
    );
  }

  /// Syncs points balance after a coupon redemption in [PointRewardScreen].
  void setPoints(int points) {
    final safePoints = points < 0 ? 0 : points;
    if (_state.points == safePoints) return;
    _updateState(_state.copyWith(points: safePoints, clearStatusMessage: true));
  }

  /// Validates the featured video URL and toggles inline playback.
  bool toggleFeaturedPlay() {
    final urlError = validateVideoUrl(_state.featuredReel.videoUrl);
    if (urlError != null) {
      _updateState(_state.copyWith(statusMessage: urlError));
      return false;
    }
    _updateState(
      _state.copyWith(
        isFeaturedPlaying: !_state.isFeaturedPlaying,
        clearStatusMessage: true,
      ),
    );
    return true;
  }

  /// Toggles like state on the featured reel.
  void toggleFeaturedLike() {
    _updateState(
      _state.copyWith(
        featuredReel: _state.featuredReel.copyWith(
          isLiked: !_state.featuredReel.isLiked,
        ),
        clearStatusMessage: true,
      ),
    );
  }

  /// Triggers share feedback for the featured reel.
  void shareFeaturedReel() {
    _updateState(
      _state.copyWith(
        statusMessage: 'Sharing "${_state.featuredReel.title}" link...',
      ),
    );
  }

  /// Credits watch points once per reel after watching.
  bool claimWatchReward(String reelId, int points) {
    if (points <= 0 || _state.claimedRewardReelIds.contains(reelId)) {
      return false;
    }
    final updatedIds = Set<String>.from(_state.claimedRewardReelIds)
      ..add(reelId);
    _updateState(
      _state.copyWith(
        points: _state.points + points,
        claimedRewardReelIds: updatedIds,
        statusMessage: '+$points pts earned for watching!',
      ),
    );
    return true;
  }

  /// Validates and claims the highlighted offer once.
  bool claimOffer() {
    if (_state.offer.validDaysLeft <= 0) {
      _updateState(
        _state.copyWith(statusMessage: 'This offer has expired.'),
      );
      return false;
    }
    if (_state.offer.isClaimed) {
      _updateState(
        _state.copyWith(statusMessage: 'Offer already claimed!'),
      );
      return false;
    }
    _updateState(
      _state.copyWith(
        offer: _state.offer.copyWith(isClaimed: true),
        statusMessage: 'Claimed "${_state.offer.title}"!',
      ),
    );
    return true;
  }

  /// Validates and records a newly uploaded bill (+20 pts).
  bool submitBillUpload({
    required String storeName,
    required String amountText,
  }) {
    final error = validateBillUpload(
      storeName: storeName,
      amountText: amountText,
    );
    if (error != null) {
      _updateState(_state.copyWith(billUploadError: error));
      return false;
    }

    _updateState(
      _state.copyWith(
        billsUploaded: _state.billsUploaded + 1,
        points: _state.points + 20,
        clearBillUploadError: true,
        statusMessage: 'Bill from ${storeName.trim()} uploaded! +20 pts',
      ),
    );
    return true;
  }

  /// Clears any modal bill upload validation error when typing.
  void clearBillUploadError() {
    if (_state.billUploadError == null) return;
    _updateState(_state.copyWith(clearBillUploadError: true));
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(DashboardUiState next) {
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
