import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';

/// Bottom navigation tabs for [DashboardScreen].
enum DashboardTab { home, offers, rewards, profile }

/// Video reel data model including a playable demo URL.
class ReelVideoItem {
  const ReelVideoItem({
    required this.id,
    required this.title,
    required this.metaText,
    required this.category,
    required this.durationLabel,
    required this.videoUrl,
    required this.thumbnailColor,
    this.isSponsored = false,
    this.matchBadgeText,
    this.rewardPoints = 0,
    this.isLiked = false,
  });

  final String id;
  final String title;
  final String metaText;
  final String category;
  final String durationLabel;
  final String videoUrl;
  final Color thumbnailColor;
  final bool isSponsored;
  final String? matchBadgeText;
  final int rewardPoints;
  final bool isLiked;

  ReelVideoItem copyWith({bool? isLiked}) {
    return ReelVideoItem(
      id: id,
      title: title,
      metaText: metaText,
      category: category,
      durationLabel: durationLabel,
      videoUrl: videoUrl,
      thumbnailColor: thumbnailColor,
      isSponsored: isSponsored,
      matchBadgeText: matchBadgeText,
      rewardPoints: rewardPoints,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

/// Offer banner model displayed below the featured reel.
class OfferItem {
  const OfferItem({
    required this.id,
    required this.title,
    required this.validDaysLeft,
    this.isClaimed = false,
  });

  final String id;
  final String title;
  final int validDaysLeft;
  final bool isClaimed;

  String get validityLabel => validDaysLeft > 0
      ? 'Valid for $validDaysLeft more ${validDaysLeft == 1 ? 'day' : 'days'}'
      : 'Offer expired';

  OfferItem copyWith({bool? isClaimed}) {
    return OfferItem(
      id: id,
      title: title,
      validDaysLeft: validDaysLeft,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}

/// Default static content and demo video URLs for [DashboardScreen].
class DashboardScreenData {
  const DashboardScreenData({
    required this.brandName,
    required this.categories,
    required this.billsTitle,
    required this.uploadLabel,
    required this.initialPoints,
    required this.initialBillsUploaded,
    required this.maxBillsPerMonth,
    required this.featuredReel,
    required this.offer,
    required this.gridReels,
  });

  final String brandName;
  final List<String> categories;
  final String billsTitle;
  final String uploadLabel;
  final int initialPoints;
  final int initialBillsUploaded;
  final int maxBillsPerMonth;
  final ReelVideoItem featuredReel;
  final OfferItem offer;
  final List<ReelVideoItem> gridReels;

  static const DashboardScreenData initial = DashboardScreenData(
    brandName: 'BillReel',
    categories: ['All', 'Grocery', 'Electronics', 'Clothing', 'Beauty'],
    billsTitle: 'Bills this month',
    uploadLabel: 'Upload',
    initialPoints: 250,
    initialBillsUploaded: 7,
    maxBillsPerMonth: 10,
    featuredReel: ReelVideoItem(
      id: 'featured_grocery_1',
      title: 'Weekly grocery savers',
      metaText: '[Brand name] · 0:45 · Watch 30 sec for +5 pts',
      category: 'Grocery',
      durationLabel: '0:45',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      thumbnailColor: AppColor.ink,
      isSponsored: true,
      matchBadgeText: 'Matches your grocery bills',
      rewardPoints: 5,
    ),
    offer: OfferItem(
      id: 'offer_grocery_50',
      title: 'Flat ₹50 off on groceries',
      validDaysLeft: 3,
    ),
    gridReels: [
      ReelVideoItem(
        id: 'reel_electronics_1',
        title: 'Top 5 gadgets under ₹2,000',
        metaText: 'Electronics · 0:38',
        category: 'Electronics',
        durationLabel: '0:38',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
        thumbnailColor: AppColor.primary,
        rewardPoints: 5,
      ),
      ReelVideoItem(
        id: 'reel_clothing_1',
        title: 'Festive outfit haul review',
        metaText: 'Clothing · 0:52',
        category: 'Clothing',
        durationLabel: '0:52',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
        thumbnailColor: AppColor.ink,
        rewardPoints: 5,
      ),
    ],
  );
}

/// Immutable UI state managed by [DashboardViewModel].
class DashboardUiState {
  const DashboardUiState({
    required this.points,
    required this.billsUploaded,
    required this.maxBillsPerMonth,
    required this.selectedCategory,
    required this.selectedTab,
    required this.hasUnreadNotifications,
    required this.featuredReel,
    required this.gridReels,
    required this.offer,
    this.isFeaturedPlaying = false,
    this.claimedRewardReelIds = const <String>{},
    this.billUploadError,
    this.statusMessage,
  });

  final int points;
  final int billsUploaded;
  final int maxBillsPerMonth;
  final String selectedCategory;
  final DashboardTab selectedTab;
  final bool hasUnreadNotifications;
  final ReelVideoItem featuredReel;
  final List<ReelVideoItem> gridReels;
  final OfferItem offer;
  final bool isFeaturedPlaying;
  final Set<String> claimedRewardReelIds;
  final String? billUploadError;
  final String? statusMessage;

  double get billsProgress =>
      maxBillsPerMonth <= 0 ? 0 : (billsUploaded / maxBillsPerMonth).clamp(0, 1);

  bool get canUploadMoreBills => billsUploaded < maxBillsPerMonth;

  DashboardUiState copyWith({
    int? points,
    int? billsUploaded,
    int? maxBillsPerMonth,
    String? selectedCategory,
    DashboardTab? selectedTab,
    bool? hasUnreadNotifications,
    ReelVideoItem? featuredReel,
    List<ReelVideoItem>? gridReels,
    OfferItem? offer,
    bool? isFeaturedPlaying,
    Set<String>? claimedRewardReelIds,
    String? billUploadError,
    bool clearBillUploadError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return DashboardUiState(
      points: points ?? this.points,
      billsUploaded: billsUploaded ?? this.billsUploaded,
      maxBillsPerMonth: maxBillsPerMonth ?? this.maxBillsPerMonth,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedTab: selectedTab ?? this.selectedTab,
      hasUnreadNotifications:
          hasUnreadNotifications ?? this.hasUnreadNotifications,
      featuredReel: featuredReel ?? this.featuredReel,
      gridReels: gridReels ?? this.gridReels,
      offer: offer ?? this.offer,
      isFeaturedPlaying: isFeaturedPlaying ?? this.isFeaturedPlaying,
      claimedRewardReelIds: claimedRewardReelIds ?? this.claimedRewardReelIds,
      billUploadError: clearBillUploadError
          ? null
          : (billUploadError ?? this.billUploadError),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
