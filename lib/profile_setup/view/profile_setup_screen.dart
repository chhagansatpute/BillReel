import 'package:flutter/material.dart';

import '../../dashboard/view/dashboard_screen.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/profile_setup_model.dart';
import '../viewmodel/profile_setup_viewmodel.dart';
import 'widgets/profile_category_chips.dart';
import 'widgets/profile_form_fields.dart';
import 'widgets/profile_header_progress.dart';
import 'widgets/profile_photo_picker.dart';
import 'widgets/profile_security_consent.dart';

/// Responsive MVVM screen for Step 3 profile setup.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, this.viewModel});

  final ProfileSetupViewModel? viewModel;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final ProfileSetupViewModel _viewModel;
  late final bool _ownsViewModel;
  late final TextEditingController _fullNameController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? ProfileSetupViewModel();
    _fullNameController = TextEditingController(
      text: _viewModel.state.fullName,
    );
    _cityController = TextEditingController(text: _viewModel.state.city);
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _fullNameController.dispose();
    _cityController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    final state = _viewModel.state;
    final message = state.statusMessage;
    if (message == null || !mounted) return;

    if (state.status == ProfileSetupStatus.completed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: AppFont.caption(
                context,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: AppColor.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      _viewModel.clearStatusMessage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _viewModel.screenData;

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            final horizontalPad = AppFont.sp(context, 22).clamp(16.0, 28.0);
            final topPad = AppFont.sp(context, 14).clamp(10.0, 20.0);
            final bottomPad = AppFont.sp(context, 20).clamp(14.0, 28.0);
            final buttonHeight = AppFont.sp(context, 50).clamp(46.0, 56.0);

            return CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      topPad,
                      horizontalPad,
                      bottomPad,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProfileHeaderProgress(
                          stepLabel: data.stepLabel,
                          currentStep: data.currentStep,
                          totalSteps: data.totalSteps,
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 22).clamp(14.0, 26.0),
                        ),
                        Text(
                          data.title,
                          style: AppFont.title(
                            context,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ).copyWith(fontSize: AppFont.sp(context, 26)),
                        ),
                        SizedBox(height: AppFont.sp(context, 6)),
                        Text(
                          data.subtitle,
                          style: AppFont.body(
                            context,
                            color: AppColor.muted,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 18).clamp(12.0, 22.0),
                        ),
                        ProfilePhotoPicker(
                          photoPath: state.photoPath,
                          photoError: state.photoError,
                          promptLabel: data.photoPrompt,
                          selectedLabel: data.photoSelectedLabel,
                          cameraLabel: data.cameraOptionLabel,
                          galleryLabel: data.galleryOptionLabel,
                          removeLabel: data.removePhotoLabel,
                          onPickSource: _viewModel.pickProfilePhoto,
                          onRemovePhoto: _viewModel.removeProfilePhoto,
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 18).clamp(12.0, 22.0),
                        ),
                        ProfileFormFields(
                          data: data,
                          state: state,
                          fullNameController: _fullNameController,
                          cityController: _cityController,
                          onFullNameChanged: _viewModel.updateFullName,
                          onAgeGroupChanged: _viewModel.updateAgeGroup,
                          onCityChanged: _viewModel.updateCity,
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 18).clamp(12.0, 22.0),
                        ),
                        ProfileCategoryChips(
                          label: data.categoriesLabel,
                          categories: data.categories,
                          selectedCategories: state.selectedCategories,
                          errorMessage: state.categoriesError,
                          onToggleCategory: _viewModel.toggleCategory,
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 18).clamp(12.0, 22.0),
                        ),
                        ProfileSecurityConsent(
                          biometricTitle: data.biometricTitle,
                          biometricSubtitle: data.biometricSubtitle,
                          isBiometricEnabled: state.isBiometricEnabled,
                          onBiometricChanged: _viewModel.toggleBiometric,
                          consentText: data.consentText,
                          isConsentAccepted: state.isConsentAccepted,
                          consentError: state.consentError,
                          onConsentChanged: _viewModel.toggleConsent,
                        ),
                        const Spacer(),
                        SizedBox(height: AppFont.sp(context, 20)),
                        SizedBox(
                          width: double.infinity,
                          height: buttonHeight,
                          child: FilledButton(
                            key: const Key('profile_submit_button'),
                            onPressed: state.isSubmitting
                                ? null
                                : () async {
                                    final ok = await _viewModel.submitProfile();
                                    if (ok && context.mounted) {
                                      await Navigator.of(
                                        context,
                                      ).pushAndRemoveUntil<void>(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const DashboardScreen(),
                                        ),
                                        (route) => false,
                                      );
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColor.primary,
                              disabledBackgroundColor: AppColor.primaryDark,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: state.isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    data.submitButtonLabel,
                                    style: AppFont.body(
                                      context,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
