import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../viewmodel/profile_viewmodel.dart';

/// Opens a validated bottom sheet for editing Name, Mobile Number, and City.
Future<void> showEditProfileSheet(
  BuildContext context,
  ProfileViewModel viewModel,
) async {
  viewModel.clearEditErrors();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _EditProfileSheet(viewModel: viewModel),
  );
}

/// Opens a validated bottom sheet to refer a friend for +50 pts.
Future<void> showReferFriendSheet(
  BuildContext context,
  ProfileViewModel viewModel,
) async {
  viewModel.clearReferError();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReferFriendSheet(viewModel: viewModel),
  );
}

/// Opens the Privacy & Security summary bottom sheet.
Future<void> showPrivacySettingsSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColor.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Privacy & security',
                style: AppFont.heading(context, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Your bills and activity preferences are encrypted and only used to personalise offers.',
                style: AppFont.body(context, color: AppColor.muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColor.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    'Done',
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
      );
    },
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    final user = widget.viewModel.state.user;
    _nameController = TextEditingController(text: user.fullName);
    _phoneController = TextEditingController(text: user.phoneNumber);
    _cityController = TextEditingController(text: user.city);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _save() {
    final ok = widget.viewModel.saveProfileEdit(
      fullName: _nameController.text,
      phoneNumber: _phoneController.text,
      city: _cityController.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String label,
    String? prefixText,
    required String? errorText,
  }) {
    final hasError = errorText != null;
    return InputDecoration(
      labelText: label,
      prefixText: prefixText,
      errorText: errorText,
      filled: true,
      fillColor: AppColor.background,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: hasError ? AppColor.danger : AppColor.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? AppColor.danger : AppColor.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.danger, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              (bottomInset > 0 ? bottomInset : safeBottom) + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColor.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Edit profile',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('edit_profile_name_field'),
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => widget.viewModel.clearEditErrors(),
                    decoration: _decoration(
                      context,
                      label: 'Full name',
                      errorText: state.editNameError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('edit_profile_phone_field'),
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    onChanged: (_) => widget.viewModel.clearEditErrors(),
                    decoration: _decoration(
                      context,
                      label: 'Mobile number',
                      prefixText: '+91  ',
                      errorText: state.editPhoneError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('edit_profile_city_field'),
                    controller: _cityController,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => widget.viewModel.clearEditErrors(),
                    onSubmitted: (_) => _save(),
                    decoration: _decoration(
                      context,
                      label: 'City',
                      errorText: state.editCityError,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: AppFont.sp(context, 48).clamp(44.0, 54.0),
                    child: FilledButton(
                      key: const Key('edit_profile_save_button'),
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Save changes',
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
        );
      },
    );
  }
}

class _ReferFriendSheet extends StatefulWidget {
  const _ReferFriendSheet({required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  State<_ReferFriendSheet> createState() => _ReferFriendSheetState();
}

class _ReferFriendSheetState extends State<_ReferFriendSheet> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _sendInvite() {
    final ok = widget.viewModel.submitReferral(_phoneController.text);
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final error = widget.viewModel.state.referPhoneError;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              (bottomInset > 0 ? bottomInset : safeBottom) + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColor.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Refer a friend (+50 pts)',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your friend\'s 10-digit mobile number to send an invite.',
                    style: AppFont.body(context, color: AppColor.muted),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('refer_phone_field'),
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    onChanged: (_) => widget.viewModel.clearReferError(),
                    onSubmitted: (_) => _sendInvite(),
                    decoration: InputDecoration(
                      labelText: 'Friend\'s mobile number',
                      prefixText: '+91  ',
                      errorText: error,
                      filled: true,
                      fillColor: AppColor.background,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: error != null ? AppColor.danger : AppColor.line,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: error != null
                              ? AppColor.danger
                              : AppColor.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: AppFont.sp(context, 48).clamp(44.0, 54.0),
                    child: FilledButton(
                      key: const Key('refer_send_button'),
                      onPressed: _sendInvite,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Send invite',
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
        );
      },
    );
  }
}
