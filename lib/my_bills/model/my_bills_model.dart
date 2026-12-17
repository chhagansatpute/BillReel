/// Review statuses for uploaded bills.
enum BillStatus { approved, pending, rejected }

/// Filter chips shown on [MyBillsScreen].
enum BillFilter { all, approved, pending, rejected }

/// Single uploaded bill record parsed and validated from JSON.
class BillRecordItem {
  const BillRecordItem({
    required this.id,
    required this.category,
    required this.amount,
    required this.dateLabel,
    required this.detailLabel,
    required this.status,
    required this.points,
  });

  final String id;
  final String category;
  final int amount;
  final String dateLabel;
  final String detailLabel;
  final BillStatus status;
  final int points;

  static const Map<String, BillStatus> _statusMap = {
    'approved': BillStatus.approved,
    'pending': BillStatus.pending,
    'rejected': BillStatus.rejected,
  };

  /// Parses and validates a bill JSON object, returning `null` if malformed.
  static BillRecordItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final id = raw['id'];
    final category = raw['category'];
    final amountRaw = raw['amount'];
    final dateLabel = raw['dateLabel'];
    final detailLabel = raw['detailLabel'];
    final statusRaw = raw['status'];
    final pointsRaw = raw['points'];

    if (id is! String || id.trim().isEmpty) return null;
    if (category is! String || category.trim().isEmpty) return null;
    if (amountRaw is! num || amountRaw <= 0) return null;
    if (dateLabel is! String || dateLabel.trim().isEmpty) return null;
    if (detailLabel is! String || detailLabel.trim().isEmpty) return null;
    if (statusRaw is! String || !_statusMap.containsKey(statusRaw)) return null;
    if (pointsRaw is! num || pointsRaw < 0) return null;

    return BillRecordItem(
      id: id.trim(),
      category: category.trim(),
      amount: amountRaw.round(),
      dateLabel: dateLabel.trim(),
      detailLabel: detailLabel.trim(),
      status: _statusMap[statusRaw]!,
      points: pointsRaw.round(),
    );
  }

  /// Formats [amount] with Indian rupee symbol and grouping (e.g. `₹1,240`).
  String get formattedAmount {
    final digits = amount.toString();
    if (digits.length <= 3) {
      return '₹$digits';
    }
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (remaining.length > 2) {
      groups.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      groups.insert(0, remaining);
    }
    return '₹${groups.join(',')},$lastThree';
  }

  String get title => '$category · $formattedAmount';

  String get subtitle => '$dateLabel · $detailLabel';

  String get statusLabel => switch (status) {
    BillStatus.approved => 'Approved',
    BillStatus.pending => 'Pending review',
    BillStatus.rejected => 'Rejected',
  };

  String get pointsPillLabel => points > 0 ? '+$points' : '0';

  BillRecordItem copyWith({
    String? category,
    int? amount,
    String? dateLabel,
    String? detailLabel,
    BillStatus? status,
    int? points,
  }) {
    return BillRecordItem(
      id: id,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      dateLabel: dateLabel ?? this.dateLabel,
      detailLabel: detailLabel ?? this.detailLabel,
      status: status ?? this.status,
      points: points ?? this.points,
    );
  }
}

/// Top-level JSON payload for [MyBillsScreen].
class MyBillsPayload {
  const MyBillsPayload({
    required this.uploadedThisMonth,
    required this.maxBillsPerMonth,
    required this.pointsFromBills,
    required this.bills,
  });

  final int uploadedThisMonth;
  final int maxBillsPerMonth;
  final int pointsFromBills;
  final List<BillRecordItem> bills;

  /// Parses and validates the JSON payload, returning `null` if invalid.
  static MyBillsPayload? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final uploadedRaw = raw['uploadedThisMonth'];
    final maxRaw = raw['maxBillsPerMonth'];
    final pointsRaw = raw['pointsFromBills'];
    final billsRaw = raw['bills'];

    if (uploadedRaw is! num || uploadedRaw < 0) return null;
    if (maxRaw is! num || maxRaw <= 0) return null;
    if (pointsRaw is! num || pointsRaw < 0) return null;
    if (billsRaw is! List<dynamic>) return null;

    final parsedBills = billsRaw
        .map(BillRecordItem.tryFromJson)
        .whereType<BillRecordItem>()
        .toList(growable: false);

    if (billsRaw.isNotEmpty && parsedBills.isEmpty) return null;

    return MyBillsPayload(
      uploadedThisMonth: uploadedRaw.round(),
      maxBillsPerMonth: maxRaw.round(),
      pointsFromBills: pointsRaw.round(),
      bills: parsedBills,
    );
  }
}

/// Immutable UI state managed by [MyBillsViewModel].
class MyBillsUiState {
  const MyBillsUiState({
    this.uploadedThisMonth = 0,
    this.maxBillsPerMonth = 10,
    this.pointsFromBills = 0,
    this.bills = const <BillRecordItem>[],
    this.selectedFilter = BillFilter.all,
    this.isLoading = false,
    this.errorMessage,
    this.formErrorMessage,
    this.statusMessage,
  });

  final int uploadedThisMonth;
  final int maxBillsPerMonth;
  final int pointsFromBills;
  final List<BillRecordItem> bills;
  final BillFilter selectedFilter;
  final bool isLoading;
  final String? errorMessage;
  final String? formErrorMessage;
  final String? statusMessage;

  List<BillRecordItem> get filteredBills {
    return switch (selectedFilter) {
      BillFilter.all => bills,
      BillFilter.approved =>
        bills.where((b) => b.status == BillStatus.approved).toList(),
      BillFilter.pending =>
        bills.where((b) => b.status == BillStatus.pending).toList(),
      BillFilter.rejected =>
        bills.where((b) => b.status == BillStatus.rejected).toList(),
    };
  }

  MyBillsUiState copyWith({
    int? uploadedThisMonth,
    int? maxBillsPerMonth,
    int? pointsFromBills,
    List<BillRecordItem>? bills,
    BillFilter? selectedFilter,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? formErrorMessage,
    bool clearFormError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return MyBillsUiState(
      uploadedThisMonth: uploadedThisMonth ?? this.uploadedThisMonth,
      maxBillsPerMonth: maxBillsPerMonth ?? this.maxBillsPerMonth,
      pointsFromBills: pointsFromBills ?? this.pointsFromBills,
      bills: bills ?? this.bills,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      formErrorMessage: clearFormError
          ? null
          : (formErrorMessage ?? this.formErrorMessage),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
