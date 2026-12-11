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
  String get aiGeneratedLabel => 'נוצר על ידי AI';

  @override
  String get aiGeneratedSemantics => 'תוכן זה נוצר על ידי בינה מלאכותית';
}
