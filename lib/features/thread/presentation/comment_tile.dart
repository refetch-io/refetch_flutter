import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';

import '../../../core/widgets/action_sheet.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../moderation/data/mutes_repository.dart';
import '../../moderation/presentation/moderation_actions.dart';
import '../../people/presentation/verified_badge.dart';
import '../../vote/presentation/vote_buttons.dart';
import '../domain/comment.dart';
import '../../../core/theme/app_icons.dart';

/// Renders a comment and (recursively) its replies, indented by depth. A
/// muted author's comment folds to one line; replies to it still show.
class CommentTile extends ConsumerWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.onReply,
    this.depth = 0,
  });

  final Comment comment;
  final void Function(Comment parent) onReply;
  final int depth;

  static const double _indentPerLevel = 14;
  static const int _maxIndentLevels = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final indent = _indentPerLevel * (depth.clamp(0, _maxIndentLevels));
    final muted =
        ref.watch(mutesProvider).value?.hidesAuthor(comment.userId) ?? false;

    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (muted)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Text(
                'Comment from ${comment.author}, who you muted',
                style: theme.textTheme.labelSmall,
              ),
            )
          else
            GestureDetector(
              onLongPress: () => _actions(context, ref),
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                decoration: BoxDecoration(
                  border: depth > 0
                      ? Border(
                          left: BorderSide(
                            color: context.colors.separator,
                            width: 2,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VoteButtons(
                      resourceId: comment.id,
                      resourceType: 'comment',
                      fallbackCount: comment.count,
                      fallbackVote: comment.currentVote,
                      compact: true,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: AuthorName(
                                  name: comment.author,
                                  userId: comment.userId,
                                  style: theme.textTheme.labelMedium,
                                  badgeSize: 13,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                comment.timeAgo,
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(comment.text, style: theme.textTheme.bodyMedium),
                          TextButton.icon(
                            onPressed: () => onReply(comment),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              minimumSize: const Size(0, 32),
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: Icon(AppIcons.of(context).reply, size: 15),
                            label: const Text('Reply'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          for (final reply in comment.replies)
            CommentTile(comment: reply, onReply: onReply, depth: depth + 1),
        ],
      ),
    );
  }

  void _actions(BuildContext context, WidgetRef ref) {
    final userId = comment.userId;
    if (userId == null || userId == ref.read(currentUserProvider)?.id) return;
    showActionSheet(
      context,
      title: comment.author,
      actions: [
        muteAuthorAction(context, ref, userId: userId, name: comment.author),
        reportAction(
          context,
          ref,
          resourceType: 'comment',
          resourceId: comment.id,
        ),
      ],
    );
  }
}
