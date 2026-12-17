import 'package:flutter/material.dart';

import '../../profile_setup/view/profile_setup_screen.dart';
import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/verify_otp_model.dart';
import '../viewmodel/verify_otp_viewmodel.dart';
import 'widgets/otp_header_progress.dart';
import 'widgets/otp_notice_banner.dart';
import 'widgets/otp_pin_fields.dart';

/// Responsive MVVM screen for verifying the 6-digit SMS OTP.
class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({
    super.key,
    this.phoneNumber = '9876543210',
    this.email = '',
    this.channel = OtpChannel.mobile,
    this.viewModel,
  });

  final String phoneNumber;
  final String email;
  final OtpChannel channel;
  final VerifyOtpViewModel? viewModel;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  late final VerifyOtpViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ??
        VerifyOtpViewModel(
          phoneNumber: widget.phoneNumber,
          email: widget.email,
          channel: widget.channel,
        );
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
          backgroundColor: state.status == VerifyOtpStatus.verified
              ? AppColor.success
              : AppColor.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    _viewModel.clearStatusMessage();
  }

  Future<void> _handleVerify() async {
    final verified = await _viewModel.verifyOtp();
    if (verified && mounted) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
      );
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
                        OtpHeaderProgress(
                          stepLabel: data.stepLabel,
                          currentStep: data.currentStep,
                          totalSteps: data.totalSteps,
                          onBack: () => Navigator.of(
                            context,
                          ).maybePop(VerifyOtpExitAction.back),
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 28).clamp(18.0, 34.0),
                        ),
                        Text(
                          state.isEmailChannel
                              ? 'Verify your email'
                              : data.title,
                          style: AppFont.title(
                            context,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ).copyWith(fontSize: AppFont.sp(context, 26)),
                        ),
                        SizedBox(height: AppFont.sp(context, 8)),
                        RichText(
                          text: TextSpan(
                            style: AppFont.body(
                              context,
                              color: AppColor.muted,
                              height: 1.45,
                            ),
                            children: [
                              TextSpan(text: data.subtitlePrefix),
                              TextSpan(
                                text: state.formattedDestination,
                                style: AppFont.body(
                                  context,
                                  color: AppColor.ink,
                                  fontWeight: FontWeight.w700,
                                  height: 1.45,
                                ),
                              ),
                              TextSpan(text: data.subtitleSuffix),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 26).clamp(18.0, 32.0),
                        ),
                        OtpPinFields(
                          viewModel: _viewModel,
                          onCompleted: () {},
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 22).clamp(16.0, 28.0),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 8,
                            spacing: 12,
                            children: [
                              state.canResend
                                  ? TextButton(
                                      key: const Key('resend_otp_button'),
                                      onPressed: _viewModel.resendOtp,
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        data.resendReadyLabel,
                                        style: AppFont.body(
                                          context,
                                          color: AppColor.primary,
                                          fontWeight: FontWeight.w600,
                                        ).copyWith(
                                          fontSize: AppFont.sp(context, 13.5),
                                        ),
                                      ),
                                    )
                                  : RichText(
                                      text: TextSpan(
                                        style: AppFont.body(
                                          context,
                                          color: AppColor.muted,
                                        ).copyWith(
                                          fontSize: AppFont.sp(context, 13.5),
                                        ),
                                        children: [
                                          TextSpan(text: data.resendPrefix),
                                          TextSpan(
                                            text: state.formattedResendTimer,
                                            style: AppFont.body(
                                              context,
                                              color: AppColor.ink,
                                              fontWeight: FontWeight.w700,
                                            ).copyWith(
                                              fontSize:
                                                  AppFont.sp(context, 13.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                              TextButton(
                                key: const Key('use_email_instead_button'),
                                onPressed: () => Navigator.of(context).maybePop(
                                  state.isEmailChannel
                                      ? VerifyOtpExitAction.useMobile
                                      : VerifyOtpExitAction.useEmail,
                                ),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  state.isEmailChannel
                                      ? 'Use mobile instead'
                                      : data.useEmailLabel,
                                  style: AppFont.body(
                                    context,
                                    color: AppColor.primary,
                                    fontWeight: FontWeight.w600,
                                  ).copyWith(
                                    fontSize: AppFont.sp(context, 13.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: AppFont.sp(context, 24).clamp(16.0, 28.0),
                        ),
                        OtpNoticeBanner(
                          state: state,
                          warningMessage: data.warningMessage,
                        ),
                        const Spacer(),
                        SizedBox(height: AppFont.sp(context, 20)),
                        SizedBox(
                          width: double.infinity,
                          height: buttonHeight,
                          child: FilledButton(
                            key: const Key('verify_otp_submit_button'),
                            onPressed: (state.isSubmitting || state.isLocked)
                                ? null
                                : _handleVerify,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColor.primary,
                              disabledBackgroundColor: AppColor.line,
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
                                    data.verifyButtonLabel,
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
