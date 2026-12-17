/// Lifecycle states for profile setup submission.
enum ProfileSetupStatus { idle, submitting, completed }

/// Static content and option lists for [ProfileSetupScreen].
class ProfileSetupScreenData {
  const ProfileSetupScreenData({
    required this.stepLabel,
    required this.currentStep,
    required this.totalSteps,
    required this.title,
    required this.subtitle,
    required this.photoPrompt,
    required this.photoSelectedLabel,
    required this.cameraOptionLabel,
    required this.galleryOptionLabel,
    required this.removePhotoLabel,
    required this.fullNameLabel,
    required this.fullNameHint,
    required this.ageGroupLabel,
    required this.ageGroupHint,
    required this.cityLabel,
    required this.cityHint,
    required this.categoriesLabel,
    required this.biometricTitle,
    required this.biometricSubtitle,
    required this.consentText,
    required this.submitButtonLabel,
    required this.ageGroups,
    required this.categories,
  });

  final String stepLabel;
  final int currentStep;
  final int totalSteps;
  final String title;
  final String subtitle;
  final String photoPrompt;
  final String photoSelectedLabel;
  final String cameraOptionLabel;
  final String galleryOptionLabel;
  final String removePhotoLabel;
  final String fullNameLabel;
  final String fullNameHint;
  final String ageGroupLabel;
  final String ageGroupHint;
  final String cityLabel;
  final String cityHint;
  final String categoriesLabel;
  final String biometricTitle;
  final String biometricSubtitle;
  final String consentText;
  final String submitButtonLabel;
  final List<String> ageGroups;
  final List<String> categories;

  static const ProfileSetupScreenData initial = ProfileSetupScreenData(
    stepLabel: 'Step 3 of 3',
    currentStep: 3,
    totalSteps: 3,
    title: 'Set up your profile',
    subtitle: 'This helps us show offers and videos you will like.',
    photoPrompt: 'Add a profile photo (optional)',
    photoSelectedLabel: 'Change profile photo',
    cameraOptionLabel: 'Take a photo',
    galleryOptionLabel: 'Choose from gallery',
    removePhotoLabel: 'Remove photo',
    fullNameLabel: 'Full name',
    fullNameHint: 'Subodh Patil',
    ageGroupLabel: 'Age group',
    ageGroupHint: 'Select',
    cityLabel: 'City',
    cityHint: 'Pune',
    categoriesLabel: 'What do you shop for?',
    biometricTitle: 'Fingerprint / Face unlock',
    biometricSubtitle: 'Quick and secure login',
    consentText:
        'I agree to use of my bill and activity data for personalised offers. I can change this anytime in Privacy settings.',
    submitButtonLabel: 'Start earning',
    ageGroups: ['18 - 24', '25 - 34', '35 - 44', '45 - 54', '55+'],
    categories: ['Grocery', 'Electronics', 'Clothing', 'Beauty', 'Home', 'Kids'],
  );
}

/// Immutable UI state managed by [ProfileSetupViewModel].
class ProfileSetupUiState {
  const ProfileSetupUiState({
    this.fullName = '',
    this.ageGroup = '25 - 34',
    this.city = '',
    this.selectedCategories = const {'Grocery', 'Electronics'},
    this.photoPath,
    this.photoError,
    this.isBiometricEnabled = true,
    this.isConsentAccepted = true,
    this.fullNameError,
    this.ageGroupError,
    this.cityError,
    this.categoriesError,
    this.consentError,
    this.status = ProfileSetupStatus.idle,
    this.statusMessage,
  });

  final String fullName;
  final String? ageGroup;
  final String city;
  final Set<String> selectedCategories;
  final String? photoPath;
  final String? photoError;
  final bool isBiometricEnabled;
  final bool isConsentAccepted;
  final String? fullNameError;
  final String? ageGroupError;
  final String? cityError;
  final String? categoriesError;
  final String? consentError;
  final ProfileSetupStatus status;
  final String? statusMessage;

  bool get isSubmitting => status == ProfileSetupStatus.submitting;

  ProfileSetupUiState copyWith({
    String? fullName,
    String? ageGroup,
    bool clearAgeGroup = false,
    String? city,
    Set<String>? selectedCategories,
    String? photoPath,
    bool clearPhoto = false,
    String? photoError,
    bool clearPhotoError = false,
    bool? isBiometricEnabled,
    bool? isConsentAccepted,
    String? fullNameError,
    bool clearFullNameError = false,
    String? ageGroupError,
    bool clearAgeGroupError = false,
    String? cityError,
    bool clearCityError = false,
    String? categoriesError,
    bool clearCategoriesError = false,
    String? consentError,
    bool clearConsentError = false,
    ProfileSetupStatus? status,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return ProfileSetupUiState(
      fullName: fullName ?? this.fullName,
      ageGroup: clearAgeGroup ? null : (ageGroup ?? this.ageGroup),
      city: city ?? this.city,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      photoError: clearPhotoError ? null : (photoError ?? this.photoError),
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isConsentAccepted: isConsentAccepted ?? this.isConsentAccepted,
      fullNameError: clearFullNameError
          ? null
          : (fullNameError ?? this.fullNameError),
      ageGroupError: clearAgeGroupError
          ? null
          : (ageGroupError ?? this.ageGroupError),
      cityError: clearCityError ? null : (cityError ?? this.cityError),
      categoriesError: clearCategoriesError
          ? null
          : (categoriesError ?? this.categoriesError),
      consentError: clearConsentError
          ? null
          : (consentError ?? this.consentError),
      status: status ?? this.status,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}
