// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ahead';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignUpTitle => 'Sign up';

  @override
  String get authWelcome => 'Welcome to ahead';

  @override
  String get authSignUpIntro =>
      'Create an account and start preparing for lectures.';

  @override
  String get authNameLabel => 'Name';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authPasswordHint => 'At least 8 characters, a letter and a digit';

  @override
  String get authSignInAction => 'Sign in';

  @override
  String get authSignUpAction => 'Create account';

  @override
  String get authSigningIn => 'Signing in…';

  @override
  String get authSigningUp => 'Creating account…';

  @override
  String get authGoToSignUp => 'No account? Sign up';

  @override
  String get authGoToSignIn => 'Already have an account? Sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authDemoModeTitle => 'Demo mode';

  @override
  String get authDemoModeBody =>
      'The account is kept only on this device until the app closes; this is not real secure authentication.';

  @override
  String get authNameInvalid => 'Enter a name of 2 to 50 characters';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String get authPasswordWeak =>
      'The password needs at least 8 characters, a letter and a digit';

  @override
  String get authPasswordRequired => 'Enter your password';

  @override
  String get authPasswordsDontMatch => 'The passwords don\'t match';

  @override
  String get authErrorInvalidCredentials =>
      'The email or password is incorrect';

  @override
  String get authErrorEmailInUse => 'An account with this email already exists';

  @override
  String get authErrorNetwork =>
      'No internet connection. Check your connection and try again';

  @override
  String get authErrorUnavailable =>
      'The service is unavailable right now. Try again in a moment';

  @override
  String get authErrorUnknown => 'Something went wrong. Try again';

  @override
  String get coursesConnectTitle => 'Connect Moodle';

  @override
  String get coursesConnectIntro =>
      'Paste your personal Moodle token here. ahead only reads with it and never asks for your Moodle password.';

  @override
  String get coursesTokenLabel => 'Personal Moodle token';

  @override
  String get coursesShowToken => 'Show token';

  @override
  String get coursesHideToken => 'Hide token';

  @override
  String get coursesCheckToken => 'Check token';

  @override
  String get coursesCheckingToken => 'Checking the token…';

  @override
  String get coursesTokenRequired => 'Paste a token';

  @override
  String get coursesHelpTitle => 'How do I get a token?';

  @override
  String get coursesHelpSteps =>
      '1. Open your college\'s Moodle site.\n2. Open the user menu → Preferences → Security keys.\n3. Copy the key of the app service (Moodle mobile web service).\n4. Paste it here. Never paste a password.';

  @override
  String coursesDemoBody(String okToken, String emptyToken) {
    return 'There is no real Moodle connection. For the demo, type $okToken (two courses) or $emptyToken (no courses). Do not paste a real token.';
  }

  @override
  String get coursesTokenInvalid => 'The token is not valid';

  @override
  String get coursesTokenInvalidHelp =>
      'It may be wrong or expired. Copy it again from Moodle.';

  @override
  String get coursesNoActiveCourses => 'No active courses found';

  @override
  String get coursesNoActiveCoursesHelp =>
      'The token is valid, but you have no active courses in Moodle right now.';

  @override
  String get coursesTryAgain => 'Try again';

  @override
  String get coursesChooseTitle => 'Which courses to import?';

  @override
  String get coursesChooseHelp =>
      'Choose one or more courses; you can add more later.';

  @override
  String get coursesImportAction => 'Import courses';

  @override
  String get coursesImporting => 'Importing…';

  @override
  String get coursesMyCoursesTitle => 'My courses';

  @override
  String get coursesAddCourses => 'Add courses';

  @override
  String get coursesNotConnectedTitle => 'You haven\'t connected Moodle yet';

  @override
  String get coursesNotConnectedMessage =>
      'Connect Moodle with a personal token and choose which courses to see here.';

  @override
  String get coursesConnectAction => 'Connect Moodle';

  @override
  String get coursesCoursePageTitle => 'Course page';

  @override
  String get coursesLecturesHeader => 'Lectures';

  @override
  String get coursesMaterialsHeader => 'Materials';

  @override
  String get coursesAssignmentsHeader => 'Assignments';

  @override
  String get coursesNoLectures => 'No lectures in this course yet.';

  @override
  String get coursesNoMaterials => 'No materials in this course yet.';

  @override
  String get coursesNoAssignments => 'No assignments in this course.';

  @override
  String get coursesSubmitted => 'Submitted';

  @override
  String get coursesCourseNotFoundTitle => 'Course not found';

  @override
  String get coursesCourseNotFoundMessage =>
      'The course may not have been imported from Moodle, or Moodle was disconnected.';

  @override
  String get coursesErrorNetwork =>
      'No internet connection. Check your connection and try again';

  @override
  String get coursesErrorUnavailable =>
      'Moodle is unavailable right now. Try again in a moment';

  @override
  String get coursesErrorUnknown => 'Something went wrong. Try again';

  @override
  String coursesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses selected',
      one: '1 course selected',
    );
    return '$_temp0';
  }

  @override
  String coursesLectureTitle(int number, String topic) {
    return 'Lecture $number · $topic';
  }

  @override
  String coursesUpdatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String coursesDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get settingsTitle => 'Settings & privacy';

  @override
  String get settingsNotificationsHeader => 'Notifications';

  @override
  String get settingsNotifyAssignments => 'Assignments and deadlines';

  @override
  String get settingsNotifyAssignmentsHelp =>
      'A reminder 48 hours before a deadline';

  @override
  String get settingsNotifySummaryReady => 'Summary ready before a lecture';

  @override
  String get settingsNotifySummaryReadyHelp =>
      'When the next lecture\'s summary is ready';

  @override
  String get settingsNotifyMoodleChanges => 'Moodle changes';

  @override
  String get settingsNotifyMoodleChangesHelp => 'For example, a moved deadline';

  @override
  String get settingsNotificationsNote =>
      'In demo mode your choices are saved, but no notifications are sent yet.';

  @override
  String get settingsSaveFailed => 'Couldn\'t save. Try again';

  @override
  String get settingsConnectionsHeader => 'Connections';

  @override
  String get settingsMoodle => 'Moodle';

  @override
  String get settingsNotConnected => 'Not connected';

  @override
  String get settingsDisconnect => 'Disconnect';

  @override
  String get settingsConnectMoodle => 'Connect Moodle';

  @override
  String get settingsDisconnectTitle => 'Disconnect Moodle?';

  @override
  String get settingsDisconnectBody =>
      'Courses imported from Moodle will be removed from ahead. You can reconnect at any time.';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsDisconnectFailed => 'Disconnecting failed. Try again';

  @override
  String get settingsAccountHeader => 'Account';

  @override
  String get settingsDeleteAll => 'Delete all data';

  @override
  String get settingsDeleteAllSubtitle => 'Account, connections and marks';

  @override
  String get settingsDeleteExplain =>
      'Your account, the Moodle connection, imported courses, \"submitted\" marks and summary ratings will be deleted. This cannot be undone.';

  @override
  String get settingsDeleteDemoBody =>
      'In demo mode only this session\'s demo data on this device is deleted. There is no server, so nothing is deleted from a server.';

  @override
  String get settingsDeleteWord => 'delete';

  @override
  String get settingsDeleteAction => 'Delete permanently';

  @override
  String get settingsDeleting => 'Deleting…';

  @override
  String get settingsDeleteOffline =>
      'No internet connection, so nothing was deleted. You can try again when the connection is back.';

  @override
  String get settingsDeleteFailed => 'Deleting failed. Try again.';

  @override
  String settingsConnectedSince(String time) {
    return 'Connected · last updated $time';
  }

  @override
  String settingsDeleteConfirmLabel(String word) {
    return 'To confirm, type $word';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navCourses => 'Courses';

  @override
  String get navAssignments => 'Assignments';

  @override
  String get navMore => 'More';

  @override
  String get screenSignIn => 'Sign in & connect';

  @override
  String get screenMyDay => 'My Day';

  @override
  String get screenCalendar => 'Calendar';

  @override
  String get screenCourses => 'My courses';

  @override
  String get screenCourse => 'Course page';

  @override
  String get screenAssignments => 'Assignments';

  @override
  String get screenNotifications => 'Notifications';

  @override
  String get screenSummary => 'Pre-lecture summary';

  @override
  String get screenLectureMode => 'Lecture mode';

  @override
  String get screenPractice => 'Explanation & practice';

  @override
  String get screenSettings => 'Settings & privacy';

  @override
  String get screenMore => 'More';

  @override
  String get placeholderTitle => 'Screen under construction';

  @override
  String get placeholderMessage =>
      'This screen\'s content will be added later.';

  @override
  String get plannedTitle => 'Planned for the next sprint';

  @override
  String get plannedMessage =>
      'This screen isn\'t available in the demo yet. It\'s planned for the next sprint.';

  @override
  String get homeShortcutsHeader => 'Quick access to screens';

  @override
  String get sampleCourse => 'Sample course';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorMessage => 'We couldn\'t load the information.';

  @override
  String get retryAction => 'Try again';

  @override
  String offlineLastUpdated(String time) {
    return 'No connection · last updated $time';
  }

  @override
  String deadlineChangedTag(String from, String to) {
    return 'Deadline changed: $from → $to';
  }

  @override
  String get aiGeneratedLabel => 'AI-generated';

  @override
  String get aiGeneratedSemantics => 'This content was generated by AI';

  @override
  String get myDayNextLectureHeader => 'Next lecture';

  @override
  String get myDayTodayHeader => 'Today\'s lectures';

  @override
  String get myDayWeekHeader => 'Due this week';

  @override
  String get myDayAllAssignments => 'All assignments';

  @override
  String get myDayNoLecturesToday => 'No lectures today';

  @override
  String myDayNextAssignment(String title, String course, String date) {
    return 'Next assignment: $title · $course · due $date';
  }

  @override
  String get myDayNothingDueThisWeek => 'Nothing due this week.';

  @override
  String get myDayToday => 'Today';

  @override
  String get myDayTomorrow => 'Tomorrow';

  @override
  String myDayWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String myDayLectureLine(int number, String topic) {
    return 'Lecture $number · $topic';
  }

  @override
  String get myDaySummaryReady => 'Summary ready';

  @override
  String get myDaySummaryPreparing => 'Summary in preparation';

  @override
  String get myDaySummaryNoMaterials => 'No materials yet';

  @override
  String get myDaySummaryUnavailable => 'Summary unavailable';

  @override
  String get myDaySummaryPartial => 'Partial summary';

  @override
  String get myDayOpenSummary => 'Open the summary';

  @override
  String myDayDueOn(String date) {
    return 'Due $date';
  }

  @override
  String myDayDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: 'Due tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get myDaySubmitted => 'Submitted';

  @override
  String myDayNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count new',
      one: 'Notifications, 1 new',
      zero: 'Notifications, none new',
    );
    return '$_temp0';
  }

  @override
  String get myDayNotificationsOffTitle => 'Notifications are off';

  @override
  String get myDayNotificationsOffBody =>
      'You won\'t get reminders for deadlines and summaries. You can turn them on in the device settings.';

  @override
  String get myDayRefreshFailed =>
      'No connection, so nothing was refreshed. Showing saved data.';

  @override
  String get myDayLectureModeTitle => 'Lecture mode';

  @override
  String myDayLectureModeNow(String course, int number) {
    return 'Now: $course, Lecture $number';
  }

  @override
  String assignmentsDueOn(String date) {
    return 'Due $date';
  }

  @override
  String assignmentsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: 'Due tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get assignmentsOverdue => 'Past due';

  @override
  String get assignmentsSubmitted => 'Submitted';

  @override
  String assignmentsMarkedSubmitted(String title) {
    return '$title marked as submitted';
  }

  @override
  String assignmentsUnmarked(String title) {
    return '$title unmarked';
  }

  @override
  String get assignmentsUndo => 'Undo';

  @override
  String get assignmentsSaveFailed => 'Couldn\'t save. Please try again';

  @override
  String get assignmentsEmpty => 'No assignments right now';

  @override
  String get assignmentsEmptyHelp =>
      'Assignments from your courses will show up here.';

  @override
  String get assignmentsPersonalNote =>
      '\"Submitted\" is a personal reminder in ahead only. ahead never submits anything to Moodle.';

  @override
  String lecturePrepHeader(String course, int number, String topic) {
    return '$course · Lecture $number · $topic';
  }

  @override
  String lecturePrepHeaderNoCourse(int number, String topic) {
    return 'Lecture $number · $topic';
  }

  @override
  String get lecturePrepToday => 'Today';

  @override
  String get lecturePrepTomorrow => 'Tomorrow';

  @override
  String lecturePrepWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String get lecturePrepSampleLabel => 'Sample summary (demo)';

  @override
  String get lecturePrepPartialLabel => 'Partial summary';

  @override
  String get lecturePrepPartialHelp => 'Based on the syllabus topic only';

  @override
  String get lecturePrepPrevious => 'Last lecture';

  @override
  String get lecturePrepTodayPart => 'Today we\'ll learn';

  @override
  String get lecturePrepLink => 'How they connect';

  @override
  String get lecturePrepPreparingTitle => 'Summary in preparation';

  @override
  String get lecturePrepPreparingBody =>
      'The summary will be ready before the lecture. Meanwhile you can look at the original materials.';

  @override
  String get lecturePrepNoMaterialsTitle => 'No materials for this lecture yet';

  @override
  String get lecturePrepNoMaterialsBody =>
      'The summary will be prepared once materials are uploaded to Moodle.';

  @override
  String get lecturePrepUnavailableTitle => 'Summary unavailable';

  @override
  String get lecturePrepUnavailableBody =>
      'We couldn\'t prepare a summary for this lecture. You can look at the original materials.';

  @override
  String get lecturePrepNotFoundTitle => 'Summary not found';

  @override
  String get lecturePrepNotFoundBody =>
      'You can go back to My Day and pick a lecture there.';

  @override
  String get lecturePrepRateQuestion => 'Did the summary help?';

  @override
  String get lecturePrepRateUp => 'The summary helped';

  @override
  String get lecturePrepRateDown => 'The summary didn\'t help';

  @override
  String get lecturePrepRateSaveFailed =>
      'We couldn\'t save your rating. Please try again';

  @override
  String get lecturePrepMaterialsHeader => 'Original materials';

  @override
  String lecturePrepMaterialUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get lecturePrepLectureMode => 'Lecture mode';

  @override
  String get lecturePrepBackHome => 'Back to My Day';

  @override
  String get lectureModeLiveNow => 'Happening now';

  @override
  String lectureModeLectureLine(int number, String topic) {
    return 'Lecture $number · $topic';
  }

  @override
  String get lectureModeSlideLabel => 'Slide';

  @override
  String lectureModeSlideOf(int count) {
    return 'of $count';
  }

  @override
  String lectureModeSlideValue(int slide, int count) {
    return 'Slide $slide of $count';
  }

  @override
  String get lectureModePreviousSlide => 'Previous slide';

  @override
  String get lectureModeNextSlide => 'Next slide';

  @override
  String get lectureModeMarkButton => 'I didn\'t get it';

  @override
  String lectureModeMarkSemantics(int slide) {
    return 'I didn\'t get it. Mark slide $slide';
  }

  @override
  String lectureModeMarked(int slide) {
    return 'Slide $slide marked';
  }

  @override
  String lectureModeUndoHint(int seconds) {
    return 'You can undo within $seconds seconds of marking';
  }

  @override
  String get lectureModeUndo => 'Undo';

  @override
  String lectureModeUndone(int slide) {
    return 'Slide $slide unmarked';
  }

  @override
  String lectureModeUndoExpired(int seconds) {
    return 'More than $seconds seconds have passed, so it can\'t be undone. The mark stays.';
  }

  @override
  String get lectureModeUndoGone => 'This mark no longer exists.';

  @override
  String get lectureModeUndoFailed =>
      'Couldn\'t undo the mark. Please try again';

  @override
  String get lectureModeDuplicate => 'You already marked this slide';

  @override
  String get lectureModeMarkFailed =>
      'Couldn\'t save the mark. Please try again';

  @override
  String get lectureModeInvalidSlide =>
      'This slide isn\'t in the lecture. Check the number';

  @override
  String get lectureModeEndedTitle => 'The lecture has ended';

  @override
  String lectureModeEndedBody(String course, int number) {
    return '$course · Lecture $number. You can go to explanations and practice now.';
  }

  @override
  String get lectureModeEndedNotSaved =>
      'The lecture has ended, so the mark wasn\'t saved.';

  @override
  String get lectureModeGoToLiveLecture => 'To the lecture happening now';

  @override
  String get lectureModeNoLectureTitle => 'No lecture right now';

  @override
  String get lectureModeNoLectureBody =>
      'Lecture mode opens during a lecture, according to your timetable. Come back when the lecture starts.';

  @override
  String get lectureModeOpenPractice => 'Explanations and practice';

  @override
  String get lectureModeMarksHeader => 'Your marks';

  @override
  String lectureModeMarkTitle(int slide) {
    return 'Slide $slide';
  }

  @override
  String lectureModeMarkDetails(String time, String status) {
    return '$time · $status';
  }

  @override
  String get lectureModeMarkPending => 'Waiting to send';

  @override
  String get lectureModeMarkSynced => 'Saved';

  @override
  String get lectureModeNoMarks =>
      'You haven\'t marked any slides in this lecture yet.';

  @override
  String get lectureModeMarksFailed => 'Couldn\'t load your marks.';

  @override
  String get lectureModeDemoBody =>
      'The demo always has a lecture on. Marks are kept only on this device until the app closes, and sending them to a server is simulated.';

  @override
  String practiceHeaderLine(int number, String topic) {
    return 'Lecture $number · $topic';
  }

  @override
  String practiceMarkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slides you marked',
      one: '1 slide you marked',
    );
    return '$_temp0';
  }

  @override
  String practiceSlideTitle(int slide) {
    return 'Slide $slide';
  }

  @override
  String practiceMarkedAt(String time) {
    return 'Marked at $time';
  }

  @override
  String get practicePreparingTitle => 'Explanation in preparation';

  @override
  String get practicePreparingBody =>
      'The explanation and questions will appear here when they\'re ready.';

  @override
  String get practiceFailedTitle => 'We couldn\'t prepare an explanation';

  @override
  String practiceFailedBody(int slide) {
    return 'You can try again, or go back to slide $slide in the lecture materials.';
  }

  @override
  String get practiceRetry => 'Try again';

  @override
  String get practiceOpenMaterials => 'Lecture materials';

  @override
  String get practiceRetryFailed =>
      'We couldn\'t try again. Try again in a moment';

  @override
  String get practiceRetryGone => 'This mark no longer exists.';

  @override
  String get practiceRetryUnavailable =>
      'This explanation can\'t be prepared again right now.';

  @override
  String get practiceDemoContent => 'Demo content';

  @override
  String get practiceDemoContentSemantics =>
      'Demo content: the text was written by hand, not generated by AI';

  @override
  String get practiceRateQuestion => 'Did the explanation help?';

  @override
  String get practiceRateUp => 'The explanation helped';

  @override
  String get practiceRateDown => 'The explanation didn\'t help';

  @override
  String get practiceRateFailed => 'We couldn\'t save the rating. Try again';

  @override
  String get practiceQuestionsHeader => 'Practice questions';

  @override
  String practiceQuestionOf(int index, int total) {
    return 'Question $index of $total';
  }

  @override
  String get practiceOptionLetters => 'ABCD';

  @override
  String practiceOptionSemantics(String letter, String text) {
    return 'Answer $letter: $text';
  }

  @override
  String get practiceYourChoice => 'Your choice';

  @override
  String get practiceCorrectAnswer => 'Correct answer';

  @override
  String get practiceFeedbackCorrect => 'Correct!';

  @override
  String practiceFeedbackWrong(String letter, String answer) {
    return 'Not correct. The correct answer is $letter: $answer';
  }

  @override
  String get practiceAnsweredBefore =>
      'You already answered this question; this is the saved answer.';

  @override
  String get practiceNextQuestion => 'Next question';

  @override
  String practiceScore(int correct, int total) {
    return 'You got $correct of $total right';
  }

  @override
  String get practiceAnswerFailed => 'We couldn\'t check the answer. Try again';

  @override
  String get practiceAnswerGone => 'This question is no longer available.';

  @override
  String get practiceQuestionsFailed => 'We couldn\'t load the questions.';

  @override
  String get practiceNoQuestions =>
      'This explanation has no practice questions.';

  @override
  String get practiceEmptyTitle => 'No marks in this lecture';

  @override
  String get practiceEmptyBody =>
      'Explanations and questions appear here after you tap \"I didn\'t get it\" during the lecture. You can review the material on the course page.';

  @override
  String get practiceOpenCourse => 'Course page';

  @override
  String get practiceNotFoundTitle => 'Lecture not found';

  @override
  String get practiceNotFoundBody =>
      'The link may be old, or the lecture isn\'t in your courses.';

  @override
  String get practiceDemoBody =>
      'In the demo, explanations and questions were written by hand, not generated by AI. Answers and ratings are kept only on this device until the app closes.';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new notifications',
      one: '1 new notification',
      zero: 'No new notifications',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsMarkReadFailed =>
      'We couldn\'t mark the notification as read.';

  @override
  String get notificationsMarkAllFailed =>
      'We couldn\'t mark everything as read. Try again';

  @override
  String get notificationsTitleAssignmentDue => 'Deadline coming up';

  @override
  String get notificationsTitleMoodleChange => 'Update in Moodle';

  @override
  String get notificationsTitleSummaryReady => 'Pre-lecture summary ready';

  @override
  String get notificationsTitleExplanationReady => 'Explanation ready';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get notificationsTimeNow => 'Just now';

  @override
  String notificationsTimeMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimeYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String notificationsTimeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyBody =>
      'Deadline reminders, Moodle updates, and summaries and explanations when they\'re ready will appear here.';

  @override
  String get notificationsPermissionTitle =>
      'Phone notifications aren\'t on yet';

  @override
  String get notificationsPermissionBody =>
      'In the demo, notifications appear only here, inside the app. No permission is requested, and nothing is sent to your phone.';

  @override
  String get notificationsDemoBody =>
      'In the demo, notifications come from Noa\'s made-up data and your marks. What you\'ve read is remembered only on this device until the app closes.';
}
