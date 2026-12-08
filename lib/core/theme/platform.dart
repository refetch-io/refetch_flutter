import 'package:adaptive_platform_ui/adaptive_platform_ui.dart' show PlatformInfo;
import 'package:flutter/material.dart';

/// Whether this context renders the Apple look (iOS and macOS).
bool isApple(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};

/// Whether the shell shows the system Liquid Glass tab bar (iOS 26+), which
/// carries Search as its own tab.
bool get hasNativeTabBar => PlatformInfo.isIOS26OrHigher();
