import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';

/// Authentication methods supported by the login screen.
enum LoginMethod { mobile, email }

/// Submission lifecycle states for login actions.
enum LoginSubmissionStatus { idle, submitting, success, guest }

/// Represents a highlighted benefit chip on the login screen.
class LoginFeatureChip {
  const LoginFeatureChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
}

/// Static content and copy model for the login screen.
class LoginScreenData {
  const LoginScreenData({
    required this.brandName,
    required this.headline,
    required this.subtitle,
    required this.receiptTotalLabel,
    required this.receiptTotalAmount,
    required this.rewardBadgeText,
    required this.mobileButtonLabel,
    required this.emailButtonLabel,
    required this.guestButtonLabel,
    required this.termsNotice,
    required this.chips,
  });

  final String brandName;
  final String headline;
  final String subtitle;
  final String receiptTotalLabel;
  final String receiptTotalAmount;
  final String rewardBadgeText;
  final String mobileButtonLabel;
  final String emailButtonLabel;
  final String guestButtonLabel;
  final String termsNotice;
  final List<LoginFeatureChip> chips;

  /// Default login screen copy and visual chip data.
  static const LoginScreenData initial = LoginScreenData(
    brandName: 'BillReel',
    headline: 'Upload bills. Watch\nreels. Earn rewards.',
    subtitle:
        'Shop as usual. We turn your receipts into offers, videos and gifts made for you.',
    receiptTotalLabel: 'Total',
    receiptTotalAmount: '₹1,240',
    rewardBadgeText: '+20 pts',
    mobileButtonLabel: 'Continue with mobile number',
    emailButtonLabel: 'Continue with email',
    guestButtonLabel: 'Browse as guest',
    termsNotice: 'By continuing you accept the Terms and Privacy Policy.',
    chips: [
      LoginFeatureChip(
        label: '10 bills a month',
        backgroundColor: AppColor.primaryTint,
        textColor: AppColor.primary,
      ),
      LoginFeatureChip(
        label: 'Earn points',
        backgroundColor: AppColor.amberTint,
        textColor: Color(0xFF8C5300),
      ),
      LoginFeatureChip(
        label: 'Win gifts',
        backgroundColor: AppColor.successTint,
        textColor: AppColor.success,
      ),
    ],
  );
}

/// Immutable UI state managed by [LoginViewModel].
class LoginUiState {
  const LoginUiState({
    this.activeMethod = LoginMethod.mobile,
    this.mobileInput = '',
    this.emailInput = '',
    this.errorMessage,
    this.status = LoginSubmissionStatus.idle,
    this.statusMessage,
  });

  final LoginMethod activeMethod;
  final String mobileInput;
  final String emailInput;
  final String? errorMessage;
  final LoginSubmissionStatus status;
  final String? statusMessage;

  bool get isSubmitting => status == LoginSubmissionStatus.submitting;

  LoginUiState copyWith({
    LoginMethod? activeMethod,
    String? mobileInput,
    String? emailInput,
    String? errorMessage,
    bool clearError = false,
    LoginSubmissionStatus? status,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return LoginUiState(
      activeMethod: activeMethod ?? this.activeMethod,
      mobileInput: mobileInput ?? this.mobileInput,
      emailInput: emailInput ?? this.emailInput,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      status: status ?? this.status,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
