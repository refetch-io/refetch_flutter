import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inset_section.dart';
import '../../../core/widgets/skeleton.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../channels/data/channel_repository.dart';
import '../../people/presentation/person_parts.dart';
import '../../topics/domain/topic.dart';
import '../data/mutes_repository.dart';
import 'moderation_actions.dart';

/// What's muted, grouped as on the web's settings, each with Unmute.
class MutesScreen extends ConsumerWidget {
  const MutesScreen({super.key});

  static const _groups = [
    (kind: 'channel', title: 'Channels'),
    (kind: 'topic', title: 'Topics'),
    (kind: 'domain', title: 'Sites'),
    (kind: 'keyword', title: 'Words'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(mutesProvider);
    final signedIn = ref.watch(currentUserProvider) != null;
    final catalog = ref.watch(channelCatalogProvider).value;
    final mutes = async.value;
    const gap = SizedBox(height: AppSpace.xxl);

    Widget unmute(VoidCallback onPressed) =>
        TextButton(onPressed: onPressed, child: const Text('Unmute'));

    final Widget body;
    if (mutes == null) {
      body = SliverPadding(
        padding: readingPadding(context, top: AppSpace.l),
        sliver: SliverToBoxAdapter(
          child: SkeletonCard(count: 4, row: (i) => RowSkeleton(seed: i)),
        ),
      );
    } else if (mutes.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: AppIcons.of(context).mute,
          title: 'Nothing muted',
          message: signedIn
              ? 'Every story can reach your feeds. Mute a person, site or '
                    'channel from a story’s menu.'
              : 'Every story can reach your feeds. Mute a person from a '
                    'story’s menu; sign in to mute sites and channels too.',
        ),
      );
    } else {
      body = SliverPadding(
        padding: readingPadding(context, top: AppSpace.l),
        sliver: SliverList.list(
          children: [
            if (mutes.authors.isNotEmpty) ...[
              InsetSection(
                title: 'People',
                footer: 'Their stories and comments are hidden on this device.',
                children: [
                  for (final author in mutes.authors)
                    SectionRow(
                      leading: PersonAvatar(name: author.name),
                      title: author.name,
                      trailing: unmute(
                        () => setAuthorMuted(
                          context,
                          ref,
                          author.id,
                          author.name,
                          false,
                        ),
                      ),
                    ),
                ],
              ),
              gap,
            ],
            for (final group in _groups)
              if (mutes.mutes.where((m) => m.kind == group.kind).toList()
                  case final list when list.isNotEmpty) ...[
                InsetSection(
                  title: group.title,
                  children: [
                    for (final mute in list)
                      Builder(
                        builder: (context) {
                          final label = switch (mute.kind) {
                            'channel' =>
                              catalog?.byId(mute.value)?.name ?? mute.value,
                            'topic' => topicDisplayLabel(
                              labelFromKey(mute.value),
                            ),
                            _ => mute.value,
                          };
                          return SectionRow(
                            title: label,
                            trailing: unmute(
                              () => setMuted(
                                context,
                                ref,
                                mute.kind,
                                mute.value,
                                label,
                                false,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
                gap,
              ],
            Text(
              'Hidden from Top, New, Show and Following. Channel, topic and '
              'site pages still show everything.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.colors.labelTertiary,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Muted')),
      body: RefreshableScrollView(
        onRefresh: () => ref.refresh(mutesProvider.future),
        slivers: [body],
      ),
    );
  }
}
