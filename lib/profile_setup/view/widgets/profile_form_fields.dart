import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/profile_setup_model.dart';

/// Full name, Age group dropdown, and City inputs with inline validation.
class ProfileFormFields extends StatelessWidget {
  const ProfileFormFields({
    super.key,
    required this.data,
    required this.state,
    required this.fullNameController,
    required this.cityController,
    required this.onFullNameChanged,
    required this.onAgeGroupChanged,
    required this.onCityChanged,
  });

  final ProfileSetupScreenData data;
  final ProfileSetupUiState state;
  final TextEditingController fullNameController;
  final TextEditingController cityController;
  final ValueChanged<String> onFullNameChanged;
  final ValueChanged<String?> onAgeGroupChanged;
  final ValueChanged<String> onCityChanged;

  InputDecoration _fieldDecoration(
    BuildContext context, {
    required String hintText,
    required bool hasError,
  }) {
    final borderColor = hasError ? AppColor.danger : AppColor.line;
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppFont.body(context, color: AppColor.muted),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppFont.sp(context, 14),
        vertical: AppFont.sp(context, 14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor, width: hasError ? 1.4 : 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? AppColor.danger : AppColor.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return Text(
      text,
      style: AppFont.caption(
        context,
        color: AppColor.ink,
        fontWeight: FontWeight.w600,
      ).copyWith(fontSize: AppFont.sp(context, 13)),
    );
  }

  Widget _buildErrorText(BuildContext context, String? error) {
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        error,
        style: AppFont.caption(
          context,
          color: AppColor.danger,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gap = AppFont.sp(context, 14).clamp(10.0, 18.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(context, data.fullNameLabel),
        const SizedBox(height: 6),
        TextField(
          key: const Key('profile_full_name_field'),
          controller: fullNameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          style: AppFont.body(context, color: AppColor.ink),
          onChanged: onFullNameChanged,
          decoration: _fieldDecoration(
            context,
            hintText: data.fullNameHint,
            hasError: state.fullNameError != null,
          ),
        ),
        _buildErrorText(context, state.fullNameError),
        SizedBox(height: gap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(context, data.ageGroupLabel),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: state.ageGroupError != null
                            ? AppColor.danger
                            : AppColor.line,
                        width: state.ageGroupError != null ? 1.4 : 1.0,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: AppFont.sp(context, 14),
                      vertical: 2,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        key: const Key('profile_age_group_dropdown'),
                        value: state.ageGroup,
                        isExpanded: true,
                        hint: Text(
                          data.ageGroupHint,
                          style: AppFont.body(context, color: AppColor.muted),
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColor.ink,
                        ),
                        style: AppFont.body(context, color: AppColor.ink),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        items: data.ageGroups
                            .map(
                              (age) => DropdownMenuItem<String>(
                                value: age,
                                child: Text(
                                  age,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: onAgeGroupChanged,
                      ),
                    ),
                  ),
                  _buildErrorText(context, state.ageGroupError),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel(context, data.cityLabel),
                  const SizedBox(height: 6),
                  TextField(
                    key: const Key('profile_city_field'),
                    controller: cityController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    style: AppFont.body(context, color: AppColor.ink),
                    onChanged: onCityChanged,
                    decoration: _fieldDecoration(
                      context,
                      hintText: data.cityHint,
                      hasError: state.cityError != null,
                    ),
                  ),
                  _buildErrorText(context, state.cityError),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
