/// Menu item types shown on [ProfileScreen].
enum ProfileMenuType {
  bills,
  reviews,
  channel,
  leaderboard,
  referFriend,
  notifications,
}

/// User profile summary data model for [ProfileScreen].
class ProfileUserData {
  const ProfileUserData({
    required this.fullName,
    required this.phoneNumber,
    required this.city,
    required this.billsUploaded,
    required this.maxBillsPerMonth,
    required this.points,
    required this.reviewsCount,
    required this.videosCount,
    required this.unreadNotifications,
    required this.referBonusPoints,
    this.rank = 42,
  });

  final String fullName;
  final String phoneNumber;
  final String city;
  final int billsUploaded;
  final int maxBillsPerMonth;
  final int points;
  final int reviewsCount;
  final int videosCount;
  final int unreadNotifications;
  final int referBonusPoints;
  final int rank;

  static const ProfileUserData initial = ProfileUserData(
    fullName: 'Subodh Patil',
    phoneNumber: '9876543210',
    city: 'Pune',
    billsUploaded: 8,
    maxBillsPerMonth: 10,
    points: 250,
    reviewsCount: 12,
    videosCount: 4,
    unreadNotifications: 2,
    referBonusPoints: 50,
  );

  /// First uppercase character of [fullName] for the circular avatar.
  String get avatarInitial {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'U';
    return trimmed[0].toUpperCase();
  }

  /// Formats phone number and city as `+91 98765 43210 · Pune`.
  String get formattedPhoneAndCity {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final formattedPhone = digits.length == 10
        ? '+91 ${digits.substring(0, 5)} ${digits.substring(5)}'
        : '+91 $digits';
    return '$formattedPhone · ${city.trim()}';
  }

  ProfileUserData copyWith({
    String? fullName,
    String? phoneNumber,
    String? city,
    int? billsUploaded,
    int? maxBillsPerMonth,
    int? points,
    int? reviewsCount,
    int? videosCount,
    int? unreadNotifications,
    int? referBonusPoints,
    int? rank,
  }) {
    return ProfileUserData(
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      city: city ?? this.city,
      billsUploaded: billsUploaded ?? this.billsUploaded,
      maxBillsPerMonth: maxBillsPerMonth ?? this.maxBillsPerMonth,
      points: points ?? this.points,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      videosCount: videosCount ?? this.videosCount,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      referBonusPoints: referBonusPoints ?? this.referBonusPoints,
      rank: rank ?? this.rank,
    );
  }
}

/// Static copy constants for [ProfileScreen].
class ProfileScreenData {
  const ProfileScreenData({
    required this.headerTitle,
    required this.editButtonLabel,
    required this.billsStatLabel,
    required this.pointsStatLabel,
    required this.reviewsStatLabel,
    required this.adsTitle,
    required this.adsSubtitle,
    required this.privacyButtonLabel,
  });

  final String headerTitle;
  final String editButtonLabel;
  final String billsStatLabel;
  final String pointsStatLabel;
  final String reviewsStatLabel;
  final String adsTitle;
  final String adsSubtitle;
  final String privacyButtonLabel;

  static const ProfileScreenData initial = ProfileScreenData(
    headerTitle: 'Profile',
    editButtonLabel: 'Edit',
    billsStatLabel: 'Bills uploaded',
    pointsStatLabel: 'Points',
    reviewsStatLabel: 'Reviews',
    adsTitle: 'Show personalised ads',
    adsSubtitle: 'Use my bill categories for offers',
    privacyButtonLabel: 'Privacy and security settings',
  );
}

/// Immutable UI state managed by [ProfileViewModel].
class ProfileUiState {
  const ProfileUiState({
    required this.user,
    this.showPersonalisedAds = true,
    this.referredPhones = const <String>{},
    this.editNameError,
    this.editPhoneError,
    this.editCityError,
    this.referPhoneError,
    this.statusMessage,
  });

  final ProfileUserData user;
  final bool showPersonalisedAds;
  final Set<String> referredPhones;
  final String? editNameError;
  final String? editPhoneError;
  final String? editCityError;
  final String? referPhoneError;
  final String? statusMessage;

  ProfileUiState copyWith({
    ProfileUserData? user,
    bool? showPersonalisedAds,
    Set<String>? referredPhones,
    String? editNameError,
    bool clearEditNameError = false,
    String? editPhoneError,
    bool clearEditPhoneError = false,
    String? editCityError,
    bool clearEditCityError = false,
    String? referPhoneError,
    bool clearReferPhoneError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return ProfileUiState(
      user: user ?? this.user,
      showPersonalisedAds: showPersonalisedAds ?? this.showPersonalisedAds,
      referredPhones: referredPhones ?? this.referredPhones,
      editNameError: clearEditNameError
          ? null
          : (editNameError ?? this.editNameError),
      editPhoneError: clearEditPhoneError
          ? null
          : (editPhoneError ?? this.editPhoneError),
      editCityError: clearEditCityError
          ? null
          : (editCityError ?? this.editCityError),
      referPhoneError: clearReferPhoneError
          ? null
          : (referPhoneError ?? this.referPhoneError),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
