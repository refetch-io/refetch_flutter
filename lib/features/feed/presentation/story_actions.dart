import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/navigation.dart';
import '../../../core/share/share_story.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/action_sheet.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../channels/data/channel_repository.dart';
import '../../moderation/presentation/moderation_actions.dart';
import '../../saves/data/saves_repository.dart';
import '../../saves/presentation/save_actions.dart';
import '../domain/post.dart';

/// What a long press on a story row, or a thread's More button, offers.
Future<void> showStoryActions(
  BuildContext context,
  WidgetRef ref,
  Post post, {
  required String source,
}) {
  final icons = AppIcons.of(context);
  final saved = ref.read(savesProvider.notifier).isSaved(post.id);
  final userId = post.userId;
  final own = userId != null && userId == ref.read(currentUserProvider)?.id;
  final channel = ref
      .read(channelCatalogProvider)
      .value
      ?.forPost(channel: post.channel, topics: post.topics);
  return showActionSheet(
    context,
    title: post.title,
    actions: [
      SheetAction(
        label: saved ? 'Remove from saved' : 'Save for later',
        icon: saved ? icons.bookmarkSelected : icons.bookmark,
        onPressed: () => toggleSave(context, ref, post.id),
      ),
      if (userId != null && userId.isNotEmpty)
        SheetAction(
          label: 'View ${post.author}’s profile',
          icon: icons.person,
          onPressed: () => pushDetail(context, '/users/$userId'),
        ),
      SheetAction(
        label: 'Share',
        icon: icons.share,
        onPressed: () => shareStory(context, ref, post, source: source),
      ),
      if (userId != null && userId.isNotEmpty && !own)
        muteAuthorAction(context, ref, userId: userId, name: post.author),
      if (post.domain.isNotEmpty)
        muteAction(
          context,
          ref,
          kind: 'domain',
          value: post.domain,
          label: post.domain,
        ),
      if (channel != null)
        muteAction(
          context,
          ref,
          kind: 'channel',
          value: channel.id,
          label: channel.name,
        ),
      if (!own)
        reportAction(context, ref, resourceType: 'post', resourceId: post.id),
    ],
  );
}
