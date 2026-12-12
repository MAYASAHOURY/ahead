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
  String get lecturePrepNextSprint => 'בספרינט הבא';

  @override
  String get lecturePrepBackHome => 'חזרה ל\"היום שלי\"';
}
