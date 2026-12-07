import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics_providers.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/inset_section.dart';

/// The analytics switch in Account. Anonymous usage analytics are on by
/// default (as on refetch.io) and stop the moment this is turned off.
class PrivacySettings extends ConsumerWidget {
  const PrivacySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(analyticsConsentProvider);
    return InsetSection(
      title: 'Privacy',
      footer:
          'Which screens and features get used, so we know what to improve. '
          'Never your name, email or what you write.',
      children: [
        SectionRow(
          title: 'Share anonymous usage data',
          trailing: AppSwitch(
            value: consent.value ?? false,
            onChanged: consent.isLoading
                ? null
                : (value) => ref
                      .read(analyticsConsentProvider.notifier)
                      .setEnabled(value),
          ),
        ),
      ],
    );
  }
}
