import 'package:flutter/material.dart';

import '../theme/platform.dart';
import '../theme/app_theme.dart';
import '../theme/app_icons.dart';

/// An inset grouped list section, as in iOS Settings: an optional caption,
/// rows on one rounded card with hairlines between, and a footnote.
class InsetSection extends StatelessWidget {
  const InsetSection({
    super.key,
    this.title,
    this.footer,
    this.action,
    required this.children,
  });

  final String? title;

  /// A link at the end of the title, such as "See all".
  final ({String label, VoidCallback onTap})? action;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              0,
              AppSpace.l,
              AppSpace.s,
            ),
            child: Row(
              children: [
                // The site's `SectionLabel`.
                Expanded(
                  child: Text(
                    title!.toUpperCase(),
                    style: text.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.72,
                      color: c.labelTertiary,
                    ),
                  ),
                ),
                if (action != null)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: action!.onTap,
                    child: Text(
                      action!.label,
                      style: text.labelMedium?.copyWith(color: c.brandText),
                    ),
                  ),
              ],
            ),
          ),
        DecoratedBox(
          decoration: AppTheme.cardDecoration(c),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const Divider(indent: AppSpace.l, height: 0.5),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.l,
              AppSpace.s,
              AppSpace.l,
              0,
            ),
            child: Text(
              footer!,
              style: text.bodySmall?.copyWith(color: c.labelTertiary),
            ),
          ),
      ],
    );
  }
}

/// A row in an [InsetSection]: a title, an optional subtitle and a trailing
/// control. Rows that lead somewhere get a chevron.
class SectionRow extends StatelessWidget {
  const SectionRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// A widget before the title in place of [icon], such as a channel icon.
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.m,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpace.m),
            ] else if (icon != null) ...[
              Icon(icon, size: 20, color: destructive ? c.down : c.brandText),
              const SizedBox(width: AppSpace.m),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.bodyLarge?.copyWith(
                      color: destructive ? c.down : c.label,
                      height: 1.3,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: text.bodySmall?.copyWith(color: c.labelTertiary),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpace.m),
              trailing!,
            ] else if (onTap != null && !destructive) ...[
              const SizedBox(width: AppSpace.s),
              Icon(
                AppIcons.of(context).chevron,
                size: isApple(context) ? 16 : 20,
                color: c.labelQuaternary,
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

/// A form field with its label above it (the site's `Field`).
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.colors.labelSecondary,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        child,
      ],
    );
  }
}

/// A dashboard section's title over its cards, level with their edges, with
/// an optional link to the rest (Beep's `Heading`), in Refetch's title type.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.action});

  final String title;
  final ({String label, VoidCallback onTap})? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: text.titleLarge),
            ),
          ),
          if (action case final action?)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: action.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
                child: Text(
                  action.label,
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: context.colors.brandText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
