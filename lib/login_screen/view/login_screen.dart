import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../../verify_otp/model/verify_otp_model.dart';
import '../../verify_otp/view/verify_otp_screen.dart';
import '../model/login_model.dart';
import '../viewmodel/login_viewmodel.dart';
import 'widgets/login_auth_sheet.dart';
import 'widgets/login_feature_chips.dart';
import 'widgets/login_hero_section.dart';

/// Responsive MVVM Login Screen matching the BillReel welcome design.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.viewModel});

  final LoginViewModel? viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? LoginViewModel();
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    final state = _viewModel.state;
    final message = state.statusMessage;
    if (message == null || !mounted) return;

    if (state.status == LoginSubmissionStatus.success ||
        state.status == LoginSubmissionStatus.guest) {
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
            backgroundColor: state.status == LoginSubmissionStatus.success
                ? AppColor.success
                : AppColor.ink,
            behavior: SnackBarBehavior.floating,
          ),
        );
      _viewModel.clearStatus();
    }
  }

  Future<void> _openAuthSheet(LoginMethod method) async {
    _viewModel.selectMethod(method);
    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LoginAuthSheet(viewModel: _viewModel),
    );

    if (submitted == true && mounted) {
      final exitAction = await Navigator.of(context).push<VerifyOtpExitAction>(
        MaterialPageRoute(
          builder: (_) => method == LoginMethod.email
              ? VerifyOtpScreen(
                  email: _viewModel.state.emailInput,
                  channel: OtpChannel.email,
                )
              : VerifyOtpScreen(
                  phoneNumber: _viewModel.state.mobileInput,
                  channel: OtpChannel.mobile,
                ),
        ),
      );
      if (!mounted) return;
      if (exitAction == VerifyOtpExitAction.useEmail) {
        await _openAuthSheet(LoginMethod.email);
      } else if (exitAction == VerifyOtpExitAction.useMobile) {
        await _openAuthSheet(LoginMethod.mobile);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _viewModel.screenData;

    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heroHeight = (constraints.maxHeight * 0.43).clamp(
              210.0,
              360.0,
            );
            final horizontalPad = AppFont.sp(context, 22).clamp(16.0, 28.0);
            final buttonHeight = AppFont.sp(context, 48).clamp(44.0, 54.0);
            final bottomSafe = MediaQuery.paddingOf(context).bottom;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      LoginHeroSection(data: data, height: heroHeight),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                          ),
                          padding: EdgeInsets.fromLTRB(
                            horizontalPad,
                            AppFont.sp(context, 24).clamp(18.0, 30.0),
                            horizontalPad,
                            bottomSafe + 14,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.headline,
                                style: AppFont.title(
                                  context,
                                  fontWeight: FontWeight.w800,
                                  height: 1.18,
                                  letterSpacing: -0.4,
                                ).copyWith(fontSize: AppFont.sp(context, 26)),
                              ),
                              SizedBox(height: AppFont.sp(context, 10)),
                              Text(
                                data.subtitle,
                                style: AppFont.body(
                                  context,
                                  color: AppColor.muted,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: AppFont.sp(context, 16)),
                              LoginFeatureChips(chips: data.chips),
                              SizedBox(height: AppFont.sp(context, 20)),
                              SizedBox(
                                width: double.infinity,
                                height: buttonHeight,
                                child: FilledButton(
                                  key: const Key('continue_mobile_button'),
                                  onPressed: () =>
                                      _openAuthSheet(LoginMethod.mobile),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColor.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  child: Text(
                                    data.mobileButtonLabel,
                                    style: AppFont.body(
                                      context,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: AppFont.sp(context, 12)),
                              SizedBox(
                                width: double.infinity,
                                height: buttonHeight,
                                child: OutlinedButton(
                                  key: const Key('continue_email_button'),
                                  onPressed: () =>
                                      _openAuthSheet(LoginMethod.email),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppColor.primary,
                                    side: const BorderSide(
                                      color: AppColor.primary,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  child: Text(
                                    data.emailButtonLabel,
                                    style: AppFont.body(
                                      context,
                                      color: AppColor.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: AppFont.sp(context, 10)),
                              Center(
                                child: TextButton(
                                  key: const Key('browse_guest_button'),
                                  onPressed: _viewModel.browseAsGuest,
                                  child: Text(
                                    data.guestButtonLabel,
                                    style:
                                        AppFont.body(
                                          context,
                                          color: AppColor.muted,
                                          fontWeight: FontWeight.w600,
                                        ).copyWith(
                                          fontSize: AppFont.sp(context, 13),
                                          decoration: TextDecoration.underline,
                                          decorationColor: AppColor.muted,
                                        ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              SizedBox(height: AppFont.sp(context, 8)),
                              Center(
                                child: Text(
                                  data.termsNotice,
                                  textAlign: TextAlign.center,
                                  style: AppFont.caption(
                                    context,
                                    color: AppColor.muted,
                                  ).copyWith(fontSize: AppFont.sp(context, 11)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
