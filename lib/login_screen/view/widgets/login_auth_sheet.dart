import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../model/login_model.dart';
import '../../viewmodel/login_viewmodel.dart';

/// Modal sheet for entering and validating a mobile number or email address.
class LoginAuthSheet extends StatefulWidget {
  const LoginAuthSheet({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginAuthSheet> createState() => _LoginAuthSheetState();
}

class _LoginAuthSheetState extends State<LoginAuthSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final state = widget.viewModel.state;
    final initialText = state.activeMethod == LoginMethod.mobile
        ? state.mobileInput
        : state.emailInput;
    _controller = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final success = await widget.viewModel.submitAuth();
    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        final isMobile = state.activeMethod == LoginMethod.mobile;
        final hasError = state.errorMessage != null;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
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
                  const SizedBox(height: 18),
                  Text(
                    isMobile
                        ? 'Enter your mobile number'
                        : 'Enter your email address',
                    style: AppFont.heading(
                      context,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'We will send a 6-digit verification code.',
                    style: AppFont.body(context, color: AppColor.muted),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: Key(
                      isMobile ? 'mobile_input_field' : 'email_input_field',
                    ),
                    controller: _controller,
                    autofocus: true,
                    keyboardType: isMobile
                        ? TextInputType.phone
                        : TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    inputFormatters: isMobile
                        ? [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ]
                        : null,
                    style: AppFont.body(context),
                    onChanged: isMobile
                        ? widget.viewModel.updateMobileInput
                        : widget.viewModel.updateEmailInput,
                    onSubmitted: (_) => _handleSubmit(),
                    decoration: InputDecoration(
                      hintText: isMobile ? '9876543210' : 'you@example.com',
                      hintStyle: AppFont.body(context, color: AppColor.muted),
                      prefixText: isMobile ? '+91  ' : null,
                      prefixStyle: AppFont.body(
                        context,
                        fontWeight: FontWeight.w600,
                      ),
                      filled: true,
                      fillColor: AppColor.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: hasError ? AppColor.danger : AppColor.line,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: hasError ? AppColor.danger : AppColor.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  if (hasError) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.dangerTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: AppColor.danger,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: AppFont.caption(
                                context,
                                color: AppColor.danger,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: AppFont.sp(context, 48).clamp(46.0, 54.0),
                    child: FilledButton(
                      key: const Key('auth_sheet_submit_button'),
                      onPressed: state.isSubmitting ? null : _handleSubmit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        disabledBackgroundColor: AppColor.primaryDark,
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
                              'Continue',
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
