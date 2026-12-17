import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../model/bill_upload_model.dart';

typedef BillJsonLoader = Future<String> Function();
typedef BillImagePickerFn = Future<String?> Function(ImageSource source);

/// ViewModel managing BillReel bill upload quotas, scanning, image picking, and validation.
class BillUploadViewModel extends ChangeNotifier {
  BillUploadViewModel({
    BillJsonLoader? loadJsonString,
    BillImagePickerFn? pickImagePath,
    int? initialQuotaUsed,
    bool autoLoad = true,
  })  : _loadJsonString = loadJsonString ?? _defaultJsonLoader,
        _pickImagePath = pickImagePath ?? _defaultImagePicker,
        _initialQuotaUsed = initialQuotaUsed {
    if (loadJsonString == null) {
      _state = _buildSeededState(initialQuotaUsed);
    }
    if (autoLoad) {
      loadDemoData();
    }
  }

  static BillUploadUiState _buildSeededState(int? initialQuotaUsed) {
    const categories = <CategoryQuota>[
      CategoryQuota(name: 'Grocery', used: 1, maxLimit: 2),
      CategoryQuota(name: 'Electronics', used: 0, maxLimit: 2),
      CategoryQuota(name: 'Clothing', used: 2, maxLimit: 2),
      CategoryQuota(name: 'Beauty', used: 0, maxLimit: 2),
    ];
    const limit = 10;
    final used = (initialQuotaUsed ?? 7).clamp(0, limit);
    return BillUploadUiState(
      isLoading: false,
      quotaUsed: used,
      quotaLimit: limit,
      categories: categories,
      selectedCategory: 'Grocery',
      detectedBill: const DetectedBillData(
        amount: 1240,
        billDate: '28 Nov 2026',
        itemsFound: 12,
        scanStatus: BillScanStatus.scanOk,
        storeName: 'BillReel Fresh Mart',
      ),
      errorMessage: used >= limit
          ? 'Monthly limit reached ($used of $limit used). You cannot upload more than $limit bills this month.'
          : null,
    );
  }

  static Future<String> _defaultJsonLoader() =>
      rootBundle.loadString('assets/data/bill_upload_demo.json');

  static Future<String?> _defaultImagePicker(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    return picked?.path;
  }

  final BillJsonLoader _loadJsonString;
  final BillImagePickerFn _pickImagePath;
  final int? _initialQuotaUsed;

  BillUploadUiState _state = const BillUploadUiState();
  bool _isDisposed = false;

  BillUploadUiState get state => _state;

  /// Loads and validates demo quota and detected bill JSON payload.
  Future<void> loadDemoData() async {
    _updateState(_state.copyWith(isLoading: true, clearErrorMessage: true));
    try {
      final raw = await _loadJsonString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Bill upload JSON must be an object.');
      }

      final appName = (decoded['appName'] as String?)?.trim() ?? '';
      final headerTitle = (decoded['headerTitle'] as String?)?.trim() ?? '';
      final quotaUsed = decoded['quotaUsed'] as int?;
      final quotaLimit = decoded['quotaLimit'] as int?;
      final quotaResetNote =
          (decoded['quotaResetNote'] as String?)?.trim() ?? '';
      final rewardPoints = decoded['rewardPoints'] as int?;
      final rawCategories = decoded['categories'];
      final rawDetected = decoded['detectedBill'];

      if (appName.isEmpty ||
          headerTitle.isEmpty ||
          quotaUsed == null ||
          quotaLimit == null ||
          quotaLimit <= 0 ||
          quotaUsed < 0 ||
          rewardPoints == null ||
          rewardPoints <= 0 ||
          rawCategories is! List ||
          rawCategories.isEmpty ||
          rawDetected is! Map<String, dynamic>) {
        throw const FormatException('Missing required bill upload fields.');
      }

      final categories = rawCategories
          .whereType<Map<String, dynamic>>()
          .map(CategoryQuota.fromJson)
          .toList(growable: false);
      if (categories.isEmpty) {
        throw const FormatException('No valid categories found in JSON.');
      }

      final detectedBill = DetectedBillData.fromJson(rawDetected);
      final preferredCategory =
          (decoded['selectedCategory'] as String?)?.trim() ?? '';
      final selectedCategory = categories.any((c) => c.name == preferredCategory)
          ? preferredCategory
          : categories.first.name;

      final clampedQuota = (_initialQuotaUsed ?? quotaUsed).clamp(0, quotaLimit);
      final limitError = clampedQuota >= quotaLimit
          ? 'Monthly limit reached ($clampedQuota of $quotaLimit used). You cannot upload more than $quotaLimit bills this month.'
          : null;

      _updateState(
        BillUploadUiState(
          isLoading: false,
          appName: appName,
          headerTitle: headerTitle,
          quotaUsed: clampedQuota,
          quotaLimit: quotaLimit,
          quotaResetNote: quotaResetNote.isNotEmpty
              ? quotaResetNote
              : 'Resets on the 1st. Maximum 2 bills per category.',
          rewardPoints: rewardPoints,
          categories: List.unmodifiable(categories),
          selectedCategory: selectedCategory,
          detectedBill: detectedBill,
          errorMessage: limitError,
        ),
      );
    } catch (error) {
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: error is FormatException
              ? error.message
              : 'Unable to load bill upload data.',
        ),
      );
    }
  }

  /// Selects a category chip or dropdown option and validates quota.
  void selectCategory(String categoryName) {
    final exists = _state.categories.any((c) => c.name == categoryName);
    if (!exists) return;

    if (_state.isQuotaFull) {
      _updateState(
        _state.copyWith(
          selectedCategory: categoryName,
          errorMessage:
              'Monthly limit reached (${_state.quotaUsed} of ${_state.quotaLimit} used). You cannot upload more than ${_state.quotaLimit} bills this month.',
        ),
      );
      return;
    }

    final cat = _state.categories.firstWhere((c) => c.name == categoryName);
    _updateState(
      _state.copyWith(
        selectedCategory: categoryName,
        errorMessage: cat.isFull
            ? '${cat.name} monthly limit (${cat.used}/${cat.maxLimit}) is full. Choose another category.'
            : null,
        clearErrorMessage: !cat.isFull,
      ),
    );
  }

  /// Picks a bill photo from Gallery using [ImagePicker].
  Future<void> pickBillFromGallery() => _pickBill(ImageSource.gallery);

  /// Captures a bill photo from Camera using [ImagePicker].
  Future<void> captureBillFromCamera() => _pickBill(ImageSource.camera);

  Future<void> _pickBill(ImageSource source) async {
    if (_state.isQuotaFull) {
      _updateState(
        _state.copyWith(
          errorMessage:
              'Monthly limit reached (${_state.quotaUsed} of ${_state.quotaLimit} used). You cannot upload more than ${_state.quotaLimit} bills this month.',
        ),
      );
      return;
    }
    if (_state.isPickingImage) return;
    _updateState(_state.copyWith(isPickingImage: true, clearErrorMessage: true));

    try {
      final path = await _pickImagePath(source);
      if (path == null || path.trim().isEmpty) {
        _updateState(_state.copyWith(isPickingImage: false));
        return;
      }
      _updateState(
        _state.copyWith(
          isPickingImage: false,
          detectedBill: _state.detectedBill.copyWith(
            imagePath: path,
            scanStatus: BillScanStatus.scanOk,
          ),
          statusMessage: 'Bill photo attached and scanned cleanly.',
        ),
      );
    } on MissingPluginException {
      _updateState(
        _state.copyWith(
          isPickingImage: false,
          detectedBill: _state.detectedBill.copyWith(
            scanStatus: BillScanStatus.scanOk,
          ),
          statusMessage: 'Bill frame scanned in demo mode.',
        ),
      );
    } catch (_) {
      _updateState(
        _state.copyWith(
          isPickingImage: false,
          errorMessage: 'Could not access photo source. Please try again.',
        ),
      );
    }
  }

  /// Removes attached receipt image preview while keeping demo scan editable.
  void removePickedPhoto() {
    _updateState(
      _state.copyWith(
        detectedBill: _state.detectedBill.copyWith(clearImagePath: true),
        clearErrorMessage: true,
      ),
    );
  }

  /// Toggles live scanner guidance mode (right video/scan button).
  void toggleLiveScan() {
    if (_state.isQuotaFull) {
      _updateState(
        _state.copyWith(
          errorMessage:
              'Monthly limit reached (${_state.quotaUsed} of ${_state.quotaLimit} used). You cannot upload more than ${_state.quotaLimit} bills this month.',
        ),
      );
      return;
    }
    final next = !_state.isLiveScanActive;
    _updateState(
      _state.copyWith(
        isLiveScanActive: next,
        statusMessage: next
            ? 'Live scan guide enabled — hold steady over the bill.'
            : 'Live scan guide paused.',
      ),
    );
  }

  /// Updates detected bill fields (e.g., manual correction).
  void updateDetectedDetails({
    int? amount,
    String? billDate,
    int? itemsFound,
  }) {
    final updated = _state.detectedBill.copyWith(
      amount: amount ?? _state.detectedBill.amount,
      billDate: billDate ?? _state.detectedBill.billDate,
      itemsFound: itemsFound ?? _state.detectedBill.itemsFound,
    );
    final isValid =
        updated.amount > 0 &&
        updated.billDate.trim().isNotEmpty &&
        updated.itemsFound > 0;
    _updateState(
      _state.copyWith(
        detectedBill: updated.copyWith(
          scanStatus: isValid ? BillScanStatus.scanOk : BillScanStatus.needsReview,
        ),
        clearErrorMessage: true,
      ),
    );
  }

  /// Validates quota, category limit, and bill details before submission.
  String? validateForSubmission() {
    if (_state.isQuotaFull) {
      return 'Monthly limit reached (${_state.quotaUsed} of ${_state.quotaLimit} used). You cannot upload more than ${_state.quotaLimit} bills this month.';
    }
    final activeCat = _state.activeCategoryQuota;
    if (activeCat == null) {
      return 'Please select a valid bill category.';
    }
    if (activeCat.isFull) {
      return '${activeCat.name} monthly limit (${activeCat.used}/${activeCat.maxLimit}) is full. Choose another category.';
    }
    if (_state.detectedBill.amount <= 0) {
      return 'Detected bill amount must be greater than ₹0.';
    }
    if (_state.detectedBill.billDate.trim().isEmpty) {
      return 'Bill date must be clear before submitting.';
    }
    if (_state.detectedBill.itemsFound <= 0) {
      return 'At least 1 item must be detected on your bill.';
    }
    if (_state.detectedBill.scanStatus == BillScanStatus.invalid) {
      return 'Bill scan is unclear. Please retake the photo cleanly.';
    }
    return null;
  }

  /// Submits the validated bill, updates monthly & category quotas, and awards points.
  Future<BillUploadResult?> submitBill() async {
    if (_state.isSubmitting) return null;

    final validationError = validateForSubmission();
    if (validationError != null) {
      _updateState(_state.copyWith(errorMessage: validationError));
      return null;
    }

    _updateState(
      _state.copyWith(
        isSubmitting: true,
        clearErrorMessage: true,
      ),
    );

    final updatedCategories = _state.categories
        .map(
          (cat) => cat.name == _state.selectedCategory
              ? cat.copyWith(used: cat.used + 1)
              : cat,
        )
        .toList(growable: false);

    final result = BillUploadResult(
      storeName: _state.detectedBill.storeName,
      amount: _state.detectedBill.amount,
      category: _state.selectedCategory,
      pointsEarned: _state.rewardPoints,
    );

    _updateState(
      _state.copyWith(
        isSubmitting: false,
        submittedSuccess: true,
        quotaUsed: _state.quotaUsed + 1,
        categories: List.unmodifiable(updatedCategories),
        statusMessage:
            '${result.category} bill submitted! +${result.pointsEarned} pts earned.',
      ),
    );

    return result;
  }

  void clearStatusMessage() {
    if (_state.statusMessage == null) return;
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(BillUploadUiState next) {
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
