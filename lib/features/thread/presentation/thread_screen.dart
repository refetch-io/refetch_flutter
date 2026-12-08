import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/analytics_providers.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/network/error_message.dart';
import '../../../core/share/share_story.dart';
import '../../../core/theme/platform.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/site_favicon.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../feed/domain/post.dart';
import '../../feed/presentation/post_card.dart' show openArticle;
import '../../feed/presentation/story_actions.dart';
import '../../people/presentation/verified_badge.dart';
import '../../saves/data/saves_repository.dart';
import '../../saves/presentation/save_actions.dart';
import '../../vote/presentation/vote_buttons.dart';
import '../data/thread_repository.dart';
import '../domain/comment.dart';
import 'comment_tile.dart';
import 'thread_controller.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/router/navigation.dart';
import '../../channels/presentation/channel_parts.dart';
import '../../topics/domain/topic.dart';

/// A story with its comment thread and a comment composer.
class ThreadScreen extends ConsumerWidget {
  const ThreadScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(threadProvider(postId));
    final user = ref.watch(currentUserProvider);

    ref.listen(threadProvider(postId), (previous, next) {
      if (next.hasError && !next.isLoading) {
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvents.threadLoadFailed,
              props: {'post_id': postId, 'reason': errorKind(next.error)},
            );
      }
    });

    final apple = isApple(context);
    void compose() => _composeComment(context, ref, user: user);

    return Scaffold(
      extendBody: apple,
      appBar: AppBar(
        actions: [
          if (async.value case final thread?) ...[
            _SaveButton(postId: thread.post.id),
            Builder(
              builder: (buttonContext) => HeaderButton(
                tooltip: 'Share',
                icon: AppIcons.of(context).share,
                onPressed: () => shareStory(
                  buttonContext,
                  ref,
                  thread.post,
                  source: 'thread',
                ),
              ),
            ),
            HeaderButton(
              tooltip: 'More',
              icon: AppIcons.of(context).more,
              onPressed: () =>
                  showStoryActions(context, ref, thread.post, source: 'thread'),
            ),
          ],
          const SizedBox(width: AppSpace.xxs),
        ],
      ),
      // iOS composes from a bar at the bottom, Android from a FAB.
      bottomNavigationBar: apple && async.hasValue
          ? _CommentBar(onTap: compose)
          : null,
      floatingActionButton: !apple && async.hasValue
          ? FloatingActionButton.extended(
              onPressed: compose,
              icon: Icon(AppIcons.of(context).comment, size: 20),
              label: const Text('Comment'),
            )
          : null,
      body: async.when(
        loading: () => const _ThreadSkeleton(),
        error: (error, _) => EmptyState(
          icon: errorKind(error) == 'network'
              ? AppIcons.of(context).offline
              : AppIcons.of(context).error,
          title: "Couldn't load this story",
          message: messageForError(
            error,
            fallback: 'Something went wrong. Please try again.',
          ),
          detail: kDebugMode ? detailForError(error) : null,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(threadProvider(postId)),
            child: const Text('Try again'),
          ),
        ),
        data: (thread) => RefreshableScrollView(
          onRefresh: () async {
            ref.invalidate(threadProvider(postId));
            try {
              await ref.read(threadProvider(postId).future);
            } catch (_) {
              // The error state shows it.
            }
          },
          slivers: [
            SliverPadding(
              padding: readingPadding(
                context,
                top: AppSpace.xxs,
                bottom: apple ? AppSpace.xxl : 96,
              ),
              sliver: SliverList.list(
                children: [
                  Card(child: _PostHeader(post: thread.post)),
                  const SizedBox(height: AppSpace.xl),
                  _CommentsSection(
                    comments: thread.comments,
                    total: thread.commentCount,
                    onReply: (parent) => _composeComment(
                      context,
                      ref,
                      user: user,
                      parent: parent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _composeComment(
    BuildContext context,
    WidgetRef ref, {
    required AppUser? user,
    Comment? parent,
  }) async {
    if (user == null) {
      context.push('/signin');
      return;
    }

    final composer = _CommentComposer(replyingTo: parent?.author);
    final text = isApple(context)
        ? await showCupertinoSheet<String>(
            context: context,
            scrollableBuilder: (context, _) => composer,
          )
        : await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (context) => composer,
          );
    if (text == null || text.trim().isEmpty || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(threadRepositoryProvider)
          .addComment(postId: postId, text: text.trim(), replyId: parent?.id);
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvents.commentPosted,
            props: {'post_id': postId, 'is_reply': parent != null},
          );
      HapticFeedback.lightImpact();
      ref.invalidate(threadProvider(postId));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            messageForError(error, fallback: 'Could not post your comment.'),
          ),
        ),
      );
    }
  }
}

class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icons = AppIcons.of(context);
    final saved = ref.watch(
      savesProvider.select((ids) => ids.value?.contains(postId) ?? false),
    );
    return HeaderButton(
      tooltip: saved ? 'Remove from saved' : 'Save for later',
      icon: saved ? icons.bookmarkSelected : icons.bookmark,
      filled: saved,
      onPressed: () => toggleSave(context, ref, postId),
    );
  }
}

class _PostHeader extends ConsumerWidget {
  const _PostHeader({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = context.colors;

    final meta = [
      if (post.timeAgo != null) post.timeAgo!,
      if (post.readingTime != null) '${post.readingTime} min read',
    ].map((part) => '  ·  $part').join();
    final metaStyle = theme.textTheme.bodySmall;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VoteButtons(
                resourceId: post.id,
                resourceType: 'post',
                fallbackCount: post.count,
                fallbackVote: post.currentVote,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (post.domain.isNotEmpty)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            pushDetail(context, '/from/${post.domain}'),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              SiteFavicon(
                                domain: post.link ?? post.domain,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  post.domain,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: c.brandText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    Text(post.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        style: metaStyle,
                        children: [
                          const TextSpan(text: 'by '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: AuthorName(
                              name: post.author,
                              userId: post.userId,
                              style: metaStyle,
                              badgeSize: 13,
                            ),
                          ),
                          TextSpan(text: meta),
                        ],
                      ),
                    ),
                    if (post.isShow ||
                        post.channel != null ||
                        post.topics.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (post.isShow)
                            const Pill(label: 'Show RF', brand: true),
                          ChannelTag(post: post),
                          for (final topic in post.topics.take(5))
                            Pill(
                              label: '#${topicDisplayLabel(topic)}',
                              onTap: () => pushDetail(
                                context,
                                '/topics/${topicKey(topic)}',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (post.tldr != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.brandTint,
                borderRadius: BorderRadius.circular(AppTheme.controlRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // DESIGN.md: label AI-generated content in words.
                  Text(
                    'Summary, generated by AI',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: c.brandText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(post.tldr!, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
          if (post.description != null && post.tldr == null) ...[
            const SizedBox(height: 16),
            Text(post.description!, style: theme.textTheme.bodyMedium),
          ],
          if (post.link != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    openArticle(context, ref, post, source: 'thread'),
                icon: Icon(AppIcons.of(context).openExternal, size: 18),
                label: const Text('Read article'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CommentsSection extends StatelessWidget {
  const _CommentsSection({
    required this.comments,
    required this.total,
    required this.onReply,
  });

  final List<Comment> comments;
  final int total;
  final void Function(Comment parent) onReply;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: EmptyState(
          icon: AppIcons.of(context).comments,
          title: 'No comments yet',
          message: 'Start the conversation.',
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Text(
            '$total ${total == 1 ? 'comment' : 'comments'}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final comment in comments)
                  CommentTile(comment: comment, onReply: onReply),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CommentComposer extends StatefulWidget {
  const _CommentComposer({this.replyingTo});

  final String? replyingTo;

  @override
  State<_CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<_CommentComposer> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apple = isApple(context);
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final title = widget.replyingTo == null
        ? 'Add a comment'
        : 'Reply to ${widget.replyingTo}';
    final navigator = Navigator.of(context);

    // A sheet header: Cancel and Post on either side of the title on iOS; a
    // close button and a filled Post on Android.
    final header = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final post = value.text.trim().isEmpty
            ? null
            : () => navigator.pop(_controller.text);
        return Row(
          children: [
            if (apple)
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: navigator.pop,
                child: const Text('Cancel'),
              )
            else
              IconButton(
                tooltip: 'Close',
                icon: Icon(AppIcons.of(context).close),
                onPressed: navigator.pop,
              ),
            const SizedBox(width: AppSpace.s),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: apple ? TextAlign.center : TextAlign.start,
                style: text.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpace.s),
            if (apple)
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: post,
                child: const Text(
                  'Post',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              )
            else
              FilledButton(
                onPressed: post,
                style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
                child: const Text('Post'),
              ),
          ],
        );
      },
    );

    return Material(
      color: c.bg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          apple ? AppSpace.s : 0,
          AppSpace.l,
          AppSpace.l + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: AppSpace.m),
            TextField(
              controller: _controller,
              autofocus: true,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'What do you think?'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The iOS composer entry: a floating glass capsule above the tab bar that
/// opens the sheet.
class _CommentBar extends StatelessWidget {
  const _CommentBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.s,
        AppSpace.l,
        AppSpace.s + MediaQuery.paddingOf(context).bottom,
      ),
      child: Semantics(
        button: true,
        label: 'Add a comment',
        excludeSemantics: true,
        child: Pressable(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Glass(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
                child: Row(
                  children: [
                    Icon(
                      AppIcons.of(context).comment,
                      size: 18,
                      color: c.labelSecondary,
                    ),
                    const SizedBox(width: AppSpace.s),
                    Text(
                      'Add a comment',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: c.labelSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The story card and a few comments while the thread loads.
class _ThreadSkeleton extends StatelessWidget {
  const _ThreadSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: readingPadding(context, top: AppSpace.xxs),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Shimmer(
          child: Container(
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: AppTheme.cardDecoration(context.colors),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone(width: 140, height: 12),
                SizedBox(height: AppSpace.m),
                Bone(height: 22),
                SizedBox(height: AppSpace.s),
                Bone(width: 220, height: 22),
                SizedBox(height: AppSpace.m),
                Bone(width: 180, height: 12),
                SizedBox(height: AppSpace.l),
                Bone(height: 96, radius: AppTheme.controlRadius),
                SizedBox(height: AppSpace.l),
                Bone(height: 50, radius: 25),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        SkeletonCard(count: 3, row: (i) => _CommentSkeleton(seed: i)),
      ],
    );
  }
}

class _CommentSkeleton extends StatelessWidget {
  const _CommentSkeleton({required this.seed});

  final int seed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Bone(width: 120, height: 12),
          const SizedBox(height: AppSpace.s),
          const Bone(height: 13),
          const SizedBox(height: 6),
          Bone(width: 160.0 + seed * 40, height: 13),
        ],
      ),
    );
  }
}
