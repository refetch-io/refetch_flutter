import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/analytics/analytics_providers.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/site_favicon.dart';
import '../../vote/presentation/vote_buttons.dart';
import '../domain/post.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/router/navigation.dart';
import '../../channels/presentation/channel_parts.dart';
import '../../saves/data/saves_repository.dart';
import 'story_actions.dart';

/// One story row in a feed list, laid out like refetch.io's `PostRow` at
/// phone widths: rank, a compact vote control, then the title over a meta
/// line (favicon, site, age, channel, comments). Tapping opens the thread.
class PostCard extends ConsumerWidget {
  const PostCard({
    super.key,
    required this.post,
    this.rank,
    this.source = 'feed',
  });

  final Post post;

  /// 1-based position where order means something (Top, Show).
  final int? rank;

  /// Where the row is shown, for analytics (`feed_top`, `feed_new`, …).
  final String source;

  static const _rankWidth = 24.0;
  static const _voteWidth = 32.0;

  /// Where the title starts, so hairlines between rows line up with it.
  static double contentInset({required bool ranked}) =>
      AppSpace.s + (ranked ? _rankWidth + AppSpace.xxs : 0) + _voteWidth + 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = context.colors;
    final saved = ref.watch(
      savesProvider.select((ids) => ids.value?.contains(post.id) ?? false),
    );

    return InkWell(
      onLongPress: () => showStoryActions(context, ref, post, source: source),
      onTap: () {
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvents.storyOpened,
              props: {'post_id': post.id, 'source': source},
            );
        pushDetail(context, '/thread/${post.id}');
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s, 10, AppSpace.l, 10),
        child: Row(
          children: [
            if (rank != null) ...[
              SizedBox(
                width: _rankWidth,
                child: Text(
                  '$rank',
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: rank! <= 3 ? c.brandText : c.labelQuaternary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.xxs),
            ],
            SizedBox(
              width: _voteWidth,
              child: VoteButtons(
                resourceId: post.id,
                resourceType: 'post',
                fallbackCount: post.count,
                fallbackVote: post.currentVote,
                compact: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        if (post.isShow)
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Pill(label: 'Show RF', brand: true),
                            ),
                          ),
                        TextSpan(text: post.title),
                      ],
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.15,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  _MetaLine(post: post, saved: saved),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the story's article in the browser and records it.
Future<void> openArticle(
  BuildContext context,
  WidgetRef ref,
  Post post, {
  required String source,
}) async {
  final uri = post.link == null ? null : Uri.tryParse(post.link!);
  final messenger = ScaffoldMessenger.of(context);
  ref
      .read(analyticsProvider)
      .track(
        AnalyticsEvents.articleOpened,
        props: {'post_id': post.id, 'source': source, 'domain': post.domain},
      );
  if (uri == null ||
      !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open the link.')),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.post, required this.saved});

  final Post post;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: c.labelSecondary, height: 1.2);
    final dot = Text('  ·  ', style: style?.copyWith(color: c.labelQuaternary));

    return Row(
      children: [
        SiteFavicon(domain: post.link ?? post.domain, size: 16),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: post.domain.isEmpty
                ? null
                : () => pushDetail(context, '/from/${post.domain}'),
            child: Text(
              post.domain.isEmpty ? 'refetch.io' : post.domain,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ),
        if (post.timeAgo != null) ...[
          dot,
          Text(post.timeAgo!, maxLines: 1, style: style),
        ],
        if (post.channel != null || post.topics.isNotEmpty)
          ChannelTag(
            post: post,
            padding: const EdgeInsets.only(left: AppSpace.s),
          ),
        dot,
        Icon(AppIcons.of(context).comment, size: 13, color: c.labelSecondary),
        const SizedBox(width: 3),
        Text(
          '${post.countComments}',
          style: style?.copyWith(
            fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (saved) ...[
          dot,
          Icon(
            AppIcons.of(context).bookmarkSelected,
            size: 13,
            fill: 1,
            color: c.brandText,
            semanticLabel: 'Saved',
          ),
        ],
      ],
    );
  }
}
