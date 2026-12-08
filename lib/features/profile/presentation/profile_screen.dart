import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/inset_section.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../settings/presentation/notification_settings.dart';
import '../../settings/presentation/privacy_settings.dart';
import '../../../core/theme/app_icons.dart';

/// Account screen: who is signed in, notification and privacy settings, and
/// signing out, as inset grouped sections; a sign-in prompt when signed out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    const gap = SizedBox(height: AppSpace.xxl);

    return AdaptivePage(
      title: 'Account',
      slivers: [
        SliverPadding(
          padding: readingPadding(context, top: AppSpace.l),
          sliver: SliverList.list(
            children: [
              if (user == null)
                InsetSection(
                  footer: 'Sign in to vote, comment and get replies.',
                  children: [
                    SectionRow(
                      icon: AppIcons.of(context).person,
                      title: 'Sign in',
                      onTap: () => context.push('/signin'),
                    ),
                    SectionRow(
                      title: 'Create an account',
                      onTap: () => context.push('/signup'),
                    ),
                  ],
                )
              else ...[
                _ProfileCard(name: user.displayName, email: user.email),
                gap,
                InsetSection(
                  children: [
                    SectionRow(
                      icon: AppIcons.of(context).bookmark,
                      title: 'Saved',
                      onTap: () => context.push('/profile/saved'),
                    ),
                  ],
                ),
                gap,
                const NotificationSettings(),
              ],
              gap,
              const PrivacySettings(),
              gap,
              InsetSection(
                children: [
                  SectionRow(
                    title: 'Open-source licences',
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'Refetch',
                    ),
                  ),
                ],
              ),
              if (user != null) ...[
                gap,
                InsetSection(
                  children: [
                    SectionRow(
                      title: 'Sign out',
                      destructive: true,
                      onTap: () => _signOut(context, ref),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Sign out?',
      message: 'You can sign back in at any time.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (confirmed) await ref.read(authControllerProvider.notifier).signOut();
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: AppTheme.cardDecoration(c),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.l),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: c.brandTint,
              foregroundColor: c.brandText,
              child: Text(
                name.characters.first.toUpperCase(),
                style: text.headlineSmall?.copyWith(color: c.brandText),
              ),
            ),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    style: text.bodyMedium?.copyWith(color: c.labelSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
