/// Status badge displayed on the detected bill card.
enum BillScanStatus {
  scanOk,
  needsReview,
  invalid;

  String get label {
    switch (this) {
      case BillScanStatus.scanOk:
        return 'Scan OK';
      case BillScanStatus.needsReview:
        return 'Needs review';
      case BillScanStatus.invalid:
        return 'Unclear scan';
    }
  }

  static BillScanStatus fromJson(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'needsreview':
      case 'needs_review':
        return BillScanStatus.needsReview;
      case 'invalid':
        return BillScanStatus.invalid;
      case 'scanok':
      case 'scan_ok':
      default:
        return BillScanStatus.scanOk;
    }
  }
}

/// Per-category monthly upload limit and usage.
class CategoryQuota {
  const CategoryQuota({
    required this.name,
    required this.used,
    required this.maxLimit,
  });

  factory CategoryQuota.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?)?.trim() ?? '';
    final used = json['used'] as int?;
    final maxLimit = json['maxLimit'] as int?;
    if (name.isEmpty || used == null || maxLimit == null || maxLimit <= 0) {
      throw const FormatException('Invalid category quota entry.');
    }
    return CategoryQuota(
      name: name,
      used: used.clamp(0, maxLimit),
      maxLimit: maxLimit,
    );
  }

  final String name;
  final int used;
  final int maxLimit;

  bool get isFull => used >= maxLimit;

  String get chipLabel =>
      isFull ? '$name $used/$maxLimit full' : '$name $used/$maxLimit';

  CategoryQuota copyWith({
    String? name,
    int? used,
    int? maxLimit,
  }) {
    return CategoryQuota(
      name: name ?? this.name,
      used: used ?? this.used,
      maxLimit: maxLimit ?? this.maxLimit,
    );
  }
}

/// Extracted bill fields shown in the Detected from your bill section.
class DetectedBillData {
  const DetectedBillData({
    required this.amount,
    required this.billDate,
    required this.itemsFound,
    required this.scanStatus,
    this.storeName = 'BillReel Mart',
    this.imagePath,
  });

  factory DetectedBillData.fromJson(Map<String, dynamic> json) {
    final amount = json['amount'] as int?;
    final billDate = (json['billDate'] as String?)?.trim() ?? '';
    final itemsFound = json['itemsFound'] as int?;
    if (amount == null || billDate.isEmpty || itemsFound == null) {
      throw const FormatException('Invalid detected bill payload.');
    }
    return DetectedBillData(
      amount: amount,
      billDate: billDate,
      itemsFound: itemsFound,
      scanStatus: BillScanStatus.fromJson(json['scanStatus'] as String?),
      storeName: (json['storeName'] as String?)?.trim().isNotEmpty == true
          ? (json['storeName'] as String).trim()
          : 'BillReel Mart',
      imagePath: json['imagePath'] as String?,
    );
  }

  final int amount;
  final String billDate;
  final int itemsFound;
  final BillScanStatus scanStatus;
  final String storeName;
  final String? imagePath;

  bool get hasPhoto => imagePath != null && imagePath!.trim().isNotEmpty;

  String get formattedAmount {
    final digits = amount.toString();
    if (digits.length <= 3) return '₹$digits';
    final prefix = digits.substring(0, digits.length - 3);
    final suffix = digits.substring(digits.length - 3);
    return '₹$prefix,$suffix';
  }

  DetectedBillData copyWith({
    int? amount,
    String? billDate,
    int? itemsFound,
    BillScanStatus? scanStatus,
    String? storeName,
    String? imagePath,
    bool clearImagePath = false,
  }) {
    return DetectedBillData(
      amount: amount ?? this.amount,
      billDate: billDate ?? this.billDate,
      itemsFound: itemsFound ?? this.itemsFound,
      scanStatus: scanStatus ?? this.scanStatus,
      storeName: storeName ?? this.storeName,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
    );
  }
}

/// Result returned when a bill is submitted from [BillUploadScreen].
class BillUploadResult {
  const BillUploadResult({
    required this.storeName,
    required this.amount,
    required this.category,
    required this.pointsEarned,
  });

  final String storeName;
  final int amount;
  final String category;
  final int pointsEarned;
}

/// Immutable UI state consumed by [BillUploadScreen].
class BillUploadUiState {
  const BillUploadUiState({
    this.isLoading = true,
    this.appName = 'BillReel',
    this.headerTitle = 'Upload a bill',
    this.quotaUsed = 7,
    this.quotaLimit = 10,
    this.quotaResetNote =
        'Resets on the 1st. Maximum 2 bills per category.',
    this.rewardPoints = 20,
    this.categories = const <CategoryQuota>[],
    this.selectedCategory = 'Grocery',
    this.detectedBill = const DetectedBillData(
      amount: 1240,
      billDate: '28 Nov 2026',
      itemsFound: 12,
      scanStatus: BillScanStatus.scanOk,
    ),
    this.isLiveScanActive = false,
    this.isPickingImage = false,
    this.isSubmitting = false,
    this.submittedSuccess = false,
    this.errorMessage,
    this.statusMessage,
  });

  final bool isLoading;
  final String appName;
  final String headerTitle;
  final int quotaUsed;
  final int quotaLimit;
  final String quotaResetNote;
  final int rewardPoints;
  final List<CategoryQuota> categories;
  final String selectedCategory;
  final DetectedBillData detectedBill;
  final bool isLiveScanActive;
  final bool isPickingImage;
  final bool isSubmitting;
  final bool submittedSuccess;
  final String? errorMessage;
  final String? statusMessage;

  double get quotaProgress =>
      quotaLimit <= 0 ? 0.0 : (quotaUsed / quotaLimit).clamp(0.0, 1.0);

  String get quotaUsageLabel => '$quotaUsed of $quotaLimit used';

  bool get isQuotaFull => quotaUsed >= quotaLimit;

  CategoryQuota? get activeCategoryQuota {
    for (final cat in categories) {
      if (cat.name == selectedCategory) return cat;
    }
    return null;
  }

  bool get isSelectedCategoryFull => activeCategoryQuota?.isFull ?? false;

  BillUploadUiState copyWith({
    bool? isLoading,
    String? appName,
    String? headerTitle,
    int? quotaUsed,
    int? quotaLimit,
    String? quotaResetNote,
    int? rewardPoints,
    List<CategoryQuota>? categories,
    String? selectedCategory,
    DetectedBillData? detectedBill,
    bool? isLiveScanActive,
    bool? isPickingImage,
    bool? isSubmitting,
    bool? submittedSuccess,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return BillUploadUiState(
      isLoading: isLoading ?? this.isLoading,
      appName: appName ?? this.appName,
      headerTitle: headerTitle ?? this.headerTitle,
      quotaUsed: quotaUsed ?? this.quotaUsed,
      quotaLimit: quotaLimit ?? this.quotaLimit,
      quotaResetNote: quotaResetNote ?? this.quotaResetNote,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      detectedBill: detectedBill ?? this.detectedBill,
      isLiveScanActive: isLiveScanActive ?? this.isLiveScanActive,
      isPickingImage: isPickingImage ?? this.isPickingImage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submittedSuccess: submittedSuccess ?? this.submittedSuccess,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
    );
  }
}
