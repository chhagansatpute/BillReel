import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/notification_model.dart';
import '../viewmodel/notification_viewmodel.dart';
import 'widgets/notification_card.dart';
import 'widgets/notification_header.dart';

/// Responsive MVVM Notifications screen backed by validated demo JSON.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key, this.viewModel});

  final NotificationViewModel? viewModel;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? NotificationViewModel();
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
    final message = _viewModel.state.statusMessage;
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
          backgroundColor: AppColor.ink,
          behavior: SnackBarBehavior.floating,
        ),
      );
    _viewModel.clearStatusMessage();
  }

  void _popWithUnreadCount() {
    Navigator.of(context).pop(_viewModel.state.unreadCount);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _popWithUnreadCount();
        }
      },
      child: Scaffold(
        backgroundColor: AppColor.background,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final state = _viewModel.state;
              final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  AppFont.sp(context, 14).clamp(10.0, 20.0),
                  horizontalPad,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NotificationHeader(
                      hasUnread: state.hasUnread,
                      onBack: _popWithUnreadCount,
                      onMarkAllRead: _viewModel.markAllAsRead,
                    ),
                    SizedBox(height: AppFont.sp(context, 16)),
                    Expanded(child: _buildBody(context, state)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotificationUiState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.primary),
      );
    }

    if (state.errorMessage != null) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColor.dangerTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: AppFont.body(
                  context,
                  color: AppColor.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _viewModel.loadNotifications,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColor.primary,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Text(
          'No notifications yet.',
          style: AppFont.body(context, color: AppColor.muted),
        ),
      );
    }

    final today = state.todayItems;
    final earlier = state.earlierItems;

    return ListView(
      padding: EdgeInsets.only(bottom: AppFont.sp(context, 24)),
      children: [
        if (today.isNotEmpty) ...[
          _SectionTitle(label: 'Today'),
          const SizedBox(height: 10),
          ...today.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NotificationCard(
                item: item,
                onTap: () => _viewModel.markAsRead(item.id),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (earlier.isNotEmpty) ...[
          _SectionTitle(label: 'Earlier'),
          const SizedBox(height: 10),
          ...earlier.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NotificationCard(
                item: item,
                onTap: () => _viewModel.markAsRead(item.id),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppFont.caption(
        context,
        color: AppColor.muted,
        fontWeight: FontWeight.w600,
      ).copyWith(fontSize: AppFont.sp(context, 13)),
    );
  }
}
