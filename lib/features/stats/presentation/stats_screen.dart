import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/count.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/platform.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/inset_section.dart';
import '../../../core/widgets/skeleton.dart';
import '../../channels/data/channel_repository.dart';
import '../../channels/presentation/channels_screen.dart';
import '../../topics/data/topic_repository.dart';
import '../../topics/domain/topic.dart';
import '../data/insights_repository.dart';
import '../data/stats_repository.dart';
import '../domain/insights.dart';

const _tabular = [FontFeature.tabularFigures()];

/// The Stats tab, laid out like Beep's Home: today's activity first, then
/// what's trending and where people gather.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingTopicsProvider);
    final catalog = ref.watch(channelCatalogProvider);
    final popular = catalog.value?.popular(6);
    final community = ref.watch(communityStatsProvider);

    return AdaptivePage(
      title: 'Stats',
      onRefresh: () async {
        ref.invalidate(trendingTopicsProvider);
        ref.invalidate(onlineProvider);
        ref.invalidate(visitorsProvider);
        ref.invalidate(communityStatsProvider);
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
              const SizedBox(height: AppSpace.l),
              const VisitorsCard(),
              if (trending.isLoading || trending.value?.isNotEmpty == true) ...[
                const SizedBox(height: AppSpace.xxl),
                const SectionHeading(title: 'Trending today'),
                if (trending.value case final topics? when topics.isNotEmpty)
                  InsetSection(
                    children: [
                      for (final (index, topic) in topics.indexed)
                        _TopicRow(rank: index + 1, topic: topic),
                    ],
                  )
                else
                  SkeletonCard(
                    count: 5,
                    row: (i) => RowSkeleton(subtitle: false, seed: i),
                  ),
              ],
              if (catalog.isLoading || popular?.isNotEmpty == true) ...[
                const SizedBox(height: AppSpace.xxl),
                SectionHeading(
                  title: 'Popular channels',
                  action: (
                    label: 'See all',
                    onTap: () => context.go('/channels'),
                  ),
                ),
                if (popular case final channels? when channels.isNotEmpty)
                  InsetSection(
                    children: [
                      for (final channel in channels)
                        ChannelRow(channel: channel),
                    ],
                  )
                else
                  SkeletonCard(
                    count: 4,
                    indent: AppSpace.l + 32 + AppSpace.m,
                    row: (i) => RowSkeleton(icon: 32, seed: i),
                  ),
              ],
              if (community.isLoading || community.value != null) ...[
                const SizedBox(height: AppSpace.xxl),
                const SectionHeading(title: 'Community'),
                CommunityCard(stats: community.value),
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
          style: text.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: _tabular,
            color: rank <= 3 ? c.brandText : c.labelTertiary,
          ),
        ),
      ),
      title: topic.label,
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

String _hourLabel(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// Stories shared since midnight UTC, hour by hour, and the conversation
/// around them: the web's Today widget, laid out as Beep's activity card.
class TodayCard extends ConsumerWidget {
  const TodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(todayStatsProvider);
    final stats = async.value;
    final busiest = stats?.busiest;
    final detail = stats == null
        ? (async.hasError ? "Couldn't load today's stats. Pull to retry." : ' ')
        : busiest == null
        ? 'Nothing shared yet today'
        : 'Busiest hour ${_hourLabel(busiest.hour)} · '
              '${busiest.count} ${busiest.count == 1 ? 'story' : 'stories'}';

    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: AppTheme.cardDecoration(c),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Today',
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.labelSecondary,
                  ),
                ),
              ),
              Text(
                'Since 00:00 UTC',
                style: text.bodySmall?.copyWith(color: c.labelTertiary),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (stats == null)
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Shimmer(child: Bone(width: 150, height: 34)),
                    ),
                  )
                else ...[
                  Text(
                    '${stats.stories}',
                    style: TextStyle(
                      fontFamily: AppTheme.display,
                      fontSize: 40,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                      color: c.label,
                      fontFeatures: _tabular,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        stats.stories == 1 ? 'story shared' : 'stories shared',
                        style: text.bodyLarge?.copyWith(
                          color: c.labelSecondary,
                        ),
                      ),
                    ),
                  ),
                  if (stats.change case final change?) _Delta(change: change),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xxs),
          Text(
            detail,
            style: text.bodyMedium?.copyWith(color: c.labelSecondary),
          ),
          const SizedBox(height: AppSpace.xl),
          HourBars(hours: stats?.hours, hour: stats?.hour ?? 0),
          const SizedBox(height: AppSpace.l),
          Divider(height: 0.5, color: c.separator),
          const SizedBox(height: AppSpace.m),
          Row(
            children: [
              _Stat(label: 'Comments', value: stats?.comments),
              if (stats == null || stats.votes != null)
                _Stat(label: 'Votes', value: stats?.votes),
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
          vertical: 3,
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
              size: 13,
              color: color,
            ),
            const SizedBox(width: 3),
            Text(
              '${change.abs()}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
  const _Stat({required this.label, required this.value, this.text});

  final String label;
  final int? value;

  /// Shown in place of [value], such as "5,000+".
  final String? text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            this.text ?? (value == null ? '–' : formatCount(value!)),
            style: TextStyle(
              fontFamily: AppTheme.display,
              fontSize: 22,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: c.label,
              fontFeatures: _tabular,
            ),
          ),
          Text(label, style: text.bodySmall?.copyWith(color: c.labelTertiary)),
        ],
      ),
    );
  }
}

/// Refetchers online and visitors over a range (the web's activity widget),
/// from Appwrite Analytics. Hidden when the server has no analytics.
class VisitorsCard extends ConsumerStatefulWidget {
  const VisitorsCard({super.key});

  @override
  ConsumerState<VisitorsCard> createState() => _VisitorsCardState();
}

class _VisitorsCardState extends ConsumerState<VisitorsCard> {
  VisitorRange _range = VisitorRange.day;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final online = ref.watch(onlineProvider);
    final series = ref.watch(visitorsProvider(_range));
    if (online.hasValue &&
        online.value == null &&
        series.hasValue &&
        series.value == null) {
      return const SizedBox.shrink();
    }
    final data = series.value;

    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: AppTheme.cardDecoration(c),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Visitors',
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.labelSecondary,
                  ),
                ),
              ),
              OnlinePill(online: online.value, loading: online.isLoading),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          SizedBox(
            height: 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (data == null)
                  const Shimmer(child: Bone(width: 110, height: 28))
                else
                  Text(
                    compactCount(data.total),
                    style: TextStyle(
                      fontFamily: AppTheme.display,
                      fontSize: 32,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.8,
                      color: c.label,
                      fontFeatures: _tabular,
                    ),
                  ),
                const Spacer(),
                Text(
                  _range.caption,
                  style: text.bodySmall?.copyWith(color: c.labelTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.l),
          if (series.hasError || (series.hasValue && data == null))
            SizedBox(
              height: HourBars.height + 24,
              child: Center(
                child: Text(
                  'Chart unavailable',
                  style: text.bodySmall?.copyWith(color: c.labelTertiary),
                ),
              ),
            )
          else
            VisitorBars(points: data?.points, range: _range),
          const SizedBox(height: AppSpace.l),
          _RangeSwitch(
            value: _range,
            onChanged: (range) => setState(() => _range = range),
          ),
        ],
      ),
    );
  }
}

/// "12 refetchers online" with a live dot.
class OnlinePill extends StatelessWidget {
  const OnlinePill({super.key, required this.online, this.loading = false});

  final int? online;
  final bool loading;

  static const live = Color(0xFF30D158);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final online = this.online;
    if (online == null) {
      return loading
          ? const Shimmer(child: Bone(width: 120, height: 24, radius: 12))
          : const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: 3),
      decoration: BoxDecoration(
        color: c.fillSecondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: live,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          Text(
            '${formatCount(online)} ${online == 1 ? 'refetcher' : 'refetchers'} online',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: c.labelSecondary,
              fontFeatures: _tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeSwitch extends StatelessWidget {
  const _RangeSwitch({required this.value, required this.onChanged});

  final VisitorRange value;
  final ValueChanged<VisitorRange> onChanged;

  void _select(VisitorRange? range) {
    if (range == null || range == value) return;
    HapticFeedback.selectionClick();
    onChanged(range);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (isApple(context)) {
      return CupertinoSlidingSegmentedControl<VisitorRange>(
        groupValue: value,
        thumbColor: c.thumb,
        backgroundColor: c.fill,
        onValueChanged: _select,
        children: {
          for (final range in VisitorRange.values)
            range: Text(
              range.label,
              semanticsLabel: range.caption,
              style: Theme.of(context).textTheme.labelMedium,
            ),
        },
      );
    }
    return SegmentedButton<VisitorRange>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: c.brandTint,
        selectedForegroundColor: c.brandText,
        foregroundColor: c.labelSecondary,
        side: BorderSide(color: c.separator),
      ),
      segments: [
        for (final range in VisitorRange.values)
          ButtonSegment(value: range, label: Text(range.label)),
      ],
      selected: {value},
      onSelectionChanged: (s) => _select(s.first),
    );
  }
}

/// Visitors per hour, day or month in the Today card's bar style, the latest
/// in full brand colour.
class VisitorBars extends StatelessWidget {
  const VisitorBars({super.key, required this.points, required this.range});

  /// Null while loading.
  final List<VisitorPoint>? points;
  final VisitorRange range;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bar = dark ? c.brandText : c.brand;
    final points = this.points;
    final label = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 12,
      color: c.labelTertiary,
      fontFeatures: _tabular,
    );

    final chart = points == null
        ? Shimmer(
            child: CustomPaint(
              size: const Size.fromHeight(HourBars.height),
              painter: _BarsPainter(
                shares: HourBars._sample,
                current: -1,
                grow: 1,
                bar: c.fill,
                past: c.fill,
                tick: c.separator,
                grid: c.separator,
              ),
            ),
          )
        : TweenAnimationBuilder<double>(
            key: ValueKey(range),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutExpo,
            builder: (context, grow, _) {
              final top = points.fold(
                1,
                (a, p) => a > p.visitors ? a : p.visitors,
              );
              return CustomPaint(
                size: const Size.fromHeight(HourBars.height),
                painter: _BarsPainter(
                  shares: [for (final p in points) p.visitors / top],
                  current: points.length - 1,
                  grow: grow,
                  bar: bar,
                  past: bar.withValues(alpha: dark ? 0.45 : 0.35),
                  tick: c.separatorStrong,
                  grid: c.separator,
                ),
              );
            },
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: points == null
              ? 'Visitors, loading'
              : 'Visitors: ${points.map((p) => p.visitors).join(', ')}',
          child: chart,
        ),
        const SizedBox(height: AppSpace.s),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              points == null || points.isEmpty
                  ? ' '
                  : visitorLabel(points.first.label, range),
              style: label,
            ),
            Text(
              points == null || points.isEmpty
                  ? ' '
                  : visitorLabel(points.last.label, range),
              style: label,
            ),
          ],
        ),
      ],
    );
  }
}

/// All-time totals: the web Stats page's Community tiles.
class CommunityCard extends StatelessWidget {
  const CommunityCard({super.key, required this.stats});

  /// Null while loading.
  final CommunityStats? stats;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final stats = this.stats;
    Widget row(List<Widget> children) => Row(children: children);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.l,
        vertical: AppSpace.xl,
      ),
      decoration: AppTheme.cardDecoration(c),
      child: Column(
        children: [
          row([
            _Stat(label: 'Stories', value: stats?.stories),
            _Stat(label: 'Comments', value: stats?.comments),
            _Stat(
              label: 'Votes cast',
              value: stats?.votes,
              text: stats != null && stats.votesCapped
                  ? '${formatCount(CommunityStats.countCap)}+'
                  : null,
            ),
          ]),
          const SizedBox(height: AppSpace.l),
          Divider(height: 0.5, color: c.separator),
          const SizedBox(height: AppSpace.l),
          row([
            _Stat(label: 'Members', value: stats?.members),
            _Stat(label: 'Follows', value: stats?.follows),
            _Stat(label: 'Channel joins', value: stats?.channelJoins),
          ]),
        ],
      ),
    );
  }
}

/// The day so far, one bar per UTC hour (Beep's activity bars): round tops on
/// a baseline, the current hour in full brand colour, hours still ahead as
/// ticks. Stand-in bars pulse while the counts load, then the real ones grow.
class HourBars extends StatelessWidget {
  const HourBars({super.key, required this.hours, required this.hour});

  /// Null while loading.
  final List<int>? hours;
  final int hour;

  static const height = 96.0;

  /// Stand-in heights while loading, so the pulse has something to run along.
  static const _sample = [
    .35, .55, .3, .7, .45, .25, .6, .9, .4, .5, .3, .65, //
    .45, .75, .5, .35, .6, .4, .3, .55, .7, .45, .35, .5,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bar = dark ? c.brandText : c.brand;
    final hours = this.hours;
    final label = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 12,
      color: c.labelTertiary,
      fontFeatures: _tabular,
    );

    final chart = hours == null
        ? Shimmer(
            child: CustomPaint(
              size: const Size.fromHeight(height),
              painter: _BarsPainter(
                shares: _sample,
                current: -1,
                grow: 1,
                bar: c.fill,
                past: c.fill,
                tick: c.separator,
                grid: c.separator,
              ),
            ),
          )
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutExpo,
            builder: (context, grow, _) {
              final top = hours.fold(1, (a, b) => a > b ? a : b);
              return CustomPaint(
                size: const Size.fromHeight(height),
                painter: _BarsPainter(
                  shares: [
                    for (var i = 0; i < 24; i++) i > hour ? 0 : hours[i] / top,
                  ],
                  current: hour,
                  grow: grow,
                  bar: bar,
                  past: bar.withValues(alpha: dark ? 0.45 : 0.35),
                  tick: c.separatorStrong,
                  grid: c.separator,
                ),
              );
            },
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: hours == null
              ? 'Stories by hour, loading'
              : 'Stories by hour: ${hours.take(hour + 1).join(', ')}',
          child: chart,
        ),
        const SizedBox(height: AppSpace.s),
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

class _BarsPainter extends CustomPainter {
  const _BarsPainter({
    required this.shares,
    required this.current,
    required this.grow,
    required this.bar,
    required this.past,
    required this.tick,
    required this.grid,
  });

  /// 0–1 per hour; 0 draws a tick on the baseline.
  final List<double> shares;
  final int current;
  final double grow;
  final Color bar;
  final Color past;
  final Color tick;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final slot = size.width / shares.length;
    final width = (slot * 0.62).clamp(2.0, 24.0);
    canvas.drawLine(
      Offset(0, h - 0.5),
      Offset(size.width, h - 0.5),
      Paint()
        ..color = grid
        ..strokeWidth = 1,
    );
    for (var i = 0; i < shares.length; i++) {
      final x = i * slot + (slot - width) / 2;
      final share = shares[i];
      if (share <= 0) {
        canvas.drawRect(
          Rect.fromLTWH(x, h - 3, width, 3),
          Paint()..color = tick,
        );
        continue;
      }
      final tall = (share * h * grow).clamp(6.0, h);
      final radius = Radius.circular(width / 2);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, h - tall, width, tall),
          topLeft: radius,
          topRight: radius,
        ),
        Paint()..color = i == current ? bar : past,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.grow != grow ||
      old.current != current ||
      old.bar != bar ||
      old.shares.length != shares.length ||
      !_same(old.shares, shares);

  static bool _same(List<double> a, List<double> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
