import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../model/profile_setup_model.dart';

/// Signature for selecting a photo from camera or gallery.
typedef ProfilePhotoPickerFn = Future<String?> Function(ImageSource source);

/// ViewModel managing profile form fields, photo picking, preferences, and validation.
class ProfileSetupViewModel extends ChangeNotifier {
  ProfileSetupViewModel({ProfilePhotoPickerFn? pickImage})
    : _pickImage = pickImage ?? _defaultPickImage;

  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z\s.'\-]+$");
  static final ImagePicker _imagePicker = ImagePicker();

  final ProfilePhotoPickerFn _pickImage;
  ProfileSetupUiState _state = const ProfileSetupUiState();
  bool _isDisposed = false;

  ProfileSetupUiState get state => _state;

  ProfileSetupScreenData get screenData => ProfileSetupScreenData.initial;

  static Future<String?> _defaultPickImage(ImageSource source) async {
    final file = await _imagePicker.pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 85,
    );
    return file?.path;
  }

  /// Validates the user's full name.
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

  /// Validates that an age group is selected.
  String? validateAgeGroup(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select your age group.';
    }
    return null;
  }

  /// Validates the city input.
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

  /// Validates that at least one shopping category is selected.
  String? validateCategories(Set<String> categories) {
    if (categories.isEmpty) {
      return 'Select at least 1 shopping category.';
    }
    return null;
  }

  /// Validates that personalised-offers consent is checked.
  String? validateConsent(bool accepted) {
    if (!accepted) {
      return 'Please accept personalised offers consent to continue.';
    }
    return null;
  }

  /// Updates the full name field and clears its validation error.
  void updateFullName(String value) {
    _updateState(
      _state.copyWith(
        fullName: value,
        clearFullNameError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Updates the selected age group and clears its validation error.
  void updateAgeGroup(String? value) {
    _updateState(
      _state.copyWith(
        ageGroup: value,
        clearAgeGroup: value == null,
        clearAgeGroupError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Updates the city field and clears its validation error.
  void updateCity(String value) {
    _updateState(
      _state.copyWith(
        city: value,
        clearCityError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Toggles a shopping interest chip selection.
  void toggleCategory(String category) {
    final updated = Set<String>.from(_state.selectedCategories);
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    _updateState(
      _state.copyWith(
        selectedCategories: updated,
        clearCategoriesError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Toggles optional fingerprint / face unlock preference.
  void toggleBiometric(bool enabled) {
    _updateState(
      _state.copyWith(
        isBiometricEnabled: enabled,
        clearStatusMessage: true,
      ),
    );
  }

  /// Toggles the data consent checkbox.
  void toggleConsent(bool accepted) {
    _updateState(
      _state.copyWith(
        isConsentAccepted: accepted,
        clearConsentError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Picks a profile photo from [ImageSource.camera] or [ImageSource.gallery].
  Future<void> pickProfilePhoto(ImageSource source) async {
    _updateState(_state.copyWith(clearPhotoError: true, clearStatusMessage: true));

    try {
      final pickedPath = await _pickImage(source);
      if (_isDisposed || pickedPath == null || pickedPath.isEmpty) {
        return;
      }
      _updateState(
        _state.copyWith(photoPath: pickedPath, clearPhotoError: true),
      );
    } on PlatformException catch (error) {
      final sourceName = source == ImageSource.camera ? 'camera' : 'gallery';
      final message = (error.message != null && error.message!.trim().isNotEmpty)
          ? error.message!.trim()
          : 'Unable to access $sourceName. Please check app permissions.';
      _updateState(_state.copyWith(photoError: message));
    } catch (_) {
      _updateState(
        _state.copyWith(
          photoError: 'Could not select photo. Please try again.',
        ),
      );
    }
  }

  /// Clears the selected profile photo.
  void removeProfilePhoto() {
    _updateState(
      _state.copyWith(
        clearPhoto: true,
        clearPhotoError: true,
        clearStatusMessage: true,
      ),
    );
  }

  /// Validates all required fields and submits the profile setup form.
  Future<bool> submitProfile() async {
    if (_state.isSubmitting) return false;

    final fullNameError = validateFullName(_state.fullName);
    final ageGroupError = validateAgeGroup(_state.ageGroup);
    final cityError = validateCity(_state.city);
    final categoriesError = validateCategories(_state.selectedCategories);
    final consentError = validateConsent(_state.isConsentAccepted);

    final hasAnyError =
        fullNameError != null ||
        ageGroupError != null ||
        cityError != null ||
        categoriesError != null ||
        consentError != null;

    if (hasAnyError) {
      _updateState(
        _state.copyWith(
          fullNameError: fullNameError,
          clearFullNameError: fullNameError == null,
          ageGroupError: ageGroupError,
          clearAgeGroupError: ageGroupError == null,
          cityError: cityError,
          clearCityError: cityError == null,
          categoriesError: categoriesError,
          clearCategoriesError: categoriesError == null,
          consentError: consentError,
          clearConsentError: consentError == null,
          status: ProfileSetupStatus.idle,
        ),
      );
      return false;
    }

    _updateState(
      _state.copyWith(
        clearFullNameError: true,
        clearAgeGroupError: true,
        clearCityError: true,
        clearCategoriesError: true,
        clearConsentError: true,
        clearStatusMessage: true,
        status: ProfileSetupStatus.submitting,
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (_isDisposed) return false;

    final cleanedName = _state.fullName.trim();
    _updateState(
      _state.copyWith(
        status: ProfileSetupStatus.completed,
        statusMessage: 'Profile setup complete! Welcome, $cleanedName',
      ),
    );
    return true;
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(ProfileSetupUiState next) {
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
