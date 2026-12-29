import 'package:flutter/cupertino.dart';

/// ahead's one icon set: thin, rounded, iOS-style line icons (bundled with
/// `cupertino_icons`). Screens use these names, never raw icon constants, so
/// one meaning always has one icon.
abstract final class AheadIcons {
  // Tabs (line when idle, filled when selected).
  static const home = CupertinoIcons.house;
  static const homeFilled = CupertinoIcons.house_fill;
  static const calendar = CupertinoIcons.calendar;
  static const courses = CupertinoIcons.book;
  static const coursesFilled = CupertinoIcons.book_fill;
  static const assignments = CupertinoIcons.square_list;
  static const assignmentsFilled = CupertinoIcons.square_list_fill;
  static const more = CupertinoIcons.ellipsis_circle;
  static const moreFilled = CupertinoIcons.ellipsis_circle_fill;

  // Brand.
  static const cloud = CupertinoIcons.cloud_fill;

  // Content.
  static const lecture = CupertinoIcons.rectangle_on_rectangle_angled;
  static const material = CupertinoIcons.doc_text;
  static const summaryReady = CupertinoIcons.sparkles;
  static const summaryWaiting = CupertinoIcons.hourglass;
  static const time = CupertinoIcons.clock;
  static const place = CupertinoIcons.location_solid;
  static const deadlineMoved = CupertinoIcons.arrow_2_circlepath;
  static const done = CupertinoIcons.checkmark_circle_fill;
  static const sample = CupertinoIcons.doc_text;
  static const noMaterials = CupertinoIcons.folder_badge_minus;
  static const thumbUp = CupertinoIcons.hand_thumbsup;
  static const thumbUpFilled = CupertinoIcons.hand_thumbsup_fill;
  static const thumbDown = CupertinoIcons.hand_thumbsdown;
  static const thumbDownFilled = CupertinoIcons.hand_thumbsdown_fill;

  // Actions and system.
  static const bell = CupertinoIcons.bell;
  static const bellOff = CupertinoIcons.bell_slash;
  static const settings = CupertinoIcons.gear_alt;
  static const signOut = CupertinoIcons.square_arrow_left;
  static const addPerson = CupertinoIcons.person_crop_circle_badge_plus;
  static const link = CupertinoIcons.link;
  static const add = CupertinoIcons.plus;
  static const delete = CupertinoIcons.trash;
  static const show = CupertinoIcons.eye;
  static const hide = CupertinoIcons.eye_slash;
  static const help = CupertinoIcons.question_circle;
  static const info = CupertinoIcons.info_circle;
  static const error = CupertinoIcons.exclamationmark_circle;
  static const offline = CupertinoIcons.wifi_slash;
  static const empty = CupertinoIcons.tray;
  static const notFound = CupertinoIcons.search;
  static const confirm = CupertinoIcons.checkmark_alt;

  /// Back arrow; mirrors itself in right-to-left layouts.
  static const back = CupertinoIcons.back;
}
