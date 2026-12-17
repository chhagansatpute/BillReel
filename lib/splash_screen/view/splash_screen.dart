import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../onboarding_screen/view/onboarding_screen.dart';
import '../../utils/AppColor.dart';
import '../viewmodel/splash_viewmodel.dart';
import 'widgets/splash_brand_logo.dart';
import 'widgets/splash_gift_artwork.dart';

/// Responsive MVVM Splash screen using BillReel colors, branding, and icon art.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.viewModel,
    this.nextScreenBuilder,
  });

  final SplashViewModel? viewModel;
  final WidgetBuilder? nextScreenBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final SplashViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? SplashViewModel();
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
    if (!mounted || !_viewModel.state.shouldNavigate) return;
    _viewModel.markNavigated();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, _, _) =>
            widget.nextScreenBuilder?.call(context) ?? const OnboardingScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _viewModel.screenData;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColor.primary,
              AppColor.primaryDark,
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CustomPaint(
                size: Size(double.infinity, 170),
                painter: _BottomWavePainter(),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scale = (constraints.maxHeight / 780.0).clamp(
                    0.72,
                    1.12,
                  );

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: (constraints.maxWidth * 0.08).clamp(16.0, 32.0),
                      vertical: 20 * scale,
                    ),
                    child: Column(
                      children: [
                        const Spacer(flex: 3),
                        SplashBrandLogo(
                          appName: data.appName,
                          tagline: data.tagline,
                          iconScale: scale,
                        ),
                        const Spacer(flex: 2),
                        SplashGiftArtwork(scale: scale),
                        const Spacer(flex: 2),
                        const CupertinoActivityIndicator(
                          key: Key('splash_loading_indicator'),
                          color: Colors.white,
                          radius: 13,
                        ),
                        SizedBox(height: 16 * scale),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomWavePainter extends CustomPainter {
  const _BottomWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final backWave = Path()
      ..moveTo(0, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.14,
        size.width * 0.54,
        size.height * 0.40,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.64,
        size.width,
        size.height * 0.28,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backWave, Paint()..color = const Color(0x1EFFFFFF));

    final frontWave = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.42,
        size.width * 0.64,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.85,
        size.width,
        size.height * 0.56,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = const Color(0x16FFFFFF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
