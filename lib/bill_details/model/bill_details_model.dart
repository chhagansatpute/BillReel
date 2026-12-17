import '../../my_bills/model/my_bills_model.dart';

/// Represents an itemized purchase row inside a receipt.
class BillLineItem {
  const BillLineItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  final String name;
  final int quantity;
  final int price;

  String get formattedPrice => formatIndianRupees(price);

  /// Parses and validates a line item JSON object, returning `null` if invalid.
  static BillLineItem? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final name = raw['name'];
    final quantityRaw = raw['quantity'];
    final priceRaw = raw['price'];

    if (name is! String || name.trim().isEmpty) return null;
    if (quantityRaw is! num || quantityRaw <= 0) return null;
    if (priceRaw is! num || priceRaw <= 0) return null;

    return BillLineItem(
      name: name.trim(),
      quantity: quantityRaw.round(),
      price: priceRaw.round(),
    );
  }
}

/// Detailed receipt metadata and itemized breakdown for [BillDetailsScreen].
class BillDetailInfo {
  const BillDetailInfo({
    required this.billNumber,
    required this.storeName,
    required this.paymentMode,
    required this.reviewNote,
    required this.lineItems,
  });

  final String billNumber;
  final String storeName;
  final String paymentMode;
  final String reviewNote;
  final List<BillLineItem> lineItems;

  /// Parses and validates a bill details JSON object, returning `null` if invalid.
  static BillDetailInfo? tryFromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;

    final billNumber = raw['billNumber'];
    final storeName = raw['storeName'];
    final paymentMode = raw['paymentMode'];
    final reviewNote = raw['reviewNote'];
    final itemsRaw = raw['lineItems'];

    if (billNumber is! String || billNumber.trim().isEmpty) return null;
    if (storeName is! String || storeName.trim().isEmpty) return null;
    if (paymentMode is! String || paymentMode.trim().isEmpty) return null;
    if (reviewNote is! String || reviewNote.trim().isEmpty) return null;
    if (itemsRaw is! List<dynamic>) return null;

    final parsedItems = itemsRaw
        .map(BillLineItem.tryFromJson)
        .whereType<BillLineItem>()
        .toList(growable: false);

    if (itemsRaw.isNotEmpty && parsedItems.isEmpty) return null;

    return BillDetailInfo(
      billNumber: billNumber.trim(),
      storeName: storeName.trim(),
      paymentMode: paymentMode.trim(),
      reviewNote: reviewNote.trim(),
      lineItems: parsedItems,
    );
  }

  /// Generates clean fallback details for newly uploaded bills not in demo JSON.
  factory BillDetailInfo.fallbackFor(BillRecordItem bill) {
    final defaultNote = switch (bill.status) {
      BillStatus.approved => 'Bill verified and ${bill.points} points credited.',
      BillStatus.pending => 'Review usually completes within 24 hours.',
      BillStatus.rejected =>
        'Bill not readable — please upload a clearer receipt.',
    };
    return BillDetailInfo(
      billNumber: '#${bill.id.toUpperCase()}',
      storeName: '${bill.category} Store',
      paymentMode: 'UPI',
      reviewNote: defaultNote,
      lineItems: [
        BillLineItem(
          name: '${bill.category} Purchase',
          quantity: 1,
          price: bill.amount,
        ),
      ],
    );
  }

  BillDetailInfo copyWith({String? reviewNote}) {
    return BillDetailInfo(
      billNumber: billNumber,
      storeName: storeName,
      paymentMode: paymentMode,
      reviewNote: reviewNote ?? this.reviewNote,
      lineItems: lineItems,
    );
  }
}

/// Formats integer rupees using Indian grouping (e.g. `1240` -> `₹1,240`).
String formatIndianRupees(int amount) {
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

/// Immutable UI state managed by [BillDetailsViewModel].
class BillDetailsUiState {
  const BillDetailsUiState({
    required this.bill,
    this.detail,
    this.isLoading = false,
    this.hasResubmitted = false,
    this.errorMessage,
    this.formErrorMessage,
    this.statusMessage,
  });

  final BillRecordItem bill;
  final BillDetailInfo? detail;
  final bool isLoading;
  final bool hasResubmitted;
  final String? errorMessage;
  final String? formErrorMessage;
  final String? statusMessage;

  BillDetailsUiState copyWith({
    BillRecordItem? bill,
    BillDetailInfo? detail,
    bool? isLoading,
    bool? hasResubmitted,
    String? errorMessage,
    bool clearError = false,
    String? formErrorMessage,
    bool clearFormError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return BillDetailsUiState(
      bill: bill ?? this.bill,
      detail: detail ?? this.detail,
      isLoading: isLoading ?? this.isLoading,
      hasResubmitted: hasResubmitted ?? this.hasResubmitted,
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
