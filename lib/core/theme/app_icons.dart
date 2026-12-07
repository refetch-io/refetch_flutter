import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Whether this context renders the Apple look (iOS and macOS).
bool isApple(BuildContext context) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};

/// The app's icons in each platform's own set: SF-style Cupertino icons on
/// Apple platforms, Material Symbols elsewhere.
class AppIcons {
  const AppIcons._(this._apple);

  static const _cupertino = AppIcons._(true);
  static const _material = AppIcons._(false);

  static AppIcons of(BuildContext context) =>
      isApple(context) ? _cupertino : _material;

  final bool _apple;

  IconData _pick(IconData apple, IconData material) =>
      _apple ? apple : material;

  IconData get compose =>
      _pick(CupertinoIcons.square_pencil, Icons.edit_square);
  IconData get account =>
      _pick(CupertinoIcons.person_crop_circle, Icons.account_circle_outlined);
  IconData get person => _pick(CupertinoIcons.person, Icons.person_outline);
  IconData get share => _pick(CupertinoIcons.share, Icons.share_outlined);
  IconData get comment =>
      _pick(CupertinoIcons.chat_bubble, Icons.mode_comment_outlined);
  IconData get comments =>
      _pick(CupertinoIcons.chat_bubble_2, Icons.forum_outlined);
  IconData get reply =>
      _pick(CupertinoIcons.arrowshape_turn_up_left, Icons.reply);
  IconData get up => _pick(CupertinoIcons.arrow_up, Icons.arrow_upward);
  IconData get down => _pick(CupertinoIcons.arrow_down, Icons.arrow_downward);
  IconData get lock => _pick(CupertinoIcons.lock, Icons.lock_outline);
  IconData get news => _pick(CupertinoIcons.news, Icons.newspaper);
  IconData get offline => _pick(CupertinoIcons.wifi_slash, Icons.wifi_off);
  IconData get error =>
      _pick(CupertinoIcons.exclamationmark_circle, Icons.error_outline);
  IconData get openExternal =>
      _pick(CupertinoIcons.arrow_up_right_square, Icons.open_in_new);
  IconData get notificationsOff =>
      _pick(CupertinoIcons.bell_slash, Icons.notifications_off_outlined);
  IconData get chevron =>
      _pick(CupertinoIcons.chevron_right, Icons.chevron_right);
  IconData get close => _pick(CupertinoIcons.xmark, Icons.close);
}
