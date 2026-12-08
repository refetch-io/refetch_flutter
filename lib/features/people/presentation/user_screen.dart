import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/format/count.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_message.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../channels/presentation/channel_parts.dart';
import '../../feed/data/feed_repository.dart';
import '../../feed/presentation/feed_list.dart' show MuteScope;
import '../../feed/presentation/feed_page.dart';
import '../data/people_repository.dart';
import '../domain/person.dart';
import 'person_parts.dart';
import 'verified_badge.dart';

/// Someone's profile: who they are, their counts and a Follow button over
/// their stories.
class UserScreen extends ConsumerWidget {
  const UserScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(profileProvider(userId));
    if (async.error case final error?) {
      final missing = error is ApiException && error.statusCode == 404;
      return Scaffold(
        appBar: AppBar(),
        body: missing
            ? EmptyState(
                icon: AppIcons.of(context).person,
                title: 'Nobody here',
                message:
                    'This profile doesn’t exist, or this person hasn’t '
                    'posted yet.',
              )
            : EmptyState(
                icon: errorKind(error) == 'network'
                    ? AppIcons.of(context).offline
                    : AppIcons.of(context).error,
                title: "Couldn't load this profile",
                message: messageForError(error),
                detail: kDebugMode ? detailForError(error) : null,
                action: OutlinedButton(
                  onPressed: () => ref.invalidate(profileProvider(userId)),
                  child: const Text('Try again'),
                ),
              ),
      );
    }
    return FeedPage(
      title: async.value?.name ?? '',
      header: _ProfileHeader(profile: async.value),
      feeds: {'Stories': () => PostFeed.person(userId)},
      mutes: MuteScope.none,
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.profile});

  /// Null while loading.
  final Profile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final profile = this.profile;
    if (profile == null) {
      return Shimmer(
        child: Container(
          padding: const EdgeInsets.all(AppSpace.l),
          decoration: AppTheme.cardDecoration(c),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Bone(width: 56, height: 56, radius: 28),
                  SizedBox(width: AppSpace.m),
                  Bone(width: 140, height: 20),
                ],
              ),
              SizedBox(height: AppSpace.l),
              Bone(height: 13),
              SizedBox(height: AppSpace.l),
              Bone(height: 40, radius: 20),
            ],
          ),
        ),
      );
    }

    // Follows made here move the follower count before a refresh does.
    final override = ref.watch(followProvider)[profile.id];
    final was = profile.viewer?.following ?? false;
    final followers =
        profile.followers +
        (override == null || override == was ? 0 : (override ? 1 : -1));

    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: AppTheme.cardDecoration(c),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PersonAvatar(name: profile.name, size: 56),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.name,
                            style: text.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        VerifiedBadge(
                          userId: profile.id,
                          verification: profile.verified,
                          size: 18,
                          padding: const EdgeInsets.only(left: AppSpace.xs),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        '${formatCount(profile.karma)} karma',
                        if (profile.joinedAt case final joined?)
                          'Joined ${_monthYear(joined)}',
                      ].join('  ·  '),
                      style: text.bodySmall?.copyWith(color: c.labelTertiary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (profile.bio.isNotEmpty) ...[
            const SizedBox(height: AppSpace.m),
            Text(
              profile.bio,
              style: text.bodyMedium?.copyWith(color: c.labelSecondary),
            ),
          ],
          if (profile.website case final website?) ...[
            const SizedBox(height: AppSpace.m),
            Align(
              alignment: Alignment.centerLeft,
              child: Pill(
                label: Uri.tryParse(website)?.host ?? website,
                onTap: () => launchUrl(
                  Uri.parse(website),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.l),
          Divider(height: 0.5, color: c.separator),
          const SizedBox(height: AppSpace.m),
          Row(
            children: [
              _Count(label: 'Stories', value: profile.stories),
              _Count(
                label: 'Followers',
                value: followers,
                onTap: () =>
                    pushDetail(context, '/users/${profile.id}/followers'),
              ),
              _Count(
                label: 'Following',
                value: profile.following,
                onTap: () =>
                    pushDetail(context, '/users/${profile.id}/following'),
              ),
            ],
          ),
          if (profile.followable) ...[
            const SizedBox(height: AppSpace.l),
            FollowButton(
              userId: profile.id,
              name: profile.name,
              following: was,
            ),
          ],
        ],
      ),
    );
  }

  static String _monthYear(DateTime time) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final local = time.toLocal();
    return '${months[local.month - 1]} ${local.year}';
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value, this.onTap});

  final String label;
  final int value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Text(
              // Appwrite stops counting here (Scout's stories).
              value >= 5000 ? '5,000+' : formatCount(value),
              style: TextStyle(
                fontFamily: AppTheme.display,
                fontSize: 20,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: c.label,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              style: text.bodySmall?.copyWith(
                color: onTap == null ? c.labelTertiary : c.brandText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
