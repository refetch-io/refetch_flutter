import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/navigation.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../data/people_repository.dart';
import '../domain/person.dart';

/// The seal after a verified person's name; nothing for everyone else.
class VerifiedBadge extends ConsumerWidget {
  const VerifiedBadge({
    super.key,
    required this.userId,
    this.size = 14,
    this.padding = const EdgeInsets.only(left: 3),
    this.verification,
  });

  final String? userId;
  final double size;

  /// Space around the badge, only when there is one.
  final EdgeInsets padding;

  /// Use this badge rather than looking [userId] up, as a profile does.
  final Verification? verification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge =
        verification ??
        (userId == null
            ? null
            : ref.watch(verifiedPeopleProvider).value?[userId]);
    if (badge == null) return const SizedBox.shrink();
    final c = context.colors;
    return Padding(
      padding: padding,
      child: Tooltip(
        message: badge.label,
        child: Icon(
          AppIcons.of(context).verified,
          size: size,
          fill: 1,
          semanticLabel: badge.label,
          color: badge.isBot ? c.verifiedBot : c.verifiedRefetcher,
        ),
      ),
    );
  }
}

/// A person's name with their badge; tapping opens their profile.
class AuthorName extends StatelessWidget {
  const AuthorName({
    super.key,
    required this.name,
    required this.userId,
    this.style,
    this.badgeSize = 14,
  });

  final String name;
  final String? userId;
  final TextStyle? style;
  final double badgeSize;

  @override
  Widget build(BuildContext context) {
    final userId = this.userId;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        VerifiedBadge(userId: userId, size: badgeSize),
      ],
    );
    if (userId == null || userId.isEmpty) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pushDetail(context, '/users/$userId'),
      child: row,
    );
  }
}
