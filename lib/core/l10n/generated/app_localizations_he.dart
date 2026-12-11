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
  String get auth_signInTitle => 'כניסה';

  @override
  String get auth_signUpTitle => 'הרשמה';

  @override
  String get auth_welcome => 'ברוכה הבאה ל-ahead';

  @override
  String get auth_signUpIntro => 'יוצרים חשבון ומתחילים להתכונן להרצאות.';

  @override
  String get auth_nameLabel => 'שם';

  @override
  String get auth_emailLabel => 'אימייל';

  @override
  String get auth_passwordLabel => 'סיסמה';

  @override
  String get auth_confirmPasswordLabel => 'אימות סיסמה';

  @override
  String get auth_passwordHint => 'לפחות 8 תווים, אות וספרה';

  @override
  String get auth_signInAction => 'כניסה';

  @override
  String get auth_signUpAction => 'יצירת חשבון';

  @override
  String get auth_signingIn => 'נכנסת…';

  @override
  String get auth_signingUp => 'יוצרת חשבון…';

  @override
  String get auth_goToSignUp => 'אין לך חשבון? להרשמה';

  @override
  String get auth_goToSignIn => 'כבר יש לך חשבון? לכניסה';

  @override
  String get auth_signOut => 'יציאה מהחשבון';

  @override
  String get auth_showPassword => 'הצגת הסיסמה';

  @override
  String get auth_hidePassword => 'הסתרת הסיסמה';

  @override
  String get auth_demoModeTitle => 'מצב הדגמה';

  @override
  String get auth_demoModeBody =>
      'החשבון נשמר רק במכשיר עד סגירת האפליקציה, ואין כאן אימות מאובטח אמיתי.';

  @override
  String get auth_nameInvalid => 'צריך למלא שם בין 2 ל-50 תווים';

  @override
  String get auth_emailInvalid => 'צריך להזין כתובת אימייל תקינה';

  @override
  String get auth_passwordWeak => 'הסיסמה צריכה לכלול לפחות 8 תווים, אות וספרה';

  @override
  String get auth_passwordRequired => 'צריך להזין סיסמה';

  @override
  String get auth_passwordsDontMatch => 'הסיסמאות לא תואמות';

  @override
  String get auth_errorInvalidCredentials => 'האימייל או הסיסמה שגויים';

  @override
  String get auth_errorEmailInUse => 'כבר קיים חשבון עם האימייל הזה';

  @override
  String get auth_errorNetwork =>
      'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב';

  @override
  String get auth_errorUnavailable =>
      'השירות לא זמין כרגע. כדאי לנסות שוב בעוד רגע';

  @override
  String get auth_errorUnknown => 'משהו השתבש. כדאי לנסות שוב';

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
