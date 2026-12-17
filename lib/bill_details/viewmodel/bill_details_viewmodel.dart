import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../my_bills/model/my_bills_model.dart';
import '../model/bill_details_model.dart';

/// Signature for loading raw bill details JSON content.
typedef BillDetailsJsonLoader = Future<String> Function();

/// ViewModel managing detailed bill JSON loading, validation, and actions.
class BillDetailsViewModel extends ChangeNotifier {
  BillDetailsViewModel({
    required BillRecordItem bill,
    BillDetailsJsonLoader? loadJsonString,
    bool autoLoad = true,
  }) : _loadJsonString = loadJsonString ?? _defaultLoadJson,
       _state = BillDetailsUiState(bill: bill, isLoading: true) {
    if (autoLoad) {
      loadDetails();
    }
  }

  static const String demoAssetPath = 'assets/data/bill_details_demo.json';

  final BillDetailsJsonLoader _loadJsonString;
  BillDetailsUiState _state;
  bool _isDisposed = false;

  BillDetailsUiState get state => _state;

  static Future<String> _defaultLoadJson() {
    return rootBundle.loadString(demoAssetPath);
  }

  /// Loads and validates detailed bill metadata from the demo JSON source.
  Future<void> loadDetails() async {
    _updateState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final rawJson = await _loadJsonString();
      if (_isDisposed) return;

      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic> ||
          decoded['details'] is! Map<String, dynamic>) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Invalid bill details JSON format.',
          ),
        );
        return;
      }

      final detailsMap = decoded['details'] as Map<String, dynamic>;
      final rawEntry = detailsMap[_state.bill.id];
      final parsed = rawEntry != null
          ? BillDetailInfo.tryFromJson(rawEntry)
          : BillDetailInfo.fallbackFor(_state.bill);

      if (rawEntry != null && parsed == null) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Invalid bill detail entry in JSON.',
          ),
        );
        return;
      }

      _updateState(
        _state.copyWith(
          detail: parsed,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (_isDisposed) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load bill details.',
        ),
      );
    }
  }

  /// Validates resubmission fields for a rejected bill.
  String? validateResubmit({
    required String category,
    required String amountText,
  }) {
    if (category.trim().length < 2) {
      return 'Enter a valid category (at least 2 characters).';
    }
    final amount = double.tryParse(amountText.trim());
    if (amount == null || amount <= 0) {
      return 'Enter a valid bill amount greater than 0.';
    }
    return null;
  }

  /// Validates and resubmits the current rejected bill for review.
  bool resubmitBill({
    required String category,
    required String amountText,
  }) {
    final error = validateResubmit(
      category: category,
      amountText: amountText,
    );
    if (error != null) {
      _updateState(_state.copyWith(formErrorMessage: error));
      return false;
    }

    final updatedBill = _state.bill.copyWith(
      category: category.trim(),
      amount: double.parse(amountText.trim()).round(),
      detailLabel: 'Resubmitted for review',
      status: BillStatus.pending,
      points: 20,
    );

    _updateState(
      _state.copyWith(
        bill: updatedBill,
        detail: _state.detail?.copyWith(
          reviewNote: 'Resubmitted! Review usually completes within 24 hours.',
        ),
        hasResubmitted: true,
        clearFormError: true,
        statusMessage: 'Bill resubmitted for review!',
      ),
    );
    return true;
  }

  /// Validates an issue report note.
  String? validateIssueNote(String note) {
    if (note.trim().length < 5) {
      return 'Please describe the issue (at least 5 characters).';
    }
    return null;
  }

  /// Validates and submits an issue report for this bill.
  bool submitIssueReport(String note) {
    final error = validateIssueNote(note);
    if (error != null) {
      _updateState(_state.copyWith(formErrorMessage: error));
      return false;
    }

    _updateState(
      _state.copyWith(
        clearFormError: true,
        statusMessage: 'Issue reported. Our team will review shortly.',
      ),
    );
    return true;
  }

  /// Clears form validation errors when typing.
  void clearFormError() {
    if (_state.formErrorMessage == null) return;
    _updateState(_state.copyWith(clearFormError: true));
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(BillDetailsUiState next) {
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
