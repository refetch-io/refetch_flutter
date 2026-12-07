import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/site_favicon.dart';
import '../data/feed_repository.dart';
import 'feed_page.dart';

/// Every story from one site (the web's `/from/:domain`).
class DomainScreen extends StatelessWidget {
  const DomainScreen({super.key, required this.domain});

  final String domain;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return FeedPage(
      title: domain,
      header: Container(
        padding: const EdgeInsets.all(AppSpace.l),
        decoration: AppTheme.cardDecoration(c),
        child: Row(
          children: [
            SiteFavicon(domain: domain, size: 40),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(domain, style: text.titleLarge),
                  Text(
                    'Stories shared from this site',
                    style: text.bodySmall?.copyWith(color: c.labelTertiary),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Open site',
              icon: Icon(AppIcons.of(context).openExternal, size: 20),
              onPressed: () => launchUrl(
                Uri.https(domain),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ),
      feeds: {
        'Top': () => PostFeed.domain(domain, top: true),
        'New': () => PostFeed.domain(domain, top: false),
      },
    );
  }
}
