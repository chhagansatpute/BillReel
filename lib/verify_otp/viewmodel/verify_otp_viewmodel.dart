import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/verify_otp_model.dart';

/// ViewModel handling OTP input, validation, countdown timers, and 3-attempt pause.
class VerifyOtpViewModel extends ChangeNotifier {
  VerifyOtpViewModel({
    String phoneNumber = '9876543210',
    String email = '',
    OtpChannel channel = OtpChannel.mobile,
    bool startTimers = true,
  }) : _state = VerifyOtpUiState(
         channel: channel,
         phoneNumber: phoneNumber,
         email: email,
         digits: List<String>.filled(
           VerifyOtpScreenData.initial.otpLength,
           '',
         ),
         resendSecondsRemaining:
             VerifyOtpScreenData.initial.initialResendSeconds,
       ) {
    if (startTimers) {
      _startResendTimer();
    }
  }

  static final RegExp _otpRegex = RegExp(r'^\d{6}$');

  VerifyOtpUiState _state;
  Timer? _resendTimer;
  Timer? _lockoutTimer;
  bool _isDisposed = false;

  VerifyOtpUiState get state => _state;

  VerifyOtpScreenData get screenData => VerifyOtpScreenData.initial;

  /// Validates that [code] is a complete 6-digit numeric OTP.
  String? validateOtp(String code) {
    final normalized = code.trim();
    if (normalized.length < screenData.otpLength) {
      return 'Please enter the complete 6-digit OTP.';
    }
    if (!_otpRegex.hasMatch(normalized)) {
      return 'OTP must contain only numbers.';
    }
    return null;
  }

  /// Updates a single OTP box at [index] with a numeric digit or empty string.
  void updateDigit(int index, String value) {
    if (index < 0 || index >= screenData.otpLength || _state.isLocked) {
      return;
    }

    final digit = value.replaceAll(RegExp(r'\D'), '');
    final nextDigits = List<String>.from(_state.digits);
    nextDigits[index] = digit.isEmpty ? '' : digit[digit.length - 1];

    _updateState(
      _state.copyWith(
        digits: nextDigits,
        clearError: true,
        clearStatusMessage: true,
        status: _state.status == VerifyOtpStatus.verified
            ? VerifyOtpStatus.idle
            : _state.status,
      ),
    );
  }

  /// Fills OTP boxes starting from [startIndex] when pasting multiple digits.
  void applyPastedOtp(String rawText, {int startIndex = 0}) {
    if (_state.isLocked) return;

    final digitsOnly = rawText.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return;

    final nextDigits = List<String>.from(_state.digits);
    for (var i = 0; i < digitsOnly.length; i++) {
      final targetIndex = startIndex + i;
      if (targetIndex >= screenData.otpLength) break;
      nextDigits[targetIndex] = digitsOnly[i];
    }

    _updateState(
      _state.copyWith(
        digits: nextDigits,
        clearError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Validates and submits the entered 6-digit OTP.
  Future<bool> verifyOtp() async {
    if (_state.isLocked || _state.isSubmitting) {
      return false;
    }

    final validationError = validateOtp(_state.otpCode);
    if (validationError != null) {
      _updateState(
        _state.copyWith(
          errorMessage: validationError,
          status: VerifyOtpStatus.idle,
        ),
      );
      return false;
    }

    _updateState(
      _state.copyWith(
        clearError: true,
        clearStatusMessage: true,
        status: VerifyOtpStatus.submitting,
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (_isDisposed) return false;

    if (_state.otpCode == screenData.demoValidOtp) {
      _resendTimer?.cancel();
      _updateState(
        _state.copyWith(
          clearError: true,
          status: VerifyOtpStatus.verified,
          statusMessage: _state.isEmailChannel
              ? 'Email verified successfully!'
              : 'Number verified successfully!',
        ),
      );
      return true;
    }

    final nextAttempts = _state.wrongAttempts + 1;
    if (nextAttempts >= screenData.maxWrongAttempts) {
      _startLockoutTimer(screenData.lockoutDurationSeconds);
      _updateState(
        _state.copyWith(
          wrongAttempts: nextAttempts,
          lockoutSecondsRemaining: screenData.lockoutDurationSeconds,
          status: VerifyOtpStatus.locked,
          errorMessage: _state.isEmailChannel
              ? 'Too many wrong attempts. Please wait or use mobile instead.'
              : 'Too many wrong attempts. Please wait or use email instead.',
        ),
      );
      return false;
    }

    final remaining = screenData.maxWrongAttempts - nextAttempts;
    _updateState(
      _state.copyWith(
        wrongAttempts: nextAttempts,
        status: VerifyOtpStatus.idle,
        errorMessage:
            'Incorrect OTP. $remaining ${remaining == 1 ? 'attempt' : 'attempts'} remaining.',
      ),
    );
    return false;
  }

  /// Resends a fresh OTP and restarts the resend countdown.
  void resendOtp() {
    if (!_state.canResend) return;

    _updateState(
      _state.copyWith(
        digits: List<String>.filled(screenData.otpLength, ''),
        resendSecondsRemaining: screenData.initialResendSeconds,
        clearError: true,
        statusMessage: 'OTP resent to ${_state.formattedDestination}',
      ),
    );
    _startResendTimer();
  }

  /// Clears transient snackbar feedback once shown by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed) {
        timer.cancel();
        return;
      }
      final nextSeconds = _state.resendSecondsRemaining - 1;
      if (nextSeconds <= 0) {
        timer.cancel();
        _updateState(_state.copyWith(resendSecondsRemaining: 0));
      } else {
        _updateState(_state.copyWith(resendSecondsRemaining: nextSeconds));
      }
    });
  }

  void _startLockoutTimer(int seconds) {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed) {
        timer.cancel();
        return;
      }
      final nextSeconds = _state.lockoutSecondsRemaining - 1;
      if (nextSeconds <= 0) {
        timer.cancel();
        _updateState(
          _state.copyWith(
            lockoutSecondsRemaining: 0,
            wrongAttempts: 0,
            clearError: true,
            status: VerifyOtpStatus.idle,
          ),
        );
      } else {
        _updateState(_state.copyWith(lockoutSecondsRemaining: nextSeconds));
      }
    });
  }

  void _updateState(VerifyOtpUiState next) {
    if (_isDisposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _resendTimer?.cancel();
    _lockoutTimer?.cancel();
    super.dispose();
  }
}
