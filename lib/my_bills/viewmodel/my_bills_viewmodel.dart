import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/my_bills_model.dart';

/// Signature for loading raw bills JSON content.
typedef MyBillsJsonLoader = Future<String> Function();

/// ViewModel managing demo bills JSON loading, filtering, and upload validation.
class MyBillsViewModel extends ChangeNotifier {
  MyBillsViewModel({
    MyBillsJsonLoader? loadJsonString,
    bool autoLoad = true,
  }) : _loadJsonString = loadJsonString ?? _defaultLoadJson {
    if (autoLoad) {
      loadBills();
    }
  }

  static const String demoAssetPath = 'assets/data/my_bills_demo.json';

  final MyBillsJsonLoader _loadJsonString;
  MyBillsUiState _state = const MyBillsUiState(isLoading: true);
  bool _isDisposed = false;

  MyBillsUiState get state => _state;

  static Future<String> _defaultLoadJson() {
    return rootBundle.loadString(demoAssetPath);
  }

  /// Loads and validates bills summary and list from the demo JSON source.
  Future<void> loadBills() async {
    _updateState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final rawJson = await _loadJsonString();
      if (_isDisposed) return;

      final decoded = jsonDecode(rawJson);
      final payload = MyBillsPayload.tryFromJson(decoded);
      if (payload == null) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Invalid bills JSON format.',
          ),
        );
        return;
      }

      _updateState(
        _state.copyWith(
          uploadedThisMonth: payload.uploadedThisMonth,
          maxBillsPerMonth: payload.maxBillsPerMonth,
          pointsFromBills: payload.pointsFromBills,
          bills: payload.bills,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (_isDisposed) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load bills.',
        ),
      );
    }
  }

  /// Switches the active bill status filter chip.
  void selectFilter(BillFilter filter) {
    _updateState(
      _state.copyWith(selectedFilter: filter, clearStatusMessage: true),
    );
  }

  /// Validates bill category, amount, and monthly upload limit.
  String? validateBillInput({
    required String category,
    required String amountText,
    required bool isResubmit,
  }) {
    if (!isResubmit &&
        _state.uploadedThisMonth >= _state.maxBillsPerMonth) {
      return 'Monthly limit of ${_state.maxBillsPerMonth} bills reached.';
    }
    if (category.trim().length < 2) {
      return 'Enter a valid category (at least 2 characters).';
    }
    final amount = double.tryParse(amountText.trim());
    if (amount == null || amount <= 0) {
      return 'Enter a valid bill amount greater than 0.';
    }
    return null;
  }

  /// Validates and resubmits a rejected bill for review.
  bool resubmitRejectedBill({
    required String billId,
    required String category,
    required String amountText,
  }) {
    final error = validateBillInput(
      category: category,
      amountText: amountText,
      isResubmit: true,
    );
    if (error != null) {
      _updateState(_state.copyWith(formErrorMessage: error));
      return false;
    }

    final index = _state.bills.indexWhere((b) => b.id == billId);
    if (index == -1) return false;

    final updated = List<BillRecordItem>.from(_state.bills);
    updated[index] = updated[index].copyWith(
      category: category.trim(),
      amount: double.parse(amountText.trim()).round(),
      detailLabel: 'Resubmitted for review',
      status: BillStatus.pending,
      points: 20,
    );

    _updateState(
      _state.copyWith(
        bills: updated,
        clearFormError: true,
        statusMessage: 'Bill resubmitted for review!',
      ),
    );
    return true;
  }

  /// Validates and uploads a new bill into pending review.
  bool uploadNewBill({
    required String category,
    required String amountText,
  }) {
    final error = validateBillInput(
      category: category,
      amountText: amountText,
      isResubmit: false,
    );
    if (error != null) {
      _updateState(_state.copyWith(formErrorMessage: error));
      return false;
    }

    final newBill = BillRecordItem(
      id: 'bill_${_state.bills.length + 1}',
      category: category.trim(),
      amount: double.parse(amountText.trim()).round(),
      dateLabel: 'Today',
      detailLabel: '1 item',
      status: BillStatus.pending,
      points: 20,
    );

    _updateState(
      _state.copyWith(
        uploadedThisMonth: _state.uploadedThisMonth + 1,
        bills: [newBill, ..._state.bills],
        clearFormError: true,
        statusMessage: 'Bill uploaded for review!',
      ),
    );
    return true;
  }

  /// Replaces a bill record when returning from [BillDetailsScreen] after resubmit.
  void applyUpdatedBill(BillRecordItem updatedBill) {
    final index = _state.bills.indexWhere((b) => b.id == updatedBill.id);
    if (index == -1) return;

    final updated = List<BillRecordItem>.from(_state.bills);
    updated[index] = updatedBill;
    _updateState(
      _state.copyWith(
        bills: updated,
        statusMessage: 'Bill resubmitted for review!',
      ),
    );
  }

  /// Clears bill sheet validation error while editing.
  void clearFormError() {
    if (_state.formErrorMessage == null) return;
    _updateState(_state.copyWith(clearFormError: true));
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(MyBillsUiState next) {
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
