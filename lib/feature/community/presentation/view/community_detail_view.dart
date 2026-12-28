import 'dart:async';

import 'package:falletter_mobile_admin/core/components/app_bar/custom_app_bar.dart';
import 'package:falletter_mobile_admin/core/components/button/more_action_button.dart';
import 'package:falletter_mobile_admin/core/components/card/detail_card.dart';
import 'package:falletter_mobile_admin/core/components/modal/confirm_warning_modal.dart';
import 'package:falletter_mobile_admin/core/components/modal/default_modal.dart';
import 'package:falletter_mobile_admin/core/components/modal/ui_model/default_modal_ui_model.dart';
import 'package:falletter_mobile_admin/core/components/snackbar/error_snackbar.dart';
import 'package:falletter_mobile_admin/core/constants/color.dart';
import 'package:falletter_mobile_admin/core/constants/textstyle.dart';
import 'package:falletter_mobile_admin/core/error/app_error_type.dart';
import 'package:falletter_mobile_admin/core/error/app_exception.dart';
import 'package:falletter_mobile_admin/core/provider/sanction_action_provider.dart';
import 'package:falletter_mobile_admin/feature/community/domain/model/community_ui_models.dart';
import 'package:falletter_mobile_admin/feature/community/presentation/provider/community_action_provider.dart';
import 'package:falletter_mobile_admin/feature/community/presentation/provider/community_marks_provider.dart';
import 'package:falletter_mobile_admin/feature/community/presentation/provider/community_provider.dart';
import 'package:falletter_mobile_admin/feature/community/presentation/widget/comment_item.dart';
import 'package:falletter_mobile_admin/feature/community/presentation/widget/community_post_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommunityDetailView extends ConsumerWidget {
  final String postId;

  const CommunityDetailView({super.key, required this.postId});

  void _openBanModalForUser(
    BuildContext context,
    WidgetRef ref, {
    required int userId,
    required VoidCallback onMarkedBanned,
  }) {
    showDialog(
      context: context,
      builder: (_) => DefaultModal(
        model: DefaultModalUiModel.ban(),
        onConfirmBan: (days, reason) async {
          try {
            await ref
                .read(sanctionActionProvider.notifier)
                .block(userId: userId, days: days, reason: reason);
          } catch (e) {
            if (context.mounted) showErrorSnackBar(context, e);
            return;
          }
          onMarkedBanned();
        },
        onConfirmLogout: null,
      ),
    );
  }

  Future<void> _onPostMenu(
    BuildContext context,
    WidgetRef ref,
    PostUi post,
    PostMenuAction action,
  ) async {
    try {
      switch (action) {
        case PostMenuAction.warn:
          if (!await confirmWarning(context)) return;
          await ref
              .read(sanctionActionProvider.notifier)
              .warn(post.authorUserId);
          ref
              .read(communityMarksProvider.notifier)
              .markPostWarned(postId, true);
          break;

        case PostMenuAction.ban:
          _openBanModalForUser(
            context,
            ref,
            userId: post.authorUserId,
            onMarkedBanned: () => ref
                .read(communityMarksProvider.notifier)
                .markPostBanned(postId, true),
          );
          break;

        case PostMenuAction.delete:
          await ref.read(communityActionProvider.notifier).deletePost(postId);
          break;
      }
    } on AppException catch (e) {
      if (!context.mounted) return;
      showErrorSnackBar(context, e);
    }
  }

  Future<void> _onCommentMenu(
    BuildContext context,
    WidgetRef ref,
    CommentUi comment,
    CommentMenuAction action,
  ) async {
    try {
      switch (action) {
        case CommentMenuAction.warn:
          if (!await confirmWarning(context)) return;
          await ref
              .read(sanctionActionProvider.notifier)
              .warn(comment.authorUserId);
          ref
              .read(communityMarksProvider.notifier)
              .markCommentWarned(postId, comment.id, true);
          break;

        case CommentMenuAction.ban:
          _openBanModalForUser(
            context,
            ref,
            userId: comment.authorUserId,
            onMarkedBanned: () => ref
                .read(communityMarksProvider.notifier)
                .markCommentBanned(postId, comment.id, true),
          );
          break;

        case CommentMenuAction.delete:
          ref
              .read(communityMarksProvider.notifier)
              .markCommentDeletedByAdmin(postId, comment.id, true);
          break;
      }
    } on AppException catch (e) {
      if (!context.mounted) return;
      showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityPostDetailProvider(postId));

    return state.when(
      loading: () =>
           Scaffold(body: Center(child: CircularProgressIndicator(color: FalletterColor.white,))),
      error: (e, _) => Scaffold(
        backgroundColor: FalletterColor.background,
        body: SafeArea(
          child: Column(
            children: [
              CustomAppBar(showBack: true, showLogout: false),
              Expanded(
                child: Center(
                  child: Text(
                    e is AppException
                        ? e.type.message
                        : AppErrorType.unknown.message,
                    style: FalletterTextStyle.body2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      data: (detail) {
        final post = detail.post;
        final comments = detail.comments;

        final menuItems = MoreAction.buildItems<PostMenuAction>([
          MoreActionItem<PostMenuAction>(
            value: PostMenuAction.warn,
            text: '경고',
          ),
          MoreActionItem<PostMenuAction>(value: PostMenuAction.ban, text: '정지'),
          MoreActionItem<PostMenuAction>(
            value: PostMenuAction.delete,
            text: '삭제',
            style: FalletterTextStyle.body3.copyWith(color: FalletterColor.red),
            showDivider: false,
          ),
        ]);

        return Scaffold(
          backgroundColor: FalletterColor.background,
          body: SafeArea(
            child: Column(
              children: [
                CustomAppBar(showBack: true, showLogout: false),
                Expanded(
                  child: ListView(
                    children: [
                      DetailCard(
                        writer: post.author,
                        timeText: post.timeText,
                        title: post.title,
                        content: post.preview,
                        badge: post.deletedByAdmin
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: FalletterColor.red),
                                ),
                                child: Text(
                                  '관리자에 의해 삭제되었습니다',
                                  style: FalletterTextStyle.body4.copyWith(
                                    color: FalletterColor.red,
                                  ),
                                ),
                              )
                            : null,
                        menuItems: menuItems,
                        onMenuSelected: (action) => _onPostMenu(
                          context,
                          ref,
                          post,
                          action as PostMenuAction,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...comments.map((comment) {
                        return CommentItem(
                          author: comment.author,
                          timeText: comment.timeText,
                          content: comment.content,
                          badge: comment.deletedByAdmin,
                          onMenu: (action) =>
                              _onCommentMenu(context, ref, comment, action),
                        );
                      }),
                    ],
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
