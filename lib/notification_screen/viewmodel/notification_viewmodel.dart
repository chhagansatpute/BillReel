import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/notification_model.dart';

/// Signature for loading raw notifications JSON content.
typedef NotificationJsonLoader = Future<String> Function();

/// ViewModel handling demo JSON loading, schema validation, and read states.
class NotificationViewModel extends ChangeNotifier {
  NotificationViewModel({
    NotificationJsonLoader? loadJsonString,
    bool autoLoad = true,
  }) : _loadJsonString = loadJsonString ?? _defaultLoadJson {
    if (autoLoad) {
      loadNotifications();
    }
  }

  static const String demoAssetPath = 'assets/data/notifications_demo.json';

  final NotificationJsonLoader _loadJsonString;
  NotificationUiState _state = const NotificationUiState(isLoading: true);
  bool _isDisposed = false;

  NotificationUiState get state => _state;

  static Future<String> _defaultLoadJson() {
    return rootBundle.loadString(demoAssetPath);
  }

  /// Loads and validates notifications from the demo JSON source.
  Future<void> loadNotifications() async {
    _updateState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final rawJson = await _loadJsonString();
      if (_isDisposed) return;

      final decoded = jsonDecode(rawJson);
      if (decoded is! List<dynamic>) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Notifications data must be a JSON list.',
          ),
        );
        return;
      }

      final parsed = decoded
          .map(NotificationItem.tryFromJson)
          .whereType<NotificationItem>()
          .toList(growable: false);

      if (decoded.isNotEmpty && parsed.isEmpty) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'No valid notifications found in JSON.',
          ),
        );
        return;
      }

      _updateState(
        _state.copyWith(
          items: parsed,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (_isDisposed) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load notifications.',
        ),
      );
    }
  }

  /// Marks a single notification card as read.
  void markAsRead(String id) {
    final index = _state.items.indexWhere((item) => item.id == id);
    if (index == -1 || _state.items[index].isRead) return;

    final updated = List<NotificationItem>.from(_state.items);
    updated[index] = updated[index].copyWith(isRead: true);
    _updateState(
      _state.copyWith(items: updated, clearStatusMessage: true),
    );
  }

  /// Marks all unread notifications as read when at least one is unread.
  bool markAllAsRead() {
    if (!_state.hasUnread) {
      _updateState(
        _state.copyWith(statusMessage: 'All notifications are already read.'),
      );
      return false;
    }

    final updated = _state.items
        .map((item) => item.isRead ? item : item.copyWith(isRead: true))
        .toList(growable: false);
    _updateState(
      _state.copyWith(
        items: updated,
        statusMessage: 'All notifications marked as read.',
      ),
    );
    return true;
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(NotificationUiState next) {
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
