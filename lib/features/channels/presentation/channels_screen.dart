import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inset_section.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/channel_repository.dart';
import '../domain/channel.dart';
import 'channel_parts.dart';

/// The Channels tab: every channel, grouped by category as on the web.
class ChannelsScreen extends ConsumerWidget {
  const ChannelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(channelCatalogProvider);
    return AdaptivePage(
      title: 'Channels',
      onRefresh: () => ref.refresh(channelCatalogProvider.future),
      slivers: [
        switch (catalog) {
          AsyncData(:final value) => SliverPadding(
            padding: readingPadding(context),
            sliver: SliverList.separated(
              itemCount: value.byCategory().length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.xxl),
              itemBuilder: (context, index) {
                final group = value.byCategory()[index];
                return InsetSection(
                  title: group.category,
                  children: [
                    for (final channel in group.channels)
                      ChannelRow(channel: channel),
                  ],
                );
              },
            ),
          ),
          AsyncError(:final error) => SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: AppIcons.of(context).error,
              title: "Couldn't load channels",
              message: messageForError(
                error,
                fallback: 'Something went wrong. Please try again.',
              ),
              detail: kDebugMode ? detailForError(error) : null,
              action: OutlinedButton(
                onPressed: () => ref.invalidate(channelCatalogProvider),
                child: const Text('Try again'),
              ),
            ),
          ),
          _ => SliverPadding(
            padding: readingPadding(context),
            sliver: SliverToBoxAdapter(
              child: SkeletonCard(
                count: 8,
                indent: AppSpace.l + 32 + AppSpace.m,
                row: (i) => RowSkeleton(icon: 32, seed: i),
              ),
            ),
          ),
        },
      ],
    );
  }
}

/// A channel with its icon and member count, leading to its page.
class ChannelRow extends StatelessWidget {
  const ChannelRow({super.key, required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context) {
    return SectionRow(
      leading: ChannelIcon(channel: channel, size: 32),
      title: channel.name,
      subtitle: channel.memberLabel,
      onTap: () => pushDetail(context, '/channel/${channel.id}'),
    );
  }
}
