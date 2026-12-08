import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/error_message.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../feed/presentation/post_card.dart';
import '../../feed/data/feed_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../feed/presentation/feed_page.dart';
import '../data/joined_channels.dart';
import '../data/channel_repository.dart';
import '../domain/channel.dart';
import 'channel_parts.dart';

/// A channel: what it covers, where its stories come from, and its feed.
class ChannelScreen extends ConsumerWidget {
  const ChannelScreen({super.key, required this.channelId});

  final String channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(channelCatalogProvider);
    final channel = catalog.value?.byId(channelId);
    if (channel == null) {
      return Scaffold(
        appBar: AppBar(),
        body: catalog.isLoading
            ? ListView(
                padding: readingPadding(context, top: AppSpace.xxs),
                children: [
                  SkeletonCard(
                    count: 6,
                    indent: PostCard.contentInset(ranked: true),
                    row: (i) => PostRowSkeleton(seed: i),
                  ),
                ],
              )
            : EmptyState(
                icon: AppIcons.of(context).error,
                title: 'Channel not found',
                message: 'It may have been renamed or removed.',
              ),
      );
    }
    return FeedPage(
      title: channel.name,
      header: _ChannelHeader(channel: channel),
      feeds: {
        'Hot': () => PostFeed.channel(channel, hot: true),
        'New': () => PostFeed.channel(channel, hot: false),
      },
    );
  }
}

class _ChannelHeader extends ConsumerWidget {
  const _ChannelHeader({required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final week = ref.watch(channelWeekCountProvider(channel)).value;
    final sources = channelSources(channel);
    final meta = [
      channel.memberLabel,
      if (week != null) '$week ${week == 1 ? 'story' : 'stories'} this week',
    ].join('  ·  ');

    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: AppTheme.cardDecoration(c),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChannelIcon(channel: channel, size: 48),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            channel.name,
                            style: text.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (channel.verified) ...[
                          const SizedBox(width: AppSpace.xs),
                          Tooltip(
                            message: 'Verified channel',
                            child: Icon(
                              AppIcons.of(context).verified,
                              size: 18,
                              fill: 1,
                              color: c.verifiedChannel,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      style: text.bodySmall?.copyWith(color: c.labelTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s),
              _JoinButton(channel: channel),
            ],
          ),
          if (channel.description.isNotEmpty) ...[
            const SizedBox(height: AppSpace.m),
            Text(
              channel.description,
              style: text.bodyMedium?.copyWith(color: c.labelSecondary),
            ),
          ],
          if (sources.isNotEmpty) ...[
            const SizedBox(height: AppSpace.m),
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [
                for (final source in sources)
                  Pill(
                    label: source.label,
                    onTap: () => launchUrl(
                      Uri.parse(source.href),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Join / Joined, switched at once. Signed-out people go to sign in.
class _JoinButton extends ConsumerWidget {
  const _JoinButton({required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final joined = ref.watch(
      joinedChannelsProvider.select(
        (ids) => ids.value?.contains(channel.id) ?? false,
      ),
    );
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpace.l),
      ),
    );
    final label = Text(joined ? 'Joined' : 'Join');
    void onPressed() => _toggle(context, ref);
    return joined
        ? OutlinedButton(style: style, onPressed: onPressed, child: label)
        : FilledButton(style: style, onPressed: onPressed, child: label);
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    if (ref.read(currentUserProvider) == null) {
      context.push('/signin');
      return;
    }
    HapticFeedback.selectionClick();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final joined = await ref
          .read(joinedChannelsProvider.notifier)
          .toggle(channel.id);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            joined
                ? 'Joined ${channel.name}. Its stories now show up in Following.'
                : 'Left ${channel.name}',
          ),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            messageForError(
              error,
              fallback: 'Couldn’t update your channels. Please try again.',
            ),
          ),
        ),
      );
    }
  }
}
