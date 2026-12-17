import 'package:flutter/foundation.dart';

import '../model/login_model.dart';

/// ViewModel handling validation, input state, and login actions for [LoginScreen].
class LoginViewModel extends ChangeNotifier {
  static final RegExp _mobileRegex = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  LoginUiState _state = const LoginUiState();
  bool _isDisposed = false;

  LoginUiState get state => _state;

  LoginScreenData get screenData => LoginScreenData.initial;

  /// Validates an Indian 10-digit mobile number.
  String? validateMobile(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Please enter your mobile number.';
    }
    if (!_mobileRegex.hasMatch(normalized)) {
      return 'Enter a valid 10-digit mobile number.';
    }
    return null;
  }

  /// Validates an email address format.
  String? validateEmail(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(normalized)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  /// Prepares the ViewModel for the chosen authentication method.
  void selectMethod(LoginMethod method) {
    _updateState(
      _state.copyWith(
        activeMethod: method,
        clearError: true,
        status: LoginSubmissionStatus.idle,
        clearStatusMessage: true,
      ),
    );
  }

  /// Updates the mobile number input and clears any active error.
  void updateMobileInput(String value) {
    _updateState(
      _state.copyWith(
        mobileInput: value,
        clearError: true,
        status: LoginSubmissionStatus.idle,
      ),
    );
  }

  /// Updates the email input and clears any active error.
  void updateEmailInput(String value) {
    _updateState(
      _state.copyWith(
        emailInput: value,
        clearError: true,
        status: LoginSubmissionStatus.idle,
      ),
    );
  }

  /// Validates the active credential and submits the login request.
  Future<bool> submitAuth() async {
    final isMobile = _state.activeMethod == LoginMethod.mobile;
    final rawInput = isMobile ? _state.mobileInput : _state.emailInput;
    final validationError = isMobile
        ? validateMobile(rawInput)
        : validateEmail(rawInput);

    if (validationError != null) {
      _updateState(
        _state.copyWith(
          errorMessage: validationError,
          status: LoginSubmissionStatus.idle,
        ),
      );
      return false;
    }

    _updateState(
      _state.copyWith(
        clearError: true,
        status: LoginSubmissionStatus.submitting,
        clearStatusMessage: true,
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (_isDisposed) return false;

    final cleaned = rawInput.trim();
    final message = isMobile
        ? 'OTP sent to +91 $cleaned'
        : 'OTP sent to $cleaned';

    _updateState(
      _state.copyWith(
        status: LoginSubmissionStatus.success,
        statusMessage: message,
      ),
    );
    return true;
  }

  /// Triggers guest browsing mode.
  void browseAsGuest() {
    _updateState(
      _state.copyWith(
        clearError: true,
        status: LoginSubmissionStatus.guest,
        statusMessage: 'Continuing as guest',
      ),
    );
  }

  /// Clears transient feedback once handled by the View.
  void clearStatus() {
    _updateState(
      _state.copyWith(
        status: LoginSubmissionStatus.idle,
        clearStatusMessage: true,
      ),
    );
  }

  void _updateState(LoginUiState next) {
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
