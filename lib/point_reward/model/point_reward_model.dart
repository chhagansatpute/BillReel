/// Represents an earning method card inside the 'How to earn' grid.
class EarnWayItem {
  const EarnWayItem({
    required this.id,
    required this.valueLabel,
    required this.title,
    this.isHighlighted = false,
  });

  final String id;
  final String valueLabel;
  final String title;
  final bool isHighlighted;

  /// Parses and validates an earn-way JSON object, returning `null` if invalid.
  static EarnWayItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final id = raw['id'];
    final valueLabel = raw['valueLabel'];
    final title = raw['title'];
    final isHighlighted = raw['isHighlighted'];

    if (id is! String || id.trim().isEmpty) return null;
    if (valueLabel is! String || valueLabel.trim().isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;

    return EarnWayItem(
      id: id.trim(),
      valueLabel: valueLabel.trim(),
      title: title.trim(),
      isHighlighted: isHighlighted is bool ? isHighlighted : false,
    );
  }
}

/// Represents a redeemable shopping coupon in the 'Redeem coupons' list.
class RewardCouponItem {
  const RewardCouponItem({
    required this.id,
    required this.valueLabel,
    required this.title,
    required this.requiredPoints,
  });

  final String id;
  final String valueLabel;
  final String title;
  final int requiredPoints;

  /// Parses and validates a coupon JSON object, returning `null` if invalid.
  static RewardCouponItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final id = raw['id'];
    final valueLabel = raw['valueLabel'];
    final title = raw['title'];
    final requiredRaw = raw['requiredPoints'];

    if (id is! String || id.trim().isEmpty) return null;
    if (valueLabel is! String || valueLabel.trim().isEmpty) return null;
    if (title is! String || title.trim().isEmpty) return null;
    if (requiredRaw is! num || requiredRaw <= 0) return null;

    return RewardCouponItem(
      id: id.trim(),
      valueLabel: valueLabel.trim(),
      title: title.trim(),
      requiredPoints: requiredRaw.round(),
    );
  }
}

/// Top-level JSON payload for [PointRewardScreen].
class PointRewardPayload {
  const PointRewardPayload({
    required this.balancePoints,
    required this.rank,
    required this.expiryMonths,
    required this.earnWays,
    required this.coupons,
  });

  final int balancePoints;
  final int rank;
  final int expiryMonths;
  final List<EarnWayItem> earnWays;
  final List<RewardCouponItem> coupons;

  /// Parses and validates the JSON payload, returning `null` if malformed.
  static PointRewardPayload? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final balanceRaw = raw['balancePoints'];
    final rankRaw = raw['rank'];
    final expiryRaw = raw['expiryMonths'];
    final earnWaysRaw = raw['earnWays'];
    final couponsRaw = raw['coupons'];

    if (balanceRaw is! num || balanceRaw < 0) return null;
    if (rankRaw is! num || rankRaw <= 0) return null;
    if (expiryRaw is! num || expiryRaw <= 0) return null;
    if (earnWaysRaw is! List<dynamic>) return null;
    if (couponsRaw is! List<dynamic>) return null;

    final parsedEarnWays = earnWaysRaw
        .map(EarnWayItem.tryFromJson)
        .whereType<EarnWayItem>()
        .toList(growable: false);
    final parsedCoupons = couponsRaw
        .map(RewardCouponItem.tryFromJson)
        .whereType<RewardCouponItem>()
        .toList(growable: false);

    if (earnWaysRaw.isNotEmpty && parsedEarnWays.isEmpty) return null;
    if (couponsRaw.isNotEmpty && parsedCoupons.isEmpty) return null;

    return PointRewardPayload(
      balancePoints: balanceRaw.round(),
      rank: rankRaw.round(),
      expiryMonths: expiryRaw.round(),
      earnWays: parsedEarnWays,
      coupons: parsedCoupons,
    );
  }
}

/// Immutable UI state managed by [PointRewardViewModel].
class PointRewardUiState {
  const PointRewardUiState({
    this.balancePoints = 0,
    this.rank = 42,
    this.expiryMonths = 12,
    this.earnWays = const <EarnWayItem>[],
    this.coupons = const <RewardCouponItem>[],
    this.showAllCoupons = false,
    this.redeemedCouponCodes = const <String>[],
    this.isLoading = false,
    this.errorMessage,
    this.statusMessage,
  });

  final int balancePoints;
  final int rank;
  final int expiryMonths;
  final List<EarnWayItem> earnWays;
  final List<RewardCouponItem> coupons;
  final bool showAllCoupons;
  final List<String> redeemedCouponCodes;
  final bool isLoading;
  final String? errorMessage;
  final String? statusMessage;

  int get redeemable50Count => balancePoints ~/ 100;

  String get balanceCaption {
    final noun = redeemable50Count == 1 ? 'coupon' : 'coupons';
    return 'Enough for $redeemable50Count $noun of ₹50. Points expire after $expiryMonths months of no activity.';
  }

  List<RewardCouponItem> get visibleCoupons {
    if (showAllCoupons || coupons.length <= 2) {
      return coupons;
    }
    return coupons.take(2).toList(growable: false);
  }

  PointRewardUiState copyWith({
    int? balancePoints,
    int? rank,
    int? expiryMonths,
    List<EarnWayItem>? earnWays,
    List<RewardCouponItem>? coupons,
    bool? showAllCoupons,
    List<String>? redeemedCouponCodes,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return PointRewardUiState(
      balancePoints: balancePoints ?? this.balancePoints,
      rank: rank ?? this.rank,
      expiryMonths: expiryMonths ?? this.expiryMonths,
      earnWays: earnWays ?? this.earnWays,
      coupons: coupons ?? this.coupons,
      showAllCoupons: showAllCoupons ?? this.showAllCoupons,
      redeemedCouponCodes: redeemedCouponCodes ?? this.redeemedCouponCodes,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
