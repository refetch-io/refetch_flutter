import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/navigation.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/inset_section.dart';
import '../../channels/data/channel_repository.dart';
import '../../channels/presentation/channels_screen.dart';
import '../../topics/data/topic_repository.dart';
import '../../topics/domain/topic.dart';
import '../data/stats_repository.dart';

const _tabular = [FontFeature.tabularFigures()];

/// The Stats tab: today on Refetch, what's trending, and where people gather.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingTopicsProvider).value ?? const [];
    final popular = ref.watch(channelCatalogProvider).value?.popular(6);

    return AdaptivePage(
      title: 'Stats',
      onRefresh: () async {
        ref.invalidate(trendingTopicsProvider);
        await Future.wait([
          ref.refresh(todayStatsProvider.future),
          ref.refresh(channelCatalogProvider.future),
        ]);
      },
      slivers: [
        SliverPadding(
          padding: readingPadding(context),
          sliver: SliverList.list(
            children: [
              const TodayCard(),
              if (trending.isNotEmpty) ...[
                const SizedBox(height: AppSpace.xxl),
                InsetSection(
                  title: 'Trending today',
                  children: [
                    for (final (index, topic) in trending.indexed)
                      _TopicRow(rank: index + 1, topic: topic),
                  ],
                ),
              ],
              if (popular != null && popular.isNotEmpty) ...[
                const SizedBox(height: AppSpace.xxl),
                InsetSection(
                  title: 'Popular channels',
                  action: (
                    label: 'See all',
                    onTap: () => context.go('/channels'),
                  ),
                  children: [
                    for (final channel in popular) ChannelRow(channel: channel),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.rank, required this.topic});

  final int rank;
  final Topic topic;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return SectionRow(
      leading: SizedBox(
        width: 20,
        child: Text(
          '$rank',
          textAlign: TextAlign.center,
          style: text.labelMedium?.copyWith(
            fontFeatures: _tabular,
            color: rank <= 3 ? c.brandText : c.labelTertiary,
          ),
        ),
      ),
      title: '# ${topic.label}',
      trailing: Text(
        '${topic.articleCount} ${topic.articleCount == 1 ? 'story' : 'stories'}',
        style: text.bodySmall?.copyWith(
          color: c.labelTertiary,
          fontFeatures: _tabular,
        ),
      ),
      onTap: () => pushDetail(context, '/topics/${topic.key}'),
    );
  }
}

/// Stories shared since midnight UTC, hour by hour, and the conversation
/// around them (the web's Today widget).
class TodayCard extends ConsumerWidget {
  const TodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(todayStatsProvider);
    final stats = async.value;

    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: AppTheme.cardDecoration(c),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TODAY',
                  style: text.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.72,
                    color: c.labelTertiary,
                  ),
                ),
              ),
              Text(
                'Since 00:00 UTC',
                style: text.labelSmall?.copyWith(color: c.labelTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          SizedBox(
            height: 44,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (stats != null) ...[
                  Text(
                    '${stats.stories}',
                    style: text.displaySmall?.copyWith(fontFeatures: _tabular),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Text(
                      stats.stories == 1 ? 'story shared' : 'stories shared',
                      style: text.bodyMedium?.copyWith(color: c.labelSecondary),
                    ),
                  ),
                  if (stats.change case final change?) _Delta(change: change),
                ] else
                  Expanded(
                    child: Text(
                      async.hasError
                          ? "Couldn't load today's stats. Pull to retry."
                          : 'Counting…',
                      style: text.bodyMedium?.copyWith(color: c.labelTertiary),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.l),
          HourBars(hours: stats?.hours, hour: stats?.hour ?? 0),
          const SizedBox(height: AppSpace.m),
          Divider(height: 0.5, color: c.separator),
          const SizedBox(height: AppSpace.m),
          Row(
            children: [
              _Stat(label: 'Comments', value: stats?.comments),
              _Stat(label: 'Channels', value: stats?.channels),
            ],
          ),
        ],
      ),
    );
  }
}

class _Delta extends StatelessWidget {
  const _Delta({required this.change});

  final int change;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final up = change >= 0;
    final color = up ? c.up : c.labelSecondary;
    return Tooltip(
      message: 'Compared with yesterday by this time',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: up ? c.upTint : c.fillSecondary,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              up
                  ? AppIcons.of(context).trendUp
                  : AppIcons.of(context).trendDown,
              size: 12,
              color: color,
            ),
            const SizedBox(width: 2),
            Text(
              '${change.abs()}%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: _tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value == null ? '–' : '$value',
            style: text.titleMedium?.copyWith(fontFeatures: _tabular),
          ),
          Text(label, style: text.labelSmall?.copyWith(color: c.labelTertiary)),
        ],
      ),
    );
  }
}

/// The day so far, one bar per UTC hour; hours still ahead are dots.
/// Bars grow in once the counts arrive.
class HourBars extends StatelessWidget {
  const HourBars({super.key, required this.hours, required this.hour});

  /// Null while loading.
  final List<int>? hours;
  final int hour;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bar = dark ? c.brandText : c.brand;
    final counts = hours ?? List.filled(24, 0);
    final max = counts.fold(1, (a, b) => a > b ? a : b);
    final label = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: c.labelTertiary,
      fontFeatures: _tabular,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: hours == null
              ? 'Stories by hour, loading'
              : 'Stories by hour: ${counts.take(hour + 1).join(', ')}',
          child: SizedBox(
            height: 56,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(hours == null),
              tween: Tween(begin: 0, end: hours == null ? 0 : 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutExpo,
              builder: (context, grow, _) => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 24; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      child: Container(
                        height: i > hour || hours == null
                            ? 3
                            : (56 * grow * counts[i] / max).clamp(3, 56),
                        decoration: BoxDecoration(
                          color: i > hour || hours == null
                              ? c.fillSecondary
                              : i == hour
                              ? bar
                              : bar.withValues(alpha: dark ? 0.4 : 0.3),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('00:00', style: label),
            Text('12:00', style: label),
            Text('24:00', style: label),
          ],
        ),
      ],
    );
  }
}
