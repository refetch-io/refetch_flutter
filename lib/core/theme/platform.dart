import 'package:flutter/material.dart';

/// Whether this context renders the Apple look (iOS and macOS).
bool isApple(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};
