import 'package:flutter/material.dart';

import '../../../core/router/navigation.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/inset_section.dart';
import '../../feed/data/feed_repository.dart';
import '../../feed/presentation/feed_page.dart';
import '../domain/past_day.dart';

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Past front pages: every day since Refetch began, grouped by month.
class PastDays extends StatelessWidget {
  const PastDays({super.key});

  @override
  Widget build(BuildContext context) {
    final months = <String, List<String>>{};
    for (final day in recentDays(count: 1000)) {
      months.putIfAbsent(day.substring(0, 7), () => []).add(day);
    }
    final entries = months.entries.toList();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: readingPadding(context),
          sliver: SliverList.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 24),
            itemBuilder: (context, index) {
              final MapEntry(key: month, value: days) = entries[index];
              final title =
                  '${_monthNames[int.parse(month.substring(5)) - 1]} '
                  '${month.substring(0, 4)}';
              return InsetSection(
                title: title,
                children: [
                  for (final day in days)
                    SectionRow(
                      title: formatDay(day),
                      onTap: () => pushDetail(context, '/past/$day'),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The best stories posted on one UTC day.
class PastDayScreen extends StatelessWidget {
  const PastDayScreen({super.key, required this.day});

  final String day;

  @override
  Widget build(BuildContext context) {
    return FeedPage(
      title: formatDay(day, weekday: false),
      feeds: {'Top': () => PostFeed.day(day)},
    );
  }
}
