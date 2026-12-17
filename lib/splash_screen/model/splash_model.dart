/// Startup lifecycle states for [SplashScreen].
enum SplashStatus { loading, completed }

/// Static branding copy and timing configuration for [SplashScreen].
class SplashScreenData {
  const SplashScreenData({
    required this.appName,
    required this.tagline,
    required this.splashDuration,
  });

  final String appName;
  final String tagline;
  final Duration splashDuration;

  static const SplashScreenData initial = SplashScreenData(
    appName: 'BillReel',
    tagline: 'Shop • Upload • Watch • Earn',
    splashDuration: Duration(milliseconds: 2200),
  );
}

/// Immutable UI state managed by [SplashViewModel].
class SplashUiState {
  const SplashUiState({
    this.status = SplashStatus.loading,
    this.hasNavigated = false,
  });

  final SplashStatus status;
  final bool hasNavigated;

  bool get shouldNavigate =>
      status == SplashStatus.completed && !hasNavigated;

  SplashUiState copyWith({
    SplashStatus? status,
    bool? hasNavigated,
  }) {
    return SplashUiState(
      status: status ?? this.status,
      hasNavigated: hasNavigated ?? this.hasNavigated,
    );
  }
}
