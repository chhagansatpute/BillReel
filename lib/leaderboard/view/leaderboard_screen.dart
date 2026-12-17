import 'package:flutter/material.dart';

import '../../utils/AppColor.dart';
import '../../utils/AppFont.dart';
import '../model/leaderboard_model.dart';
import '../viewmodel/leaderboard_viewmodel.dart';
import 'widgets/leaderboard_header.dart';
import 'widgets/leaderboard_list_card.dart';
import 'widgets/leaderboard_podium.dart';

/// Responsive MVVM Leaderboard screen backed by validated demo JSON.
class LeaderBoardScreen extends StatefulWidget {
  const LeaderBoardScreen({super.key, this.viewModel});

  final LeaderboardViewModel? viewModel;

  @override
  State<LeaderBoardScreen> createState() => _LeaderBoardScreenState();
}

class _LeaderBoardScreenState extends State<LeaderBoardScreen> {
  late final LeaderboardViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? LeaderboardViewModel();
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            final horizontalPad = AppFont.sp(context, 18).clamp(14.0, 24.0);
            final sectionGap = AppFont.sp(context, 20).clamp(14.0, 24.0);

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
                  LeaderboardHeader(
                    selectedTab: state.selectedTab,
                    onBack: () => Navigator.of(context).maybePop(),
                    onSelectTab: _viewModel.selectTab,
                  ),
                  SizedBox(height: sectionGap),
                  Expanded(
                    child: _buildBody(context, state, sectionGap),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    LeaderboardUiState uiState,
    double sectionGap,
  ) {
    if (uiState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColor.primary),
      );
    }

    if (uiState.errorMessage != null || uiState.activeBoard == null) {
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
                uiState.errorMessage ?? 'Leaderboard unavailable.',
                textAlign: TextAlign.center,
                style: AppFont.body(
                  context,
                  color: AppColor.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _viewModel.loadLeaderboard,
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

    final board = uiState.activeBoard!;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: AppFont.sp(context, 24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LeaderboardPodium(topThree: uiState.podiumEntries),
          SizedBox(height: sectionGap),
          LeaderboardListSection(
            entries: uiState.rankedListEntries,
            currentUser: board.currentUser,
            footerNote: board.footerNote,
          ),
        ],
      ),
    );
  }
}
