import 'package:flutter/material.dart';

import '../../../utils/AppColor.dart';
import '../../../utils/AppFont.dart';
import '../../viewmodel/videos_viewmodel.dart';

/// Opens a validated comments bottom sheet for the active reel.
Future<void> showVideoCommentsSheet(
  BuildContext context,
  VideosViewModel viewModel,
  String reelId,
) async {
  viewModel.clearCommentError();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CommentsSheet(viewModel: viewModel, reelId: reelId),
  );
}

/// Opens the related offers bottom sheet for the active reel.
Future<void> showVideoOffersSheet(
  BuildContext context,
  VideosViewModel viewModel,
  String reelId,
) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _RelatedOffersSheet(viewModel: viewModel, reelId: reelId),
  );
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.viewModel, required this.reelId});

  final VideosViewModel viewModel;
  final String reelId;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _post() {
    final ok = widget.viewModel.addComment(
      widget.reelId,
      _commentController.text,
    );
    if (ok) {
      _commentController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final reel = widget.viewModel.state.reels
            .where((r) => r.id == widget.reelId)
            .firstOrNull;
        final error = widget.viewModel.state.commentError;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              (bottomInset > 0 ? bottomInset : safeBottom) + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColor.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Comments (${reel?.commentsCount ?? 0})',
                    style: AppFont.heading(context, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  if (reel != null && reel.comments.isNotEmpty)
                    ...reel.comments.take(4).map(
                      (comment) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColor.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            comment,
                            style: AppFont.body(context, color: AppColor.ink),
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Be the first to comment on this review!',
                        style: AppFont.caption(context, color: AppColor.muted),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('video_comment_input_field'),
                          controller: _commentController,
                          onChanged: (_) => widget.viewModel.clearCommentError(),
                          onSubmitted: (_) => _post(),
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            filled: true,
                            fillColor: AppColor.background,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: error != null
                                    ? AppColor.danger
                                    : AppColor.line,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: error != null
                                    ? AppColor.danger
                                    : AppColor.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const Key('video_comment_post_button'),
                        onPressed: _post,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColor.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Post'),
                      ),
                    ],
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error,
                      style: AppFont.caption(
                        context,
                        color: AppColor.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RelatedOffersSheet extends StatelessWidget {
  const _RelatedOffersSheet({required this.viewModel, required this.reelId});

  final VideosViewModel viewModel;
  final String reelId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final reel = viewModel.state.reels
            .where((r) => r.id == reelId)
            .firstOrNull;
        final offers = reel?.relatedOffers ?? const [];

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColor.line,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Related offers',
                  style: AppFont.heading(context, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (offers.isEmpty)
                  Text(
                    'No related offers for this reel right now.',
                    style: AppFont.body(context, color: AppColor.muted),
                  )
                else
                  ...offers.map(
                    (offer) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColor.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColor.line),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    offer.title,
                                    style: AppFont.body(
                                      context,
                                      color: AppColor.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    offer.subtitle,
                                    style: AppFont.caption(
                                      context,
                                      color: AppColor.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              key: Key('video_offer_claim_${offer.id}'),
                              onPressed: () {
                                viewModel.claimRelatedOffer(reelId, offer.id);
                                Navigator.of(context).pop();
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: offer.isClaimed
                                    ? AppColor.successTint
                                    : AppColor.primary,
                                foregroundColor: offer.isClaimed
                                    ? AppColor.success
                                    : Colors.white,
                              ),
                              child: Text(
                                offer.isClaimed ? 'Claimed' : 'Claim',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
