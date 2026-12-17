/// Delivery channel used for OTP verification.
enum OtpChannel { mobile, email }

/// Lifecycle states for the OTP verification screen.
enum VerifyOtpStatus { idle, submitting, verified, locked }

/// Result action returned when leaving [VerifyOtpScreen].
enum VerifyOtpExitAction { back, useEmail, useMobile, verified }

/// Static content and rule constants for [VerifyOtpScreen].
class VerifyOtpScreenData {
  const VerifyOtpScreenData({
    required this.stepLabel,
    required this.currentStep,
    required this.totalSteps,
    required this.title,
    required this.subtitlePrefix,
    required this.subtitleSuffix,
    required this.resendPrefix,
    required this.resendReadyLabel,
    required this.useEmailLabel,
    required this.warningMessage,
    required this.verifyButtonLabel,
    required this.otpLength,
    required this.maxWrongAttempts,
    required this.initialResendSeconds,
    required this.lockoutDurationSeconds,
    required this.demoValidOtp,
  });

  final String stepLabel;
  final int currentStep;
  final int totalSteps;
  final String title;
  final String subtitlePrefix;
  final String subtitleSuffix;
  final String resendPrefix;
  final String resendReadyLabel;
  final String useEmailLabel;
  final String warningMessage;
  final String verifyButtonLabel;
  final int otpLength;
  final int maxWrongAttempts;
  final int initialResendSeconds;
  final int lockoutDurationSeconds;
  final String demoValidOtp;

  static const VerifyOtpScreenData initial = VerifyOtpScreenData(
    stepLabel: 'Step 2 of 3',
    currentStep: 2,
    totalSteps: 3,
    title: 'Verify your number',
    subtitlePrefix: 'Enter the 6-digit OTP we sent to ',
    subtitleSuffix: '. No password needed.',
    resendPrefix: 'Resend OTP in ',
    resendReadyLabel: 'Resend OTP',
    useEmailLabel: 'Use email instead',
    warningMessage:
        'After 3 wrong attempts we pause for a few minutes, or you can sign in with an email link.',
    verifyButtonLabel: 'Verify and continue',
    otpLength: 6,
    maxWrongAttempts: 3,
    initialResendSeconds: 24,
    lockoutDurationSeconds: 120,
    demoValidOtp: '123456',
  );
}

/// Immutable UI state managed by [VerifyOtpViewModel].
class VerifyOtpUiState {
  const VerifyOtpUiState({
    required this.phoneNumber,
    required this.digits,
    this.channel = OtpChannel.mobile,
    this.email = '',
    this.wrongAttempts = 0,
    this.resendSecondsRemaining = 24,
    this.lockoutSecondsRemaining = 0,
    this.errorMessage,
    this.statusMessage,
    this.status = VerifyOtpStatus.idle,
  });

  final OtpChannel channel;
  final String phoneNumber;
  final String email;
  final List<String> digits;
  final int wrongAttempts;
  final int resendSecondsRemaining;
  final int lockoutSecondsRemaining;
  final String? errorMessage;
  final String? statusMessage;
  final VerifyOtpStatus status;

  bool get isEmailChannel => channel == OtpChannel.email;

  String get otpCode => digits.join();

  bool get isComplete => digits.every((digit) => digit.length == 1);

  bool get isSubmitting => status == VerifyOtpStatus.submitting;

  bool get isLocked =>
      status == VerifyOtpStatus.locked && lockoutSecondsRemaining > 0;

  bool get canResend =>
      resendSecondsRemaining == 0 && !isLocked && !isSubmitting;

  /// Formats a 10-digit Indian mobile number as `+91 98765 43210`.
  String get formattedPhoneNumber {
    final cleaned = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 10) {
      return '+91 ${cleaned.substring(0, 5)} ${cleaned.substring(5)}';
    }
    return '+91 $cleaned';
  }

  /// Display target for the OTP message (formatted mobile or trimmed email).
  String get formattedDestination =>
      isEmailChannel ? email.trim() : formattedPhoneNumber;

  /// Formats [resendSecondsRemaining] as `MM:SS`.
  String get formattedResendTimer => _formatSeconds(resendSecondsRemaining);

  /// Formats [lockoutSecondsRemaining] as `MM:SS`.
  String get formattedLockoutTimer => _formatSeconds(lockoutSecondsRemaining);

  static String _formatSeconds(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  VerifyOtpUiState copyWith({
    OtpChannel? channel,
    String? phoneNumber,
    String? email,
    List<String>? digits,
    int? wrongAttempts,
    int? resendSecondsRemaining,
    int? lockoutSecondsRemaining,
    String? errorMessage,
    bool clearError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
    VerifyOtpStatus? status,
  }) {
    return VerifyOtpUiState(
      channel: channel ?? this.channel,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      digits: digits ?? this.digits,
      wrongAttempts: wrongAttempts ?? this.wrongAttempts,
      resendSecondsRemaining:
          resendSecondsRemaining ?? this.resendSecondsRemaining,
      lockoutSecondsRemaining:
          lockoutSecondsRemaining ?? this.lockoutSecondsRemaining,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      status: status ?? this.status,
    );
  }
}
