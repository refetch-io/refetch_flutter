import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/platform.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../data/feed_repository.dart';
import 'feed_list.dart';

/// A pushed screen listing one set of stories (a channel, topic, domain or
/// day), with an optional header and a switch between its sorts.
class FeedPage extends StatefulWidget {
  const FeedPage({
    super.key,
    required this.title,
    required this.feeds,
    this.header,
    this.mutes = MuteScope.authors,
  });

  final String title;

  /// Sort label → feed, in switch order. One entry shows no switch.
  final Map<String, PostFeed Function()> feeds;
  final Widget? header;
  final MuteScope mutes;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  late String _sort = widget.feeds.keys.first;

  void _select(String? sort) {
    if (sort == null || sort == _sort) return;
    HapticFeedback.selectionClick();
    setState(() => _sort = sort);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sorts = widget.feeds.keys.toList();
    final inset = readingPadding(context, top: 0, bottom: 0);
    final top = [
      if (widget.header != null || sorts.length > 1)
        SliverPadding(
          padding: inset.copyWith(top: AppSpace.s, bottom: AppSpace.m),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?widget.header,
                if (widget.header != null && sorts.length > 1)
                  const SizedBox(height: AppSpace.l),
                if (sorts.length > 1)
                  isApple(context)
                      ? CupertinoSlidingSegmentedControl<String>(
                          groupValue: _sort,
                          thumbColor: c.thumb,
                          backgroundColor: c.fill,
                          onValueChanged: _select,
                          children: {
                            for (final sort in sorts)
                              sort: Text(
                                sort,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                          },
                        )
                      : SegmentedButton<String>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: c.brandTint,
                            selectedForegroundColor: c.brandText,
                            foregroundColor: c.labelSecondary,
                            side: BorderSide(color: c.separator),
                          ),
                          segments: [
                            for (final sort in sorts)
                              ButtonSegment(value: sort, label: Text(sort)),
                          ],
                          selected: {_sort},
                          onSelectionChanged: (s) => _select(s.first),
                        ),
              ],
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FeedList(
        key: ValueKey(_sort),
        feed: widget.feeds[_sort]!,
        header: top,
        mutes: widget.mutes,
      ),
    );
  }
}
