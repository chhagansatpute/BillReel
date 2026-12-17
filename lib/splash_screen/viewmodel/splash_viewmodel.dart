import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/splash_model.dart';

/// ViewModel handling splash initialization delay and navigation trigger.
class SplashViewModel extends ChangeNotifier {
  SplashViewModel({
    Duration? duration,
    bool autoStart = true,
  }) : _duration = duration ?? SplashScreenData.initial.splashDuration {
    if (autoStart) {
      startSplashTimer();
    }
  }

  final Duration _duration;
  SplashUiState _state = const SplashUiState();
  Timer? _timer;
  bool _isDisposed = false;

  SplashUiState get state => _state;

  SplashScreenData get screenData => SplashScreenData.initial;

  /// Starts the countdown before navigating from splash to login.
  void startSplashTimer() {
    _timer?.cancel();
    _timer = Timer(_duration, () {
      if (_isDisposed) return;
      _updateState(_state.copyWith(status: SplashStatus.completed));
    });
  }

  /// Marks navigation complete so it only triggers once.
  void markNavigated() {
    if (_state.hasNavigated) return;
    _updateState(_state.copyWith(hasNavigated: true));
  }

  void _updateState(SplashUiState next) {
    if (_isDisposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
