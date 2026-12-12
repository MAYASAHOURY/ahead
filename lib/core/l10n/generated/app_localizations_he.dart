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
