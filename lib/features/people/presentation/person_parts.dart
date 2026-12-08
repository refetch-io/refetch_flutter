import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/inset_section.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/people_repository.dart';
import '../domain/person.dart';

/// A round initial on the brand tint, as on the Account card.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.size = 32});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: c.brandTint,
      foregroundColor: c.brandText,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w600,
          color: c.brandText,
        ),
      ),
    );
  }
}

/// A person in a list, leading to their profile.
class PersonRow extends StatelessWidget {
  const PersonRow({super.key, required this.person});

  final PersonCard person;

  @override
  Widget build(BuildContext context) {
    return SectionRow(
      leading: PersonAvatar(name: person.name),
      title: person.name,
      subtitle: person.bio.isEmpty ? null : person.bio,
      onTap: () => pushDetail(context, '/users/${person.id}'),
    );
  }
}

/// Follow / Following, switched at once. Signed-out people go to sign in.
class FollowButton extends ConsumerWidget {
  const FollowButton({
    super.key,
    required this.userId,
    required this.name,
    required this.following,
  });

  final String userId;
  final String name;

  /// What the profile said before any change in this session.
  final bool following;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(followProvider)[userId] ?? following;
    final label = Text(active ? 'Following' : 'Follow');
    void onPressed() => _toggle(context, ref, !active);
    return active
        ? OutlinedButton(onPressed: onPressed, child: label)
        : FilledButton(onPressed: onPressed, child: label);
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool next) async {
    if (ref.read(currentUserProvider) == null) {
      context.push('/signin');
      return;
    }
    HapticFeedback.selectionClick();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(followProvider.notifier).setFollowing(userId, next);
      messenger.showSnackBar(
        SnackBar(content: Text(next ? 'Following $name' : 'Unfollowed $name')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            messageForError(error, fallback: 'Couldn’t update that follow.'),
          ),
        ),
      );
    }
  }
}
