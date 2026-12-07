import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/analytics/analytics_providers.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/network/error_message.dart';
import '../../../core/push/push_providers.dart';
import '../../../core/push/push_topic.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/inset_section.dart';

/// Notification controls in the account page: the OS permission state plus a
/// per-topic enable/disable switch. Each switch subscribes/unsubscribes the
/// device's push target to the Appwrite Messaging topic (client-side).
class NotificationSettings extends ConsumerStatefulWidget {
  const NotificationSettings({super.key});

  @override
  ConsumerState<NotificationSettings> createState() =>
      _NotificationSettingsState();
}

class _NotificationSettingsState extends ConsumerState<NotificationSettings> {
  final Map<PushTopic, bool> _enabled = {};
  bool _loading = true;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = ref.read(pushPreferencesProvider);
    final status = await Permission.notification.status;
    for (final topic in PushTopic.configured) {
      _enabled[topic] = await prefs.isEnabled(topic);
    }
    if (mounted) {
      setState(() {
        _permissionGranted = status.isGranted;
        _loading = false;
      });
    }
  }

  Future<void> _grantPermission() async {
    final granted = await ref
        .read(pushNotificationServiceProvider)
        .requestPermission();
    if (!mounted) return;
    if (!granted) {
      // Likely permanently denied — send the user to system settings.
      final status = await Permission.notification.status;
      if (status.isPermanentlyDenied) await openAppSettings();
    }
    final refreshed = await Permission.notification.status;
    if (mounted) setState(() => _permissionGranted = refreshed.isGranted);
  }

  Future<void> _toggle(PushTopic topic, bool value) async {
    setState(() => _enabled[topic] = value);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (value && !_permissionGranted) await _grantPermission();
      await ref
          .read(pushNotificationServiceProvider)
          .setTopicEnabled(topic, value);
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvents.settingChanged,
            props: {'setting': 'push_${topic.topicId}', 'value': value},
          );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              value
                  ? 'Subscribed to ${topic.label}'
                  : 'Unsubscribed from ${topic.label}',
            ),
          ),
        );
    } catch (error) {
      if (mounted) setState(() => _enabled[topic] = !value);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              messageForError(
                error,
                fallback: 'Could not update subscription.',
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const InsetSection(
        title: 'Notifications',
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
        ],
      );
    }

    final topics = PushTopic.configured;

    return InsetSection(
      title: 'Notifications',
      footer: _permissionGranted
          ? null
          : 'Notifications are off for Refetch in system settings.',
      children: [
        if (!_permissionGranted)
          SectionRow(
            icon: AppIcons.of(context).notificationsOff,
            title: 'Allow notifications',
            onTap: _grantPermission,
          ),
        if (topics.isEmpty)
          const SectionRow(title: 'No notification topics are configured yet.')
        else
          for (final topic in topics)
            SectionRow(
              title: topic.label,
              subtitle: topic.description,
              trailing: AppSwitch(
                value: _enabled[topic] ?? true,
                onChanged: (value) => _toggle(topic, value),
              ),
            ),
      ],
    );
  }
}
