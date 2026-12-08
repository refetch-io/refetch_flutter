import 'package:flutter/cupertino.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'platform.dart';

/// Icons in each platform's own set, as Beep does: SF Symbols style
/// (Cupertino) on Apple platforms, Material Symbols Rounded elsewhere.
/// Material Symbols draw outlined; render `*Selected` with `fill: 1`.
class AppIcons {
  const AppIcons._(this._apple);

  static const _cupertino = AppIcons._(true);
  static const _material = AppIcons._(false);

  static AppIcons of(BuildContext context) =>
      isApple(context) ? _cupertino : _material;

  final bool _apple;

  IconData _pick(IconData apple, IconData material) =>
      _apple ? apple : material;

  IconData get home => _pick(CupertinoIcons.house, Symbols.home_rounded);
  IconData get homeSelected => _pick(CupertinoIcons.house_fill, Symbols.home_rounded);
  IconData get compose =>
      _pick(CupertinoIcons.square_pencil, Symbols.edit_square_rounded);
  IconData get composeSelected =>
      _pick(CupertinoIcons.square_pencil_fill, Symbols.edit_square_rounded);
  IconData get account =>
      _pick(CupertinoIcons.person_crop_circle, Symbols.account_circle_rounded);
  IconData get accountSelected =>
      _pick(CupertinoIcons.person_crop_circle_fill, Symbols.account_circle_rounded);
  IconData get person => _pick(CupertinoIcons.person, Symbols.person_rounded);
  IconData get share => _pick(CupertinoIcons.share, Symbols.share_rounded);
  IconData get comment =>
      _pick(CupertinoIcons.chat_bubble, Symbols.chat_bubble_rounded);
  IconData get comments =>
      _pick(CupertinoIcons.chat_bubble_2, Symbols.forum_rounded);
  IconData get reply =>
      _pick(CupertinoIcons.arrowshape_turn_up_left, Symbols.reply_rounded);
  IconData get up =>
      _pick(CupertinoIcons.chevron_up, Symbols.keyboard_arrow_up_rounded);
  IconData get down =>
      _pick(CupertinoIcons.chevron_down, Symbols.keyboard_arrow_down_rounded);
  IconData get lock => _pick(CupertinoIcons.lock, Symbols.lock_rounded);
  IconData get news => _pick(CupertinoIcons.news, Symbols.newspaper_rounded);
  IconData get offline => _pick(CupertinoIcons.wifi_slash, Symbols.wifi_off_rounded);
  IconData get error =>
      _pick(CupertinoIcons.exclamationmark_circle, Symbols.error_rounded);
  IconData get openExternal =>
      _pick(CupertinoIcons.arrow_up_right_square, Symbols.open_in_new_rounded);
  IconData get notificationsOff =>
      _pick(CupertinoIcons.bell_slash, Symbols.notifications_off_rounded);
  IconData get chevron =>
      _pick(CupertinoIcons.chevron_right, Symbols.chevron_right_rounded);
  IconData get close => _pick(CupertinoIcons.xmark, Symbols.close_rounded);
  IconData get globe => _pick(CupertinoIcons.globe, Symbols.public_rounded);
  IconData get channels => _pick(CupertinoIcons.number_square, Symbols.tag_rounded);
  IconData get channelsSelected =>
      _pick(CupertinoIcons.number_square_fill, Symbols.tag_rounded);
  IconData get stats => _pick(CupertinoIcons.chart_bar, Symbols.bar_chart_rounded);
  IconData get statsSelected =>
      _pick(CupertinoIcons.chart_bar_fill, Symbols.bar_chart_rounded);
  IconData get search => _pick(CupertinoIcons.search, Symbols.search_rounded);
  IconData get trendUp =>
      _pick(CupertinoIcons.arrow_up_right, Symbols.trending_up_rounded);
  IconData get trendDown =>
      _pick(CupertinoIcons.arrow_down_right, Symbols.trending_down_rounded);
  IconData get calendar => _pick(CupertinoIcons.calendar, Symbols.calendar_today_rounded);
  IconData get verified =>
      _pick(CupertinoIcons.checkmark_seal_fill, Symbols.verified_rounded);
  IconData get bookmark =>
      _pick(CupertinoIcons.bookmark, Symbols.bookmark_rounded);
  IconData get bookmarkSelected =>
      _pick(CupertinoIcons.bookmark_fill, Symbols.bookmark_rounded);
  IconData get bell => _pick(CupertinoIcons.bell, Symbols.notifications_rounded);
  IconData get mute =>
      _pick(CupertinoIcons.eye_slash, Symbols.visibility_off_rounded);
  IconData get unmute => _pick(CupertinoIcons.eye, Symbols.visibility_rounded);
  IconData get flag => _pick(CupertinoIcons.flag, Symbols.flag_rounded);
  IconData get more =>
      _pick(CupertinoIcons.ellipsis, Symbols.more_horiz_rounded);
}
