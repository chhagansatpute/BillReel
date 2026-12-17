import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/leaderboard_model.dart';

/// Signature for loading raw leaderboard JSON content.
typedef LeaderboardJsonLoader = Future<String> Function();

/// ViewModel managing demo leaderboard JSON loading, validation, and tab switching.
class LeaderboardViewModel extends ChangeNotifier {
  LeaderboardViewModel({
    LeaderboardJsonLoader? loadJsonString,
    bool autoLoad = true,
  }) : _loadJsonString = loadJsonString ?? _defaultLoadJson {
    if (autoLoad) {
      loadLeaderboard();
    }
  }

  static const String demoAssetPath = 'assets/data/leaderboard_demo.json';

  final LeaderboardJsonLoader _loadJsonString;
  LeaderboardUiState _state = const LeaderboardUiState(isLoading: true);
  bool _isDisposed = false;

  LeaderboardUiState get state => _state;

  static Future<String> _defaultLoadJson() {
    return rootBundle.loadString(demoAssetPath);
  }

  /// Loads and validates both leaderboard tabs from demo JSON.
  Future<void> loadLeaderboard() async {
    _updateState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final rawJson = await _loadJsonString();
      if (_isDisposed) return;

      final decoded = jsonDecode(rawJson);
      final payload = LeaderboardPayload.tryFromJson(decoded);
      if (payload == null) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Invalid leaderboard JSON format.',
          ),
        );
        return;
      }

      _updateState(
        _state.copyWith(
          topShoppers: payload.topShoppers,
          topReviewers: payload.topReviewers,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (_isDisposed) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load leaderboard.',
        ),
      );
    }
  }

  /// Switches between 'Top shoppers' and 'Top reviewers'.
  void selectTab(LeaderboardTab tab) {
    if (_state.selectedTab == tab) return;
    _updateState(_state.copyWith(selectedTab: tab));
  }

  void _updateState(LeaderboardUiState next) {
    if (_isDisposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
