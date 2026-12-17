import 'package:flutter/foundation.dart';

import '../model/profile_model.dart';

/// ViewModel managing user profile state, edit validation, referrals, and settings.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({ProfileUserData initialUser = ProfileUserData.initial})
    : _state = ProfileUiState(user: initialUser);

  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z\s.'\-]+$");
  static final RegExp _phoneRegex = RegExp(r'^[6-9]\d{9}$');

  ProfileUiState _state;
  bool _isDisposed = false;

  ProfileUiState get state => _state;

  ProfileScreenData get screenData => ProfileScreenData.initial;

  /// Validates the edited full name.
  String? validateFullName(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Please enter your full name.';
    }
    if (normalized.length < 2 || !_nameRegex.hasMatch(normalized)) {
      return 'Enter a valid full name.';
    }
    return null;
  }

  /// Validates a 10-digit Indian mobile number.
  String? validatePhoneNumber(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Please enter your mobile number.';
    }
    if (!_phoneRegex.hasMatch(normalized)) {
      return 'Enter a valid 10-digit mobile number.';
    }
    return null;
  }

  /// Validates the edited city name.
  String? validateCity(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return 'Please enter your city.';
    }
    if (normalized.length < 2 || !_nameRegex.hasMatch(normalized)) {
      return 'Enter a valid city name.';
    }
    return null;
  }

  /// Validates a friend's mobile number before sending a referral invite.
  String? validateReferralPhone(String value) {
    final normalized = value.trim();
    final phoneError = validatePhoneNumber(normalized);
    if (phoneError != null) return phoneError;
    if (normalized == _state.user.phoneNumber) {
      return 'You cannot refer your own number.';
    }
    if (_state.referredPhones.contains(normalized)) {
      return 'Invite already sent to this number.';
    }
    return null;
  }

  /// Syncs live bill count and points when hosted inside [DashboardScreen].
  void syncDashboardMetrics({
    required int billsUploaded,
    required int maxBills,
    required int points,
  }) {
    final current = _state.user;
    if (current.billsUploaded == billsUploaded &&
        current.maxBillsPerMonth == maxBills &&
        current.points == points) {
      return;
    }
    _updateState(
      _state.copyWith(
        user: current.copyWith(
          billsUploaded: billsUploaded,
          maxBillsPerMonth: maxBills,
          points: points,
        ),
      ),
    );
  }

  /// Validates and saves edited profile details.
  bool saveProfileEdit({
    required String fullName,
    required String phoneNumber,
    required String city,
  }) {
    final nameError = validateFullName(fullName);
    final phoneError = validatePhoneNumber(phoneNumber);
    final cityError = validateCity(city);

    if (nameError != null || phoneError != null || cityError != null) {
      _updateState(
        _state.copyWith(
          editNameError: nameError,
          clearEditNameError: nameError == null,
          editPhoneError: phoneError,
          clearEditPhoneError: phoneError == null,
          editCityError: cityError,
          clearEditCityError: cityError == null,
        ),
      );
      return false;
    }

    _updateState(
      _state.copyWith(
        user: _state.user.copyWith(
          fullName: fullName.trim(),
          phoneNumber: phoneNumber.trim(),
          city: city.trim(),
        ),
        clearEditNameError: true,
        clearEditPhoneError: true,
        clearEditCityError: true,
        statusMessage: 'Profile updated successfully!',
      ),
    );
    return true;
  }

  /// Clears validation errors inside the Edit Profile sheet.
  void clearEditErrors() {
    if (_state.editNameError == null &&
        _state.editPhoneError == null &&
        _state.editCityError == null) {
      return;
    }
    _updateState(
      _state.copyWith(
        clearEditNameError: true,
        clearEditPhoneError: true,
        clearEditCityError: true,
      ),
    );
  }

  /// Validates and submits a friend referral invite (+50 pts).
  bool submitReferral(String friendPhone) {
    final cleaned = friendPhone.trim();
    final error = validateReferralPhone(cleaned);
    if (error != null) {
      _updateState(_state.copyWith(referPhoneError: error));
      return false;
    }

    final bonus = _state.user.referBonusPoints;
    final updatedReferred = Set<String>.from(_state.referredPhones)
      ..add(cleaned);
    _updateState(
      _state.copyWith(
        user: _state.user.copyWith(points: _state.user.points + bonus),
        referredPhones: updatedReferred,
        clearReferPhoneError: true,
        statusMessage: 'Referral sent to +91 $cleaned! +$bonus pts earned',
      ),
    );
    return true;
  }

  /// Clears referral phone validation error when typing.
  void clearReferError() {
    if (_state.referPhoneError == null) return;
    _updateState(_state.copyWith(clearReferPhoneError: true));
  }

  /// Toggles personalised ads preference.
  void togglePersonalisedAds(bool enabled) {
    _updateState(
      _state.copyWith(
        showPersonalisedAds: enabled,
        statusMessage: enabled
            ? 'Personalised ads enabled.'
            : 'Personalised ads turned off.',
      ),
    );
  }

  /// Updates the unread notifications badge count from [NotificationScreen].
  void setUnreadNotifications(int count) {
    final safeCount = count < 0 ? 0 : count;
    _updateState(
      _state.copyWith(
        user: _state.user.copyWith(unreadNotifications: safeCount),
      ),
    );
  }

  /// Marks all profile notifications as read.
  void markNotificationsRead() {
    setUnreadNotifications(0);
    showInfoMessage('All notifications marked as read.');
  }

  /// Shows a status message for menu items.
  void showInfoMessage(String message) {
    _updateState(_state.copyWith(statusMessage: message));
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(ProfileUiState next) {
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
