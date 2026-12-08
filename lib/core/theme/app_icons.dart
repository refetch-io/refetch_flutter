import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'platform.dart';

/// Icons in each platform's own set, as Beep does: SF Symbols style
/// (Cupertino) on Apple platforms, Material Symbols elsewhere.
class AppIcons {
  const AppIcons._(this._apple);

  static const _cupertino = AppIcons._(true);
  static const _material = AppIcons._(false);

  static AppIcons of(BuildContext context) =>
      isApple(context) ? _cupertino : _material;

  final bool _apple;

  IconData _pick(IconData apple, IconData material) =>
      _apple ? apple : material;

  IconData get home => _pick(CupertinoIcons.house, Icons.home_outlined);
  IconData get homeSelected => _pick(CupertinoIcons.house_fill, Icons.home);
  IconData get compose =>
      _pick(CupertinoIcons.square_pencil, Icons.edit_outlined);
  IconData get composeSelected =>
      _pick(CupertinoIcons.square_pencil_fill, Icons.edit_square);
  IconData get account =>
      _pick(CupertinoIcons.person_crop_circle, Icons.account_circle_outlined);
  IconData get accountSelected =>
      _pick(CupertinoIcons.person_crop_circle_fill, Icons.account_circle);
  IconData get person => _pick(CupertinoIcons.person, Icons.person_outline);
  IconData get share => _pick(CupertinoIcons.share, Icons.share_outlined);
  IconData get comment =>
      _pick(CupertinoIcons.chat_bubble, Icons.mode_comment_outlined);
  IconData get comments =>
      _pick(CupertinoIcons.chat_bubble_2, Icons.forum_outlined);
  IconData get reply =>
      _pick(CupertinoIcons.arrowshape_turn_up_left, Icons.reply);
  IconData get up =>
      _pick(CupertinoIcons.chevron_up, Icons.keyboard_arrow_up_rounded);
  IconData get down =>
      _pick(CupertinoIcons.chevron_down, Icons.keyboard_arrow_down_rounded);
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
  IconData get globe => _pick(CupertinoIcons.globe, Icons.public);
  IconData get channels => _pick(CupertinoIcons.number_square, Icons.tag);
  IconData get channelsSelected =>
      _pick(CupertinoIcons.number_square_fill, Icons.tag);
  IconData get stats => _pick(CupertinoIcons.chart_bar, Icons.bar_chart);
  IconData get statsSelected =>
      _pick(CupertinoIcons.chart_bar_fill, Icons.insert_chart);
  IconData get search => _pick(CupertinoIcons.search, Icons.search);
  IconData get trendUp =>
      _pick(CupertinoIcons.arrow_up_right, Icons.north_east);
  IconData get trendDown =>
      _pick(CupertinoIcons.arrow_down_right, Icons.south_east);
  IconData get calendar => _pick(CupertinoIcons.calendar, Icons.calendar_today);
  IconData get verified =>
      _pick(CupertinoIcons.checkmark_seal_fill, Icons.verified);
}
