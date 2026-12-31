// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'ahead';

  @override
  String get authSignInTitle => 'כניסה';

  @override
  String get authSignUpTitle => 'הרשמה';

  @override
  String get authWelcome => 'ברוכים הבאים ל-ahead';

  @override
  String get authSignUpIntro => 'יוצרים חשבון ומתחילים להתכונן להרצאות.';

  @override
  String get authNameLabel => 'שם';

  @override
  String get authEmailLabel => 'אימייל';

  @override
  String get authPasswordLabel => 'סיסמה';

  @override
  String get authConfirmPasswordLabel => 'אימות סיסמה';

  @override
  String get authPasswordHint => 'לפחות 8 תווים, אות וספרה';

  @override
  String get authSignInAction => 'כניסה';

  @override
  String get authSignUpAction => 'יצירת חשבון';

  @override
  String get authSigningIn => 'מתבצעת כניסה…';

  @override
  String get authSigningUp => 'יוצרים חשבון…';

  @override
  String get authGoToSignUp => 'אין לך חשבון? להרשמה';

  @override
  String get authGoToSignIn => 'כבר יש לך חשבון? לכניסה';

  @override
  String get authSignOut => 'יציאה מהחשבון';

  @override
  String get authShowPassword => 'הצגת הסיסמה';

  @override
  String get authHidePassword => 'הסתרת הסיסמה';

  @override
  String get authDemoModeTitle => 'מצב הדגמה';

  @override
  String get authDemoModeBody =>
      'החשבון נשמר רק במכשיר עד סגירת האפליקציה, ואין כאן אימות מאובטח אמיתי.';

  @override
  String get authNameInvalid => 'צריך למלא שם בין 2 ל-50 תווים';

  @override
  String get authEmailInvalid => 'צריך להזין כתובת אימייל תקינה';

  @override
  String get authPasswordWeak => 'הסיסמה צריכה לכלול לפחות 8 תווים, אות וספרה';

  @override
  String get authPasswordRequired => 'צריך להזין סיסמה';

  @override
  String get authPasswordsDontMatch => 'הסיסמאות לא תואמות';

  @override
  String get authErrorInvalidCredentials => 'האימייל או הסיסמה שגויים';

  @override
  String get authErrorEmailInUse => 'כבר קיים חשבון עם האימייל הזה';

  @override
  String get authErrorNetwork =>
      'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב';

  @override
  String get authErrorUnavailable =>
      'השירות לא זמין כרגע. כדאי לנסות שוב בעוד רגע';

  @override
  String get authErrorUnknown => 'משהו השתבש. כדאי לנסות שוב';

  @override
  String get coursesConnectTitle => 'חיבור למודל';

  @override
  String get coursesConnectIntro =>
      'מדביקים כאן את הטוקן האישי שלך ממודל. ahead קוראת ממנו בלבד, ולעולם לא מבקשת את סיסמת המודל.';

  @override
  String get coursesTokenLabel => 'טוקן אישי של מודל';

  @override
  String get coursesShowToken => 'הצגת הטוקן';

  @override
  String get coursesHideToken => 'הסתרת הטוקן';

  @override
  String get coursesCheckToken => 'בדיקת הטוקן';

  @override
  String get coursesCheckingToken => 'בודקים את הטוקן…';

  @override
  String get coursesTokenRequired => 'צריך להדביק טוקן';

  @override
  String get coursesHelpTitle => 'איך משיגים טוקן?';

  @override
  String get coursesHelpSteps =>
      '1. נכנסים לאתר המודל של המכללה.\n2. פותחים את תפריט המשתמש ← העדפות ← מפתחות אבטחה.\n3. מעתיקים את המפתח של שירות האפליקציה (Moodle mobile web service).\n4. מדביקים אותו כאן. לא מדביקים סיסמה.';

  @override
  String coursesDemoBody(String okToken, String emptyToken) {
    return 'אין חיבור אמיתי למודל. להדגמה מקלידים $okToken (שני קורסים) או $emptyToken (בלי קורסים). לא להדביק טוקן אמיתי.';
  }

  @override
  String get coursesTokenInvalid => 'הטוקן לא תקין';

  @override
  String get coursesTokenInvalidHelp =>
      'ייתכן שהוא שגוי או שפג תוקפו. אפשר להעתיק אותו שוב ממודל.';

  @override
  String get coursesNoActiveCourses => 'לא נמצאו קורסים פעילים';

  @override
  String get coursesNoActiveCoursesHelp =>
      'הטוקן תקין, אבל אין לך כרגע קורסים פעילים במודל.';

  @override
  String get coursesTryAgain => 'לנסות שוב';

  @override
  String get coursesChooseTitle => 'אילו קורסים לייבא?';

  @override
  String get coursesChooseHelp =>
      'אפשר לבחור קורס אחד או יותר, ולהוסיף עוד בהמשך.';

  @override
  String get coursesImportAction => 'ייבוא קורסים';

  @override
  String get coursesImporting => 'מייבאים…';

  @override
  String get coursesMyCoursesTitle => 'הקורסים שלי';

  @override
  String get coursesAddCourses => 'הוספת קורסים';

  @override
  String get coursesNotConnectedTitle => 'עוד לא חיברת את מודל';

  @override
  String get coursesNotConnectedMessage =>
      'מחברים את מודל עם טוקן אישי ובוחרים אילו קורסים לראות כאן.';

  @override
  String get coursesConnectAction => 'חיבור למודל';

  @override
  String get coursesCoursePageTitle => 'דף קורס';

  @override
  String get coursesLecturesHeader => 'הרצאות';

  @override
  String get coursesMaterialsHeader => 'חומרים';

  @override
  String get coursesAssignmentsHeader => 'מטלות';

  @override
  String get coursesNoLectures => 'אין עדיין הרצאות בקורס הזה.';

  @override
  String get coursesNoMaterials => 'אין עדיין חומרים בקורס הזה.';

  @override
  String get coursesNoAssignments => 'אין מטלות בקורס הזה.';

  @override
  String get coursesSubmitted => 'הוגשה';

  @override
  String get coursesCourseNotFoundTitle => 'הקורס לא נמצא';

  @override
  String get coursesCourseNotFoundMessage =>
      'אולי הקורס לא יובא ממודל, או שהחיבור למודל נותק.';

  @override
  String get coursesErrorNetwork =>
      'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב';

  @override
  String get coursesErrorUnavailable =>
      'מודל לא זמין כרגע. כדאי לנסות שוב בעוד רגע';

  @override
  String get coursesErrorUnknown => 'משהו השתבש. כדאי לנסות שוב';

  @override
  String coursesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נבחרו $count קורסים',
      one: 'נבחר קורס אחד',
    );
    return '$_temp0';
  }

  @override
  String coursesLectureTitle(int number, String topic) {
    return 'הרצאה $number · $topic';
  }

  @override
  String coursesUpdatedOn(String date) {
    return 'עודכן ב-$date';
  }

  @override
  String coursesDueOn(String date) {
    return 'להגשה עד $date';
  }

  @override
  String get settingsTitle => 'הגדרות ופרטיות';

  @override
  String get settingsNotificationsHeader => 'התראות';

  @override
  String get settingsNotifyAssignments => 'מטלות ומועדי הגשה';

  @override
  String get settingsNotifyAssignmentsHelp => 'תזכורת 48 שעות לפני מועד ההגשה';

  @override
  String get settingsNotifySummaryReady => 'סיכום מוכן לפני הרצאה';

  @override
  String get settingsNotifySummaryReadyHelp => 'כשהסיכום של ההרצאה הבאה מוכן';

  @override
  String get settingsNotifyMoodleChanges => 'שינויים במודל';

  @override
  String get settingsNotifyMoodleChangesHelp => 'למשל מועד הגשה שהשתנה';

  @override
  String get settingsNotificationsNote =>
      'במצב הדגמה ההעדפות נשמרות, אבל עוד לא נשלחות התראות.';

  @override
  String get settingsSaveFailed => 'לא הצלחנו לשמור. כדאי לנסות שוב';

  @override
  String get settingsConnectionsHeader => 'חיבורים';

  @override
  String get settingsMoodle => 'מודל';

  @override
  String get settingsNotConnected => 'לא מחובר';

  @override
  String get settingsDisconnect => 'ניתוק';

  @override
  String get settingsConnectMoodle => 'חיבור למודל';

  @override
  String get settingsDisconnectTitle => 'לנתק את מודל?';

  @override
  String get settingsDisconnectBody =>
      'הקורסים שיובאו ממודל יוסרו מ-ahead. אפשר לחבר שוב בכל זמן.';

  @override
  String get settingsCancel => 'ביטול';

  @override
  String get settingsDisconnectFailed => 'הניתוק לא הצליח. כדאי לנסות שוב';

  @override
  String get settingsAccountHeader => 'חשבון';

  @override
  String get settingsDeleteAll => 'מחיקת כל הנתונים';

  @override
  String get settingsDeleteAllSubtitle => 'החשבון, החיבורים והסימונים';

  @override
  String get settingsDeleteExplain =>
      'יימחקו החשבון, החיבור למודל, הקורסים שיובאו, סימוני \"הוגשה\" ודירוגי הסיכומים. אי אפשר לבטל את המחיקה.';

  @override
  String get settingsDeleteDemoBody =>
      'במצב הדגמה נמחקים רק נתוני ההדגמה של ההפעלה הזו במכשיר. אין שרת, ולכן אין כאן מחיקה משרת.';

  @override
  String get settingsDeleteWord => 'מחק';

  @override
  String get settingsDeleteAction => 'מחיקה לצמיתות';

  @override
  String get settingsDeleting => 'מוחקים…';

  @override
  String get settingsDeleteOffline =>
      'אין חיבור לאינטרנט, ולכן שום דבר לא נמחק. אפשר לנסות שוב כשהחיבור יחזור.';

  @override
  String get settingsDeleteFailed => 'המחיקה לא הצליחה. כדאי לנסות שוב.';

  @override
  String settingsConnectedSince(String time) {
    return 'מחובר · עודכן לאחרונה $time';
  }

  @override
  String settingsDeleteConfirmLabel(String word) {
    return 'כדי לאשר, מקלידים $word';
  }

  @override
  String get navHome => 'בית';

  @override
  String get navCalendar => 'לוח';

  @override
  String get navCourses => 'קורסים';

  @override
  String get navAssignments => 'מטלות';

  @override
  String get navMore => 'עוד';

  @override
  String get screenSignIn => 'כניסה וחיבור מערכות';

  @override
  String get screenMyDay => 'היום שלי';

  @override
  String get screenCalendar => 'לוח שנה';

  @override
  String get screenCourses => 'הקורסים שלי';

  @override
  String get screenCourse => 'דף קורס';

  @override
  String get screenAssignments => 'מטלות';

  @override
  String get screenNotifications => 'התראות';

  @override
  String get screenSummary => 'סיכום לפני הרצאה';

  @override
  String get screenLectureMode => 'מצב הרצאה';

  @override
  String get screenPractice => 'הסבר ותרגול';

  @override
  String get screenSettings => 'הגדרות ופרטיות';

  @override
  String get screenMore => 'עוד';

  @override
  String get placeholderTitle => 'המסך בבנייה';

  @override
  String get placeholderMessage => 'התוכן של המסך הזה יתווסף בהמשך.';

  @override
  String get plannedTitle => 'מתוכנן לספרינט הבא';

  @override
  String get plannedMessage =>
      'המסך הזה עוד לא זמין בגרסת ההדגמה. הוא מתוכנן לספרינט הבא.';

  @override
  String get homeShortcutsHeader => 'מעבר מהיר למסכים';

  @override
  String get sampleCourse => 'קורס לדוגמה';

  @override
  String get loadingLabel => 'טוען…';

  @override
  String get emptyTitle => 'אין כאן כלום עדיין';

  @override
  String get errorTitle => 'משהו השתבש';

  @override
  String get errorMessage => 'לא הצלחנו לטעון את המידע.';

  @override
  String get retryAction => 'לנסות שוב';

  @override
  String offlineLastUpdated(String time) {
    return 'אין חיבור · עודכן לאחרונה $time';
  }

  @override
  String deadlineChangedTag(String from, String to) {
    return 'מועד ההגשה השתנה: $from ← $to';
  }

  @override
  String get aiGeneratedLabel => 'נוצר על ידי AI';

  @override
  String get aiGeneratedSemantics => 'תוכן זה נוצר על ידי בינה מלאכותית';

  @override
  String get myDayNextLectureHeader => 'ההרצאה הבאה';

  @override
  String get myDayTodayHeader => 'הרצאות היום';

  @override
  String get myDayWeekHeader => 'להגשה השבוע';

  @override
  String get myDayAllAssignments => 'לכל המטלות';

  @override
  String get myDayNoLecturesToday => 'אין היום הרצאות';

  @override
  String myDayNextAssignment(String title, String course, String date) {
    return 'המטלה הבאה: $title · $course · עד $date';
  }

  @override
  String get myDayNothingDueThisWeek => 'אין מטלות להגשה השבוע.';

  @override
  String get myDayToday => 'היום';

  @override
  String get myDayTomorrow => 'מחר';

  @override
  String myDayWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String myDayLectureLine(int number, String topic) {
    return 'הרצאה $number · $topic';
  }

  @override
  String get myDaySummaryReady => 'הסיכום מוכן';

  @override
  String get myDaySummaryPreparing => 'הסיכום בהכנה';

  @override
  String get myDaySummaryNoMaterials => 'אין עדיין חומרים';

  @override
  String get myDaySummaryUnavailable => 'הסיכום לא זמין';

  @override
  String get myDaySummaryPartial => 'סיכום חלקי';

  @override
  String get myDayOpenSummary => 'פתיחת הסיכום';

  @override
  String myDayDueOn(String date) {
    return 'עד $date';
  }

  @override
  String myDayDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'עוד $days ימים',
      one: 'להגשה מחר',
      zero: 'להגשה היום',
    );
    return '$_temp0';
  }

  @override
  String get myDaySubmitted => 'הוגשה';

  @override
  String myDayNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'התראות, $count חדשות',
      one: 'התראות, התראה חדשה אחת',
      zero: 'התראות, אין חדשות',
    );
    return '$_temp0';
  }

  @override
  String get myDayNotificationsOffTitle => 'התראות כבויות';

  @override
  String get myDayNotificationsOffBody =>
      'לא יגיעו תזכורות להגשות ולסיכומים. אפשר להפעיל אותן בהגדרות המכשיר.';

  @override
  String get myDayRefreshFailed =>
      'אין חיבור, ולכן הנתונים לא רועננו. מוצגים הנתונים השמורים.';

  @override
  String get myDayLectureModeTitle => 'מצב הרצאה';

  @override
  String myDayLectureModeNow(String course, int number) {
    return 'עכשיו: $course, הרצאה $number';
  }

  @override
  String assignmentsDueOn(String date) {
    return 'עד $date';
  }

  @override
  String assignmentsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'עוד $days ימים',
      one: 'להגשה מחר',
      zero: 'להגשה היום',
    );
    return '$_temp0';
  }

  @override
  String get assignmentsOverdue => 'המועד עבר';

  @override
  String get assignmentsSubmitted => 'הוגשה';

  @override
  String assignmentsMarkedSubmitted(String title) {
    return '$title סומנה כהוגשה';
  }

  @override
  String assignmentsUnmarked(String title) {
    return 'הסימון של $title בוטל';
  }

  @override
  String get assignmentsUndo => 'ביטול';

  @override
  String get assignmentsSaveFailed => 'לא הצלחנו לשמור. כדאי לנסות שוב';

  @override
  String get assignmentsEmpty => 'אין מטלות כרגע';

  @override
  String get assignmentsEmptyHelp => 'כשיהיו מטלות בקורסים שלך, הן יופיעו כאן.';

  @override
  String get assignmentsPersonalNote =>
      'הסימון \"הוגשה\" הוא תזכורת אישית ב-ahead בלבד. ahead לא מגישה דבר למודל.';

  @override
  String lecturePrepHeader(String course, int number, String topic) {
    return '$course · הרצאה $number · $topic';
  }

  @override
  String lecturePrepHeaderNoCourse(int number, String topic) {
    return 'הרצאה $number · $topic';
  }

  @override
  String get lecturePrepToday => 'היום';

  @override
  String get lecturePrepTomorrow => 'מחר';

  @override
  String lecturePrepWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String get lecturePrepSampleLabel => 'סיכום לדוגמה (הדגמה)';

  @override
  String get lecturePrepPartialLabel => 'סיכום חלקי';

  @override
  String get lecturePrepPartialHelp => 'מבוסס על נושא ההרצאה בסילבוס בלבד';

  @override
  String get lecturePrepPrevious => 'בהרצאה הקודמת';

  @override
  String get lecturePrepTodayPart => 'היום נלמד';

  @override
  String get lecturePrepLink => 'הקשר ביניהם';

  @override
  String get lecturePrepPreparingTitle => 'הסיכום בהכנה';

  @override
  String get lecturePrepPreparingBody =>
      'הסיכום יהיה מוכן לפני ההרצאה. בינתיים אפשר לעיין בחומרים המקוריים.';

  @override
  String get lecturePrepNoMaterialsTitle => 'אין עדיין חומרים להרצאה הזו';

  @override
  String get lecturePrepNoMaterialsBody =>
      'הסיכום יוכן אחרי שיעלו חומרים להרצאה במודל.';

  @override
  String get lecturePrepUnavailableTitle => 'הסיכום לא זמין';

  @override
  String get lecturePrepUnavailableBody =>
      'לא הצלחנו להכין סיכום להרצאה הזו. אפשר לעיין בחומרים המקוריים.';

  @override
  String get lecturePrepNotFoundTitle => 'הסיכום לא נמצא';

  @override
  String get lecturePrepNotFoundBody =>
      'אפשר לחזור ל\"היום שלי\" ולבחור הרצאה משם.';

  @override
  String get lecturePrepRateQuestion => 'הסיכום עזר לך?';

  @override
  String get lecturePrepRateUp => 'הסיכום עזר';

  @override
  String get lecturePrepRateDown => 'הסיכום לא עזר';

  @override
  String get lecturePrepRateSaveFailed =>
      'לא הצלחנו לשמור את הדירוג. כדאי לנסות שוב';

  @override
  String get lecturePrepMaterialsHeader => 'החומרים המקוריים';

  @override
  String lecturePrepMaterialUpdated(String date) {
    return 'עודכן ב-$date';
  }

  @override
  String get lecturePrepLectureMode => 'מצב הרצאה';

  @override
  String get lecturePrepBackHome => 'חזרה ל\"היום שלי\"';

  @override
  String get lectureModeLiveNow => 'מתקיימת עכשיו';

  @override
  String lectureModeLectureLine(int number, String topic) {
    return 'הרצאה $number · $topic';
  }

  @override
  String get lectureModeSlideLabel => 'שקופית';

  @override
  String lectureModeSlideOf(int count) {
    return 'מתוך $count';
  }

  @override
  String lectureModeSlideValue(int slide, int count) {
    return 'שקופית $slide מתוך $count';
  }

  @override
  String get lectureModePreviousSlide => 'השקופית הקודמת';

  @override
  String get lectureModeNextSlide => 'השקופית הבאה';

  @override
  String get lectureModeMarkButton => 'לא הבנתי';

  @override
  String lectureModeMarkSemantics(int slide) {
    return 'לא הבנתי. סימון של שקופית $slide';
  }

  @override
  String lectureModeMarked(int slide) {
    return 'שקופית $slide סומנה';
  }

  @override
  String lectureModeUndoHint(int seconds) {
    return 'אפשר לבטל בתוך $seconds שניות מהסימון';
  }

  @override
  String get lectureModeUndo => 'ביטול';

  @override
  String lectureModeUndone(int slide) {
    return 'הסימון של שקופית $slide בוטל';
  }

  @override
  String lectureModeUndoExpired(int seconds) {
    return 'עברו $seconds שניות, ולכן אי אפשר לבטל. הסימון נשאר.';
  }

  @override
  String get lectureModeUndoGone => 'הסימון הזה כבר לא קיים.';

  @override
  String get lectureModeUndoFailed =>
      'לא הצלחנו לבטל את הסימון. כדאי לנסות שוב';

  @override
  String get lectureModeDuplicate => 'כבר סימנת את השקופית הזו';

  @override
  String get lectureModeMarkFailed =>
      'לא הצלחנו לשמור את הסימון. כדאי לנסות שוב';

  @override
  String get lectureModeInvalidSlide =>
      'השקופית הזו לא קיימת בהרצאה. כדאי לבדוק את המספר';

  @override
  String get lectureModeEndedTitle => 'ההרצאה הסתיימה';

  @override
  String lectureModeEndedBody(String course, int number) {
    return '$course · הרצאה $number. אפשר לעבור עכשיו להסברים ולתרגול.';
  }

  @override
  String get lectureModeEndedNotSaved => 'ההרצאה הסתיימה, ולכן הסימון לא נשמר.';

  @override
  String get lectureModeGoToLiveLecture => 'להרצאה שמתקיימת עכשיו';

  @override
  String get lectureModeNoLectureTitle => 'אין הרצאה כרגע';

  @override
  String get lectureModeNoLectureBody =>
      'מצב הרצאה נפתח בזמן הרצאה, לפי מערכת השעות. אפשר לחזור לכאן כשההרצאה מתחילה.';

  @override
  String get lectureModeOpenPractice => 'להסברים ולתרגול';

  @override
  String get lectureModeMarksHeader => 'הסימונים שלך';

  @override
  String lectureModeMarkTitle(int slide) {
    return 'שקופית $slide';
  }

  @override
  String lectureModeMarkDetails(String time, String status) {
    return '$time · $status';
  }

  @override
  String get lectureModeMarkPending => 'ממתין לשליחה';

  @override
  String get lectureModeMarkSynced => 'נשמר';

  @override
  String get lectureModeNoMarks => 'עוד לא סימנת שקופיות בהרצאה הזו.';

  @override
  String get lectureModeMarksFailed => 'לא הצלחנו לטעון את הסימונים.';

  @override
  String get lectureModeDemoBody =>
      'בהדגמה יש הרצאה בכל שעה. הסימונים נשמרים רק במכשיר הזה עד סגירת האפליקציה, והשליחה לשרת מדומה.';

  @override
  String practiceHeaderLine(int number, String topic) {
    return 'הרצאה $number · $topic';
  }

  @override
  String practiceMarkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שקופיות שסימנת',
      one: 'שקופית אחת שסימנת',
    );
    return '$_temp0';
  }

  @override
  String practiceSlideTitle(int slide) {
    return 'שקופית $slide';
  }

  @override
  String practiceMarkedAt(String time) {
    return 'סימנת ב-$time';
  }

  @override
  String get practicePreparingTitle => 'ההסבר בהכנה';

  @override
  String get practicePreparingBody => 'ההסבר והשאלות יופיעו כאן כשיהיו מוכנים.';

  @override
  String get practiceFailedTitle => 'לא הצלחנו להכין הסבר';

  @override
  String practiceFailedBody(int slide) {
    return 'אפשר לנסות שוב, או לחזור לשקופית $slide בחומרי ההרצאה.';
  }

  @override
  String get practiceRetry => 'לנסות שוב';

  @override
  String get practiceOpenMaterials => 'לחומרי ההרצאה';

  @override
  String get practiceRetryFailed => 'לא הצלחנו לנסות שוב. כדאי לנסות בעוד רגע';

  @override
  String get practiceRetryGone => 'הסימון הזה כבר לא קיים.';

  @override
  String get practiceRetryUnavailable => 'אי אפשר להכין את ההסבר הזה שוב כרגע.';

  @override
  String get practiceDemoContent => 'תוכן הדגמה';

  @override
  String get practiceDemoContentSemantics =>
      'תוכן הדגמה: הטקסט נכתב ביד ולא נוצר ב-AI';

  @override
  String get practiceRateQuestion => 'ההסבר עזר לך?';

  @override
  String get practiceRateUp => 'ההסבר עזר';

  @override
  String get practiceRateDown => 'ההסבר לא עזר';

  @override
  String get practiceRateFailed => 'לא הצלחנו לשמור את הדירוג. כדאי לנסות שוב';

  @override
  String get practiceQuestionsHeader => 'שאלות לתרגול';

  @override
  String practiceQuestionOf(int index, int total) {
    return 'שאלה $index מתוך $total';
  }

  @override
  String get practiceOptionLetters => 'אבגד';

  @override
  String practiceOptionSemantics(String letter, String text) {
    return 'תשובה $letter: $text';
  }

  @override
  String get practiceYourChoice => 'הבחירה שלך';

  @override
  String get practiceCorrectAnswer => 'התשובה הנכונה';

  @override
  String get practiceFeedbackCorrect => 'נכון!';

  @override
  String practiceFeedbackWrong(String letter, String answer) {
    return 'לא נכון. התשובה הנכונה היא $letter: $answer';
  }

  @override
  String get practiceAnsweredBefore =>
      'כבר ענית על השאלה הזו, וזו התשובה שנשמרה.';

  @override
  String get practiceNextQuestion => 'לשאלה הבאה';

  @override
  String practiceScore(int correct, int total) {
    return 'ענית נכון על $correct מתוך $total';
  }

  @override
  String get practiceAnswerFailed =>
      'לא הצלחנו לבדוק את התשובה. כדאי לנסות שוב';

  @override
  String get practiceAnswerGone => 'השאלה הזו כבר לא זמינה.';

  @override
  String get practiceQuestionsFailed => 'לא הצלחנו לטעון את השאלות.';

  @override
  String get practiceNoQuestions => 'להסבר הזה אין שאלות לתרגול.';

  @override
  String get practiceEmptyTitle => 'אין סימונים בהרצאה הזו';

  @override
  String get practiceEmptyBody =>
      'הסברים ושאלות מופיעים כאן אחרי שמסמנים \"לא הבנתי\" בזמן ההרצאה. אפשר לחזור על החומר בעמוד הקורס.';

  @override
  String get practiceOpenCourse => 'לעמוד הקורס';

  @override
  String get practiceNotFoundTitle => 'ההרצאה לא נמצאה';

  @override
  String get practiceNotFoundBody =>
      'אולי הקישור ישן, או שההרצאה לא שייכת לקורסים שלך.';

  @override
  String get practiceDemoBody =>
      'בהדגמה ההסברים והשאלות נכתבו ביד ולא נוצרו ב-AI. התשובות והדירוגים נשמרים רק במכשיר הזה עד סגירת האפליקציה.';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count התראות חדשות',
      one: 'התראה חדשה אחת',
      zero: 'אין התראות חדשות',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMarkAllRead => 'לסמן הכול כנקרא';

  @override
  String get notificationsMarkReadFailed => 'לא הצלחנו לסמן את ההתראה כנקראה.';

  @override
  String get notificationsMarkAllFailed =>
      'לא הצלחנו לסמן הכול כנקרא. כדאי לנסות שוב';

  @override
  String get notificationsTitleAssignmentDue => 'ההגשה מתקרבת';

  @override
  String get notificationsTitleMoodleChange => 'עדכון במודל';

  @override
  String get notificationsTitleSummaryReady => 'הסיכום לפני ההרצאה מוכן';

  @override
  String get notificationsTitleExplanationReady => 'ההסבר מוכן';

  @override
  String get notificationsUnread => 'לא נקראה';

  @override
  String get notificationsTimeNow => 'עכשיו';

  @override
  String notificationsTimeMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'לפני $minutes דקות',
      one: 'לפני דקה',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimeHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'לפני $hours שעות',
      two: 'לפני שעתיים',
      one: 'לפני שעה',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimeYesterday(String time) {
    return 'אתמול, $time';
  }

  @override
  String notificationsTimeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'לפני $days ימים',
      two: 'לפני יומיים',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEmptyTitle => 'אין התראות';

  @override
  String get notificationsEmptyBody =>
      'כאן יופיעו תזכורות להגשות, עדכונים ממודל, וסיכומים והסברים כשהם מוכנים.';

  @override
  String get notificationsPermissionTitle => 'התראות לטלפון עוד לא פעילות';

  @override
  String get notificationsPermissionBody =>
      'בהדגמה ההתראות מופיעות רק כאן, בתוך האפליקציה. לא מבקשים הרשאה, ושום דבר לא נשלח לטלפון.';

  @override
  String get notificationsDemoBody =>
      'בהדגמה ההתראות נבנות מהנתונים הבדויים של נועה ומהסימונים שלך. מה שקראת נשמר רק במכשיר הזה עד סגירת האפליקציה.';
}
