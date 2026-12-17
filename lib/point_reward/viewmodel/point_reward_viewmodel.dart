import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/point_reward_model.dart';

/// Signature for loading raw rewards JSON content.
typedef PointRewardJsonLoader = Future<String> Function();

/// ViewModel managing points balance, earn ways, and coupon redemption validation.
class PointRewardViewModel extends ChangeNotifier {
  PointRewardViewModel({
    PointRewardJsonLoader? loadJsonString,
    bool autoLoad = true,
  }) : _loadJsonString = loadJsonString ?? _defaultLoadJson {
    if (autoLoad) {
      loadRewards();
    }
  }

  static const String demoAssetPath = 'assets/data/point_rewards_demo.json';

  final PointRewardJsonLoader _loadJsonString;
  PointRewardUiState _state = const PointRewardUiState(isLoading: true);
  bool _isDisposed = false;
  int? _pendingSyncedBalance;

  PointRewardUiState get state => _state;

  static Future<String> _defaultLoadJson() {
    return rootBundle.loadString(demoAssetPath);
  }

  /// Loads and validates points, earn ways, and coupons from demo JSON.
  Future<void> loadRewards() async {
    _updateState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final rawJson = await _loadJsonString();
      if (_isDisposed) return;

      final decoded = jsonDecode(rawJson);
      final payload = PointRewardPayload.tryFromJson(decoded);
      if (payload == null) {
        _updateState(
          _state.copyWith(
            isLoading: false,
            errorMessage: 'Invalid rewards JSON format.',
          ),
        );
        return;
      }

      _updateState(
        _state.copyWith(
          balancePoints: _pendingSyncedBalance ?? payload.balancePoints,
          rank: payload.rank,
          expiryMonths: payload.expiryMonths,
          earnWays: payload.earnWays,
          coupons: payload.coupons,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (_) {
      if (_isDisposed) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load points and rewards.',
        ),
      );
    }
  }

  /// Syncs balance with [DashboardViewModel] without losing loaded list data.
  void syncBalance(int points) {
    final safePoints = points < 0 ? 0 : points;
    _pendingSyncedBalance = safePoints;
    if (_state.balancePoints == safePoints) return;
    _updateState(_state.copyWith(balancePoints: safePoints));
  }

  /// Validates whether [coupon] can be redeemed with the current balance.
  String? validateRedemption(RewardCouponItem coupon) {
    if (coupon.requiredPoints <= 0) {
      return 'Invalid coupon configuration.';
    }
    if (_state.balancePoints < coupon.requiredPoints) {
      final needed = coupon.requiredPoints - _state.balancePoints;
      return 'Need $needed more points to redeem ${coupon.title}.';
    }
    return null;
  }

  /// Validates balance and redeems the coupon with [couponId].
  bool redeemCoupon(String couponId) {
    final index = _state.coupons.indexWhere((c) => c.id == couponId);
    if (index == -1) return false;

    final coupon = _state.coupons[index];
    final error = validateRedemption(coupon);
    if (error != null) {
      _updateState(_state.copyWith(statusMessage: error));
      return false;
    }

    final nextBalance = _state.balancePoints - coupon.requiredPoints;
    _pendingSyncedBalance = nextBalance;
    final code =
        'BILL${coupon.requiredPoints}-${_state.redeemedCouponCodes.length + 101}';

    _updateState(
      _state.copyWith(
        balancePoints: nextBalance,
        redeemedCouponCodes: [..._state.redeemedCouponCodes, code],
        statusMessage: 'Redeemed ${coupon.title}! Code: $code',
      ),
    );
    return true;
  }

  /// Toggles displaying all coupons vs top 2 coupons.
  void toggleSeeAllCoupons() {
    _updateState(
      _state.copyWith(
        showAllCoupons: !_state.showAllCoupons,
        clearStatusMessage: true,
      ),
    );
  }

  /// Shows a quick tip when tapping an earn-way tile.
  void onEarnWayTap(EarnWayItem item) {
    final tip = item.valueLabel == '+'
        ? 'Post bill reels to unlock ${item.title} rewards!'
        : 'Earn ${item.valueLabel} points via ${item.title}.';
    _updateState(_state.copyWith(statusMessage: tip));
  }

  /// Shows rank summary when tapping the trophy button.
  void onTrophyTap() {
    _updateState(
      _state.copyWith(
        statusMessage:
            'Your current leaderboard rank is #${_state.rank} with ${_state.balancePoints} pts.',
      ),
    );
  }

  /// Clears transient snackbar feedback once handled by the View.
  void clearStatusMessage() {
    _updateState(_state.copyWith(clearStatusMessage: true));
  }

  void _updateState(PointRewardUiState next) {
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
