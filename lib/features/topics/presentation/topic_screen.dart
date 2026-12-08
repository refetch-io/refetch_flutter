import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feed/data/feed_repository.dart';
import '../../feed/presentation/feed_page.dart';
import '../data/topic_repository.dart';
import '../domain/topic.dart';

/// Stories about one topic: the month's best, or everything newest first.
class TopicScreen extends ConsumerWidget {
  const TopicScreen({super.key, required this.topicKey});

  final String topicKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic =
        ref.watch(topicProvider(topicKey)).value ??
        Topic(
          key: topicKey,
          label: topicDisplayLabel(labelFromKey(topicKey)),
          articleCount: 0,
        );
    return FeedPage(
      // Keyed so the feed reloads once the stored label arrives.
      key: ValueKey(topic.label),
      title: '#${topic.label}',
      feeds: {
        'Top': () => PostFeed.topic(topic, top: true),
        'New': () => PostFeed.topic(topic, top: false),
      },
    );
  }
}
