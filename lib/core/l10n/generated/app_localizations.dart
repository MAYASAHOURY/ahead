import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('he'),
  ];

  /// Product name; not translated.
  ///
  /// In he, this message translates to:
  /// **'ahead'**
  String get appTitle;

  /// M1 authentication (Maya, PRD M1). All auth* keys belong to lib/features/auth.
  ///
  /// In he, this message translates to:
  /// **'כניסה'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In he, this message translates to:
  /// **'הרשמה'**
  String get authSignUpTitle;

  /// No description provided for @authWelcome.
  ///
  /// In he, this message translates to:
  /// **'ברוכים הבאים ל-ahead'**
  String get authWelcome;

  /// No description provided for @authSignUpIntro.
  ///
  /// In he, this message translates to:
  /// **'יוצרים חשבון ומתחילים להתכונן להרצאות.'**
  String get authSignUpIntro;

  /// No description provided for @authNameLabel.
  ///
  /// In he, this message translates to:
  /// **'שם'**
  String get authNameLabel;

  /// No description provided for @authEmailLabel.
  ///
  /// In he, this message translates to:
  /// **'אימייל'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In he, this message translates to:
  /// **'סיסמה'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In he, this message translates to:
  /// **'אימות סיסמה'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In he, this message translates to:
  /// **'לפחות 8 תווים, אות וספרה'**
  String get authPasswordHint;

  /// No description provided for @authSignInAction.
  ///
  /// In he, this message translates to:
  /// **'כניסה'**
  String get authSignInAction;

  /// No description provided for @authSignUpAction.
  ///
  /// In he, this message translates to:
  /// **'יצירת חשבון'**
  String get authSignUpAction;

  /// No description provided for @authSigningIn.
  ///
  /// In he, this message translates to:
  /// **'מתבצעת כניסה…'**
  String get authSigningIn;

  /// No description provided for @authSigningUp.
  ///
  /// In he, this message translates to:
  /// **'יוצרים חשבון…'**
  String get authSigningUp;

  /// No description provided for @authGoToSignUp.
  ///
  /// In he, this message translates to:
  /// **'אין לך חשבון? להרשמה'**
  String get authGoToSignUp;

  /// No description provided for @authGoToSignIn.
  ///
  /// In he, this message translates to:
  /// **'כבר יש לך חשבון? לכניסה'**
  String get authGoToSignIn;

  /// No description provided for @authSignOut.
  ///
  /// In he, this message translates to:
  /// **'יציאה מהחשבון'**
  String get authSignOut;

  /// No description provided for @authShowPassword.
  ///
  /// In he, this message translates to:
  /// **'הצגת הסיסמה'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In he, this message translates to:
  /// **'הסתרת הסיסמה'**
  String get authHidePassword;

  /// No description provided for @authDemoModeTitle.
  ///
  /// In he, this message translates to:
  /// **'מצב הדגמה'**
  String get authDemoModeTitle;

  /// No description provided for @authDemoModeBody.
  ///
  /// In he, this message translates to:
  /// **'החשבון נשמר רק במכשיר עד סגירת האפליקציה, ואין כאן אימות מאובטח אמיתי.'**
  String get authDemoModeBody;

  /// No description provided for @authNameInvalid.
  ///
  /// In he, this message translates to:
  /// **'צריך למלא שם בין 2 ל-50 תווים'**
  String get authNameInvalid;

  /// No description provided for @authEmailInvalid.
  ///
  /// In he, this message translates to:
  /// **'צריך להזין כתובת אימייל תקינה'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordWeak.
  ///
  /// In he, this message translates to:
  /// **'הסיסמה צריכה לכלול לפחות 8 תווים, אות וספרה'**
  String get authPasswordWeak;

  /// No description provided for @authPasswordRequired.
  ///
  /// In he, this message translates to:
  /// **'צריך להזין סיסמה'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In he, this message translates to:
  /// **'הסיסמאות לא תואמות'**
  String get authPasswordsDontMatch;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In he, this message translates to:
  /// **'האימייל או הסיסמה שגויים'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In he, this message translates to:
  /// **'כבר קיים חשבון עם האימייל הזה'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorNetwork.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnavailable.
  ///
  /// In he, this message translates to:
  /// **'השירות לא זמין כרגע. כדאי לנסות שוב בעוד רגע'**
  String get authErrorUnavailable;

  /// No description provided for @authErrorUnknown.
  ///
  /// In he, this message translates to:
  /// **'משהו השתבש. כדאי לנסות שוב'**
  String get authErrorUnknown;

  /// M2 Moodle connection and courses (Maya, PRD M2). All courses* keys belong to lib/features/courses.
  ///
  /// In he, this message translates to:
  /// **'חיבור למודל'**
  String get coursesConnectTitle;

  /// No description provided for @coursesConnectIntro.
  ///
  /// In he, this message translates to:
  /// **'מדביקים כאן את הטוקן האישי שלך ממודל. ahead קוראת ממנו בלבד, ולעולם לא מבקשת את סיסמת המודל.'**
  String get coursesConnectIntro;

  /// No description provided for @coursesTokenLabel.
  ///
  /// In he, this message translates to:
  /// **'טוקן אישי של מודל'**
  String get coursesTokenLabel;

  /// No description provided for @coursesShowToken.
  ///
  /// In he, this message translates to:
  /// **'הצגת הטוקן'**
  String get coursesShowToken;

  /// No description provided for @coursesHideToken.
  ///
  /// In he, this message translates to:
  /// **'הסתרת הטוקן'**
  String get coursesHideToken;

  /// No description provided for @coursesCheckToken.
  ///
  /// In he, this message translates to:
  /// **'בדיקת הטוקן'**
  String get coursesCheckToken;

  /// No description provided for @coursesCheckingToken.
  ///
  /// In he, this message translates to:
  /// **'בודקים את הטוקן…'**
  String get coursesCheckingToken;

  /// No description provided for @coursesTokenRequired.
  ///
  /// In he, this message translates to:
  /// **'צריך להדביק טוקן'**
  String get coursesTokenRequired;

  /// No description provided for @coursesHelpTitle.
  ///
  /// In he, this message translates to:
  /// **'איך משיגים טוקן?'**
  String get coursesHelpTitle;

  /// No description provided for @coursesHelpSteps.
  ///
  /// In he, this message translates to:
  /// **'1. נכנסים לאתר המודל של המכללה.\n2. פותחים את תפריט המשתמש ← העדפות ← מפתחות אבטחה.\n3. מעתיקים את המפתח של שירות האפליקציה (Moodle mobile web service).\n4. מדביקים אותו כאן. לא מדביקים סיסמה.'**
  String get coursesHelpSteps;

  /// okToken/emptyToken are the demo Moodle tokens, passed wrapped in bidi isolates.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור אמיתי למודל. להדגמה מקלידים {okToken} (שני קורסים) או {emptyToken} (בלי קורסים). לא להדביק טוקן אמיתי.'**
  String coursesDemoBody(String okToken, String emptyToken);

  /// No description provided for @coursesTokenInvalid.
  ///
  /// In he, this message translates to:
  /// **'הטוקן לא תקין'**
  String get coursesTokenInvalid;

  /// No description provided for @coursesTokenInvalidHelp.
  ///
  /// In he, this message translates to:
  /// **'ייתכן שהוא שגוי או שפג תוקפו. אפשר להעתיק אותו שוב ממודל.'**
  String get coursesTokenInvalidHelp;

  /// No description provided for @coursesNoActiveCourses.
  ///
  /// In he, this message translates to:
  /// **'לא נמצאו קורסים פעילים'**
  String get coursesNoActiveCourses;

  /// No description provided for @coursesNoActiveCoursesHelp.
  ///
  /// In he, this message translates to:
  /// **'הטוקן תקין, אבל אין לך כרגע קורסים פעילים במודל.'**
  String get coursesNoActiveCoursesHelp;

  /// No description provided for @coursesTryAgain.
  ///
  /// In he, this message translates to:
  /// **'לנסות שוב'**
  String get coursesTryAgain;

  /// No description provided for @coursesChooseTitle.
  ///
  /// In he, this message translates to:
  /// **'אילו קורסים לייבא?'**
  String get coursesChooseTitle;

  /// No description provided for @coursesChooseHelp.
  ///
  /// In he, this message translates to:
  /// **'אפשר לבחור קורס אחד או יותר, ולהוסיף עוד בהמשך.'**
  String get coursesChooseHelp;

  /// No description provided for @coursesImportAction.
  ///
  /// In he, this message translates to:
  /// **'ייבוא קורסים'**
  String get coursesImportAction;

  /// No description provided for @coursesImporting.
  ///
  /// In he, this message translates to:
  /// **'מייבאים…'**
  String get coursesImporting;

  /// No description provided for @coursesMyCoursesTitle.
  ///
  /// In he, this message translates to:
  /// **'הקורסים שלי'**
  String get coursesMyCoursesTitle;

  /// No description provided for @coursesAddCourses.
  ///
  /// In he, this message translates to:
  /// **'הוספת קורסים'**
  String get coursesAddCourses;

  /// No description provided for @coursesNotConnectedTitle.
  ///
  /// In he, this message translates to:
  /// **'עוד לא חיברת את מודל'**
  String get coursesNotConnectedTitle;

  /// No description provided for @coursesNotConnectedMessage.
  ///
  /// In he, this message translates to:
  /// **'מחברים את מודל עם טוקן אישי ובוחרים אילו קורסים לראות כאן.'**
  String get coursesNotConnectedMessage;

  /// No description provided for @coursesConnectAction.
  ///
  /// In he, this message translates to:
  /// **'חיבור למודל'**
  String get coursesConnectAction;

  /// No description provided for @coursesCoursePageTitle.
  ///
  /// In he, this message translates to:
  /// **'דף קורס'**
  String get coursesCoursePageTitle;

  /// No description provided for @coursesLecturesHeader.
  ///
  /// In he, this message translates to:
  /// **'הרצאות'**
  String get coursesLecturesHeader;

  /// No description provided for @coursesMaterialsHeader.
  ///
  /// In he, this message translates to:
  /// **'חומרים'**
  String get coursesMaterialsHeader;

  /// No description provided for @coursesAssignmentsHeader.
  ///
  /// In he, this message translates to:
  /// **'מטלות'**
  String get coursesAssignmentsHeader;

  /// No description provided for @coursesNoLectures.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין הרצאות בקורס הזה.'**
  String get coursesNoLectures;

  /// No description provided for @coursesNoMaterials.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין חומרים בקורס הזה.'**
  String get coursesNoMaterials;

  /// No description provided for @coursesNoAssignments.
  ///
  /// In he, this message translates to:
  /// **'אין מטלות בקורס הזה.'**
  String get coursesNoAssignments;

  /// No description provided for @coursesSubmitted.
  ///
  /// In he, this message translates to:
  /// **'הוגשה'**
  String get coursesSubmitted;

  /// No description provided for @coursesCourseNotFoundTitle.
  ///
  /// In he, this message translates to:
  /// **'הקורס לא נמצא'**
  String get coursesCourseNotFoundTitle;

  /// No description provided for @coursesCourseNotFoundMessage.
  ///
  /// In he, this message translates to:
  /// **'אולי הקורס לא יובא ממודל, או שהחיבור למודל נותק.'**
  String get coursesCourseNotFoundMessage;

  /// No description provided for @coursesErrorNetwork.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב'**
  String get coursesErrorNetwork;

  /// No description provided for @coursesErrorUnavailable.
  ///
  /// In he, this message translates to:
  /// **'מודל לא זמין כרגע. כדאי לנסות שוב בעוד רגע'**
  String get coursesErrorUnavailable;

  /// No description provided for @coursesErrorUnknown.
  ///
  /// In he, this message translates to:
  /// **'משהו השתבש. כדאי לנסות שוב'**
  String get coursesErrorUnknown;

  /// No description provided for @coursesSelectedCount.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{נבחר קורס אחד} other{נבחרו {count} קורסים}}'**
  String coursesSelectedCount(int count);

  /// No description provided for @coursesLectureTitle.
  ///
  /// In he, this message translates to:
  /// **'הרצאה {number} · {topic}'**
  String coursesLectureTitle(int number, String topic);

  /// No description provided for @coursesUpdatedOn.
  ///
  /// In he, this message translates to:
  /// **'עודכן ב-{date}'**
  String coursesUpdatedOn(String date);

  /// No description provided for @coursesDueOn.
  ///
  /// In he, this message translates to:
  /// **'להגשה עד {date}'**
  String coursesDueOn(String date);

  /// M3 settings and privacy (Maya, PRD M3). All settings* keys belong to lib/features/settings.
  ///
  /// In he, this message translates to:
  /// **'הגדרות ופרטיות'**
  String get settingsTitle;

  /// No description provided for @settingsNotificationsHeader.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get settingsNotificationsHeader;

  /// No description provided for @settingsNotifyAssignments.
  ///
  /// In he, this message translates to:
  /// **'מטלות ומועדי הגשה'**
  String get settingsNotifyAssignments;

  /// No description provided for @settingsNotifyAssignmentsHelp.
  ///
  /// In he, this message translates to:
  /// **'תזכורת 48 שעות לפני מועד ההגשה'**
  String get settingsNotifyAssignmentsHelp;

  /// No description provided for @settingsNotifySummaryReady.
  ///
  /// In he, this message translates to:
  /// **'סיכום מוכן לפני הרצאה'**
  String get settingsNotifySummaryReady;

  /// No description provided for @settingsNotifySummaryReadyHelp.
  ///
  /// In he, this message translates to:
  /// **'כשהסיכום של ההרצאה הבאה מוכן'**
  String get settingsNotifySummaryReadyHelp;

  /// No description provided for @settingsNotifyMoodleChanges.
  ///
  /// In he, this message translates to:
  /// **'שינויים במודל'**
  String get settingsNotifyMoodleChanges;

  /// No description provided for @settingsNotifyMoodleChangesHelp.
  ///
  /// In he, this message translates to:
  /// **'למשל מועד הגשה שהשתנה'**
  String get settingsNotifyMoodleChangesHelp;

  /// No description provided for @settingsNotificationsNote.
  ///
  /// In he, this message translates to:
  /// **'במצב הדגמה ההעדפות נשמרות, אבל עוד לא נשלחות התראות.'**
  String get settingsNotificationsNote;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור. כדאי לנסות שוב'**
  String get settingsSaveFailed;

  /// No description provided for @settingsConnectionsHeader.
  ///
  /// In he, this message translates to:
  /// **'חיבורים'**
  String get settingsConnectionsHeader;

  /// No description provided for @settingsMoodle.
  ///
  /// In he, this message translates to:
  /// **'מודל'**
  String get settingsMoodle;

  /// No description provided for @settingsNotConnected.
  ///
  /// In he, this message translates to:
  /// **'לא מחובר'**
  String get settingsNotConnected;

  /// No description provided for @settingsDisconnect.
  ///
  /// In he, this message translates to:
  /// **'ניתוק'**
  String get settingsDisconnect;

  /// No description provided for @settingsConnectMoodle.
  ///
  /// In he, this message translates to:
  /// **'חיבור למודל'**
  String get settingsConnectMoodle;

  /// No description provided for @settingsDisconnectTitle.
  ///
  /// In he, this message translates to:
  /// **'לנתק את מודל?'**
  String get settingsDisconnectTitle;

  /// No description provided for @settingsDisconnectBody.
  ///
  /// In he, this message translates to:
  /// **'הקורסים שיובאו ממודל יוסרו מ-ahead. אפשר לחבר שוב בכל זמן.'**
  String get settingsDisconnectBody;

  /// No description provided for @settingsCancel.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get settingsCancel;

  /// No description provided for @settingsDisconnectFailed.
  ///
  /// In he, this message translates to:
  /// **'הניתוק לא הצליח. כדאי לנסות שוב'**
  String get settingsDisconnectFailed;

  /// No description provided for @settingsAccountHeader.
  ///
  /// In he, this message translates to:
  /// **'חשבון'**
  String get settingsAccountHeader;

  /// No description provided for @settingsDeleteAll.
  ///
  /// In he, this message translates to:
  /// **'מחיקת כל הנתונים'**
  String get settingsDeleteAll;

  /// No description provided for @settingsDeleteAllSubtitle.
  ///
  /// In he, this message translates to:
  /// **'החשבון, החיבורים והסימונים'**
  String get settingsDeleteAllSubtitle;

  /// No description provided for @settingsDeleteExplain.
  ///
  /// In he, this message translates to:
  /// **'יימחקו החשבון, החיבור למודל, הקורסים שיובאו, סימוני \"הוגשה\" ודירוגי הסיכומים. אי אפשר לבטל את המחיקה.'**
  String get settingsDeleteExplain;

  /// No description provided for @settingsDeleteDemoBody.
  ///
  /// In he, this message translates to:
  /// **'במצב הדגמה נמחקים רק נתוני ההדגמה של ההפעלה הזו במכשיר. אין שרת, ולכן אין כאן מחיקה משרת.'**
  String get settingsDeleteDemoBody;

  /// No description provided for @settingsDeleteWord.
  ///
  /// In he, this message translates to:
  /// **'מחק'**
  String get settingsDeleteWord;

  /// No description provided for @settingsDeleteAction.
  ///
  /// In he, this message translates to:
  /// **'מחיקה לצמיתות'**
  String get settingsDeleteAction;

  /// No description provided for @settingsDeleting.
  ///
  /// In he, this message translates to:
  /// **'מוחקים…'**
  String get settingsDeleting;

  /// No description provided for @settingsDeleteOffline.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לאינטרנט, ולכן שום דבר לא נמחק. אפשר לנסות שוב כשהחיבור יחזור.'**
  String get settingsDeleteOffline;

  /// No description provided for @settingsDeleteFailed.
  ///
  /// In he, this message translates to:
  /// **'המחיקה לא הצליחה. כדאי לנסות שוב.'**
  String get settingsDeleteFailed;

  /// No description provided for @settingsConnectedSince.
  ///
  /// In he, this message translates to:
  /// **'מחובר · עודכן לאחרונה {time}'**
  String settingsConnectedSince(String time);

  /// No description provided for @settingsDeleteConfirmLabel.
  ///
  /// In he, this message translates to:
  /// **'כדי לאשר, מקלידים {word}'**
  String settingsDeleteConfirmLabel(String word);

  /// Bottom navigation tab: My Day (S-2).
  ///
  /// In he, this message translates to:
  /// **'בית'**
  String get navHome;

  /// No description provided for @navCalendar.
  ///
  /// In he, this message translates to:
  /// **'לוח'**
  String get navCalendar;

  /// No description provided for @navCourses.
  ///
  /// In he, this message translates to:
  /// **'קורסים'**
  String get navCourses;

  /// No description provided for @navAssignments.
  ///
  /// In he, this message translates to:
  /// **'מטלות'**
  String get navAssignments;

  /// No description provided for @navMore.
  ///
  /// In he, this message translates to:
  /// **'עוד'**
  String get navMore;

  /// Screen titles S-1…S-10 (PRD §10).
  ///
  /// In he, this message translates to:
  /// **'כניסה וחיבור מערכות'**
  String get screenSignIn;

  /// No description provided for @screenMyDay.
  ///
  /// In he, this message translates to:
  /// **'היום שלי'**
  String get screenMyDay;

  /// No description provided for @screenCalendar.
  ///
  /// In he, this message translates to:
  /// **'לוח שנה'**
  String get screenCalendar;

  /// No description provided for @screenCourses.
  ///
  /// In he, this message translates to:
  /// **'הקורסים שלי'**
  String get screenCourses;

  /// No description provided for @screenCourse.
  ///
  /// In he, this message translates to:
  /// **'דף קורס'**
  String get screenCourse;

  /// No description provided for @screenAssignments.
  ///
  /// In he, this message translates to:
  /// **'מטלות'**
  String get screenAssignments;

  /// No description provided for @screenNotifications.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get screenNotifications;

  /// No description provided for @screenSummary.
  ///
  /// In he, this message translates to:
  /// **'סיכום לפני הרצאה'**
  String get screenSummary;

  /// No description provided for @screenLectureMode.
  ///
  /// In he, this message translates to:
  /// **'מצב הרצאה'**
  String get screenLectureMode;

  /// No description provided for @screenPractice.
  ///
  /// In he, this message translates to:
  /// **'הסבר ותרגול'**
  String get screenPractice;

  /// No description provided for @screenSettings.
  ///
  /// In he, this message translates to:
  /// **'הגדרות ופרטיות'**
  String get screenSettings;

  /// No description provided for @screenMore.
  ///
  /// In he, this message translates to:
  /// **'עוד'**
  String get screenMore;

  /// No description provided for @placeholderTitle.
  ///
  /// In he, this message translates to:
  /// **'המסך בבנייה'**
  String get placeholderTitle;

  /// No description provided for @placeholderMessage.
  ///
  /// In he, this message translates to:
  /// **'התוכן של המסך הזה יתווסף בהמשך.'**
  String get placeholderMessage;

  /// App shell (Dina): screens that are not in the Sprint 01 demo (calendar, notifications, S-8, S-9).
  ///
  /// In he, this message translates to:
  /// **'מתוכנן לספרינט הבא'**
  String get plannedTitle;

  /// No description provided for @plannedMessage.
  ///
  /// In he, this message translates to:
  /// **'המסך הזה עוד לא זמין בגרסת ההדגמה. הוא מתוכנן לספרינט הבא.'**
  String get plannedMessage;

  /// No description provided for @homeShortcutsHeader.
  ///
  /// In he, this message translates to:
  /// **'מעבר מהיר למסכים'**
  String get homeShortcutsHeader;

  /// Placeholder course in the courses tab until real data exists.
  ///
  /// In he, this message translates to:
  /// **'קורס לדוגמה'**
  String get sampleCourse;

  /// No description provided for @loadingLabel.
  ///
  /// In he, this message translates to:
  /// **'טוען…'**
  String get loadingLabel;

  /// No description provided for @emptyTitle.
  ///
  /// In he, this message translates to:
  /// **'אין כאן כלום עדיין'**
  String get emptyTitle;

  /// No description provided for @errorTitle.
  ///
  /// In he, this message translates to:
  /// **'משהו השתבש'**
  String get errorTitle;

  /// No description provided for @errorMessage.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון את המידע.'**
  String get errorMessage;

  /// No description provided for @retryAction.
  ///
  /// In he, this message translates to:
  /// **'לנסות שוב'**
  String get retryAction;

  /// Offline bar (NFR-13). time is HH:MM, 24-hour.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור · עודכן לאחרונה {time}'**
  String offlineLastUpdated(String time);

  /// Moved-deadline tag (US-6), shared by D1 and D2. Dates are dd.MM, each passed wrapped in bidi isolates.
  ///
  /// In he, this message translates to:
  /// **'מועד ההגשה השתנה: {from} ← {to}'**
  String deadlineChangedTag(String from, String to);

  /// No description provided for @aiGeneratedLabel.
  ///
  /// In he, this message translates to:
  /// **'נוצר על ידי AI'**
  String get aiGeneratedLabel;

  /// Screen-reader label for the AI-generated badge.
  ///
  /// In he, this message translates to:
  /// **'תוכן זה נוצר על ידי בינה מלאכותית'**
  String get aiGeneratedSemantics;

  /// D1 My Day (Dina, PRD D1). All myDay* keys belong to lib/features/my_day.
  ///
  /// In he, this message translates to:
  /// **'ההרצאה הבאה'**
  String get myDayNextLectureHeader;

  /// No description provided for @myDayTodayHeader.
  ///
  /// In he, this message translates to:
  /// **'הרצאות היום'**
  String get myDayTodayHeader;

  /// No description provided for @myDayWeekHeader.
  ///
  /// In he, this message translates to:
  /// **'להגשה השבוע'**
  String get myDayWeekHeader;

  /// No description provided for @myDayAllAssignments.
  ///
  /// In he, this message translates to:
  /// **'לכל המטלות'**
  String get myDayAllAssignments;

  /// No description provided for @myDayNoLecturesToday.
  ///
  /// In he, this message translates to:
  /// **'אין היום הרצאות'**
  String get myDayNoLecturesToday;

  /// No description provided for @myDayNextAssignment.
  ///
  /// In he, this message translates to:
  /// **'המטלה הבאה: {title} · {course} · עד {date}'**
  String myDayNextAssignment(String title, String course, String date);

  /// No description provided for @myDayNothingDueThisWeek.
  ///
  /// In he, this message translates to:
  /// **'אין מטלות להגשה השבוע.'**
  String get myDayNothingDueThisWeek;

  /// No description provided for @myDayToday.
  ///
  /// In he, this message translates to:
  /// **'היום'**
  String get myDayToday;

  /// No description provided for @myDayTomorrow.
  ///
  /// In he, this message translates to:
  /// **'מחר'**
  String get myDayTomorrow;

  /// No description provided for @myDayWhen.
  ///
  /// In he, this message translates to:
  /// **'{day}, {time}'**
  String myDayWhen(String day, String time);

  /// No description provided for @myDayLectureLine.
  ///
  /// In he, this message translates to:
  /// **'הרצאה {number} · {topic}'**
  String myDayLectureLine(int number, String topic);

  /// No description provided for @myDaySummaryReady.
  ///
  /// In he, this message translates to:
  /// **'הסיכום מוכן'**
  String get myDaySummaryReady;

  /// No description provided for @myDaySummaryPreparing.
  ///
  /// In he, this message translates to:
  /// **'הסיכום בהכנה'**
  String get myDaySummaryPreparing;

  /// No description provided for @myDaySummaryNoMaterials.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין חומרים'**
  String get myDaySummaryNoMaterials;

  /// No description provided for @myDaySummaryUnavailable.
  ///
  /// In he, this message translates to:
  /// **'הסיכום לא זמין'**
  String get myDaySummaryUnavailable;

  /// No description provided for @myDaySummaryPartial.
  ///
  /// In he, this message translates to:
  /// **'סיכום חלקי'**
  String get myDaySummaryPartial;

  /// No description provided for @myDayOpenSummary.
  ///
  /// In he, this message translates to:
  /// **'פתיחת הסיכום'**
  String get myDayOpenSummary;

  /// No description provided for @myDayDueOn.
  ///
  /// In he, this message translates to:
  /// **'עד {date}'**
  String myDayDueOn(String date);

  /// No description provided for @myDayDaysLeft.
  ///
  /// In he, this message translates to:
  /// **'{days, plural, =0{להגשה היום} =1{להגשה מחר} other{עוד {days} ימים}}'**
  String myDayDaysLeft(int days);

  /// No description provided for @myDaySubmitted.
  ///
  /// In he, this message translates to:
  /// **'הוגשה'**
  String get myDaySubmitted;

  /// Bell button tooltip and screen-reader label.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =0{התראות, אין חדשות} =1{התראות, התראה חדשה אחת} other{התראות, {count} חדשות}}'**
  String myDayNotifications(int count);

  /// No description provided for @myDayNotificationsOffTitle.
  ///
  /// In he, this message translates to:
  /// **'התראות כבויות'**
  String get myDayNotificationsOffTitle;

  /// No description provided for @myDayNotificationsOffBody.
  ///
  /// In he, this message translates to:
  /// **'לא יגיעו תזכורות להגשות ולסיכומים. אפשר להפעיל אותן בהגדרות המכשיר.'**
  String get myDayNotificationsOffBody;

  /// No description provided for @myDayRefreshFailed.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור, ולכן הנתונים לא רועננו. מוצגים הנתונים השמורים.'**
  String get myDayRefreshFailed;

  /// My Day's entry to S-8, shown only while a lecture is happening (FR-8, NFR-12).
  ///
  /// In he, this message translates to:
  /// **'מצב הרצאה'**
  String get myDayLectureModeTitle;

  /// No description provided for @myDayLectureModeNow.
  ///
  /// In he, this message translates to:
  /// **'עכשיו: {course}, הרצאה {number}'**
  String myDayLectureModeNow(String course, int number);

  /// D2 Assignments (Dina, PRD D2). All assignments* keys belong to lib/features/assignments.
  ///
  /// In he, this message translates to:
  /// **'עד {date}'**
  String assignmentsDueOn(String date);

  /// No description provided for @assignmentsDaysLeft.
  ///
  /// In he, this message translates to:
  /// **'{days, plural, =0{להגשה היום} =1{להגשה מחר} other{עוד {days} ימים}}'**
  String assignmentsDaysLeft(int days);

  /// No description provided for @assignmentsOverdue.
  ///
  /// In he, this message translates to:
  /// **'המועד עבר'**
  String get assignmentsOverdue;

  /// No description provided for @assignmentsSubmitted.
  ///
  /// In he, this message translates to:
  /// **'הוגשה'**
  String get assignmentsSubmitted;

  /// No description provided for @assignmentsMarkedSubmitted.
  ///
  /// In he, this message translates to:
  /// **'{title} סומנה כהוגשה'**
  String assignmentsMarkedSubmitted(String title);

  /// No description provided for @assignmentsUnmarked.
  ///
  /// In he, this message translates to:
  /// **'הסימון של {title} בוטל'**
  String assignmentsUnmarked(String title);

  /// No description provided for @assignmentsUndo.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get assignmentsUndo;

  /// No description provided for @assignmentsSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור. כדאי לנסות שוב'**
  String get assignmentsSaveFailed;

  /// No description provided for @assignmentsEmpty.
  ///
  /// In he, this message translates to:
  /// **'אין מטלות כרגע'**
  String get assignmentsEmpty;

  /// No description provided for @assignmentsEmptyHelp.
  ///
  /// In he, this message translates to:
  /// **'כשיהיו מטלות בקורסים שלך, הן יופיעו כאן.'**
  String get assignmentsEmptyHelp;

  /// No description provided for @assignmentsPersonalNote.
  ///
  /// In he, this message translates to:
  /// **'הסימון \"הוגשה\" הוא תזכורת אישית ב-ahead בלבד. ahead לא מגישה דבר למודל.'**
  String get assignmentsPersonalNote;

  /// D3 lecture preparation (Dina, PRD D3). All lecturePrep* keys belong to lib/features/lecture_prep.
  ///
  /// In he, this message translates to:
  /// **'{course} · הרצאה {number} · {topic}'**
  String lecturePrepHeader(String course, int number, String topic);

  /// Header when the course isn't among the student's imported courses.
  ///
  /// In he, this message translates to:
  /// **'הרצאה {number} · {topic}'**
  String lecturePrepHeaderNoCourse(int number, String topic);

  /// No description provided for @lecturePrepToday.
  ///
  /// In he, this message translates to:
  /// **'היום'**
  String get lecturePrepToday;

  /// No description provided for @lecturePrepTomorrow.
  ///
  /// In he, this message translates to:
  /// **'מחר'**
  String get lecturePrepTomorrow;

  /// No description provided for @lecturePrepWhen.
  ///
  /// In he, this message translates to:
  /// **'{day}, {time}'**
  String lecturePrepWhen(String day, String time);

  /// Shown on every SummaryOrigin.sample summary instead of the AI label.
  ///
  /// In he, this message translates to:
  /// **'סיכום לדוגמה (הדגמה)'**
  String get lecturePrepSampleLabel;

  /// No description provided for @lecturePrepPartialLabel.
  ///
  /// In he, this message translates to:
  /// **'סיכום חלקי'**
  String get lecturePrepPartialLabel;

  /// No description provided for @lecturePrepPartialHelp.
  ///
  /// In he, this message translates to:
  /// **'מבוסס על נושא ההרצאה בסילבוס בלבד'**
  String get lecturePrepPartialHelp;

  /// No description provided for @lecturePrepPrevious.
  ///
  /// In he, this message translates to:
  /// **'בהרצאה הקודמת'**
  String get lecturePrepPrevious;

  /// No description provided for @lecturePrepTodayPart.
  ///
  /// In he, this message translates to:
  /// **'היום נלמד'**
  String get lecturePrepTodayPart;

  /// No description provided for @lecturePrepLink.
  ///
  /// In he, this message translates to:
  /// **'הקשר ביניהם'**
  String get lecturePrepLink;

  /// No description provided for @lecturePrepPreparingTitle.
  ///
  /// In he, this message translates to:
  /// **'הסיכום בהכנה'**
  String get lecturePrepPreparingTitle;

  /// No description provided for @lecturePrepPreparingBody.
  ///
  /// In he, this message translates to:
  /// **'הסיכום יהיה מוכן לפני ההרצאה. בינתיים אפשר לעיין בחומרים המקוריים.'**
  String get lecturePrepPreparingBody;

  /// No description provided for @lecturePrepNoMaterialsTitle.
  ///
  /// In he, this message translates to:
  /// **'אין עדיין חומרים להרצאה הזו'**
  String get lecturePrepNoMaterialsTitle;

  /// No description provided for @lecturePrepNoMaterialsBody.
  ///
  /// In he, this message translates to:
  /// **'הסיכום יוכן אחרי שיעלו חומרים להרצאה במודל.'**
  String get lecturePrepNoMaterialsBody;

  /// No description provided for @lecturePrepUnavailableTitle.
  ///
  /// In he, this message translates to:
  /// **'הסיכום לא זמין'**
  String get lecturePrepUnavailableTitle;

  /// No description provided for @lecturePrepUnavailableBody.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו להכין סיכום להרצאה הזו. אפשר לעיין בחומרים המקוריים.'**
  String get lecturePrepUnavailableBody;

  /// No description provided for @lecturePrepNotFoundTitle.
  ///
  /// In he, this message translates to:
  /// **'הסיכום לא נמצא'**
  String get lecturePrepNotFoundTitle;

  /// No description provided for @lecturePrepNotFoundBody.
  ///
  /// In he, this message translates to:
  /// **'אפשר לחזור ל\"היום שלי\" ולבחור הרצאה משם.'**
  String get lecturePrepNotFoundBody;

  /// No description provided for @lecturePrepRateQuestion.
  ///
  /// In he, this message translates to:
  /// **'הסיכום עזר לך?'**
  String get lecturePrepRateQuestion;

  /// No description provided for @lecturePrepRateUp.
  ///
  /// In he, this message translates to:
  /// **'הסיכום עזר'**
  String get lecturePrepRateUp;

  /// No description provided for @lecturePrepRateDown.
  ///
  /// In he, this message translates to:
  /// **'הסיכום לא עזר'**
  String get lecturePrepRateDown;

  /// No description provided for @lecturePrepRateSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור את הדירוג. כדאי לנסות שוב'**
  String get lecturePrepRateSaveFailed;

  /// No description provided for @lecturePrepMaterialsHeader.
  ///
  /// In he, this message translates to:
  /// **'החומרים המקוריים'**
  String get lecturePrepMaterialsHeader;

  /// Date is dd.MM wrapped in bidi isolates.
  ///
  /// In he, this message translates to:
  /// **'עודכן ב-{date}'**
  String lecturePrepMaterialUpdated(String date);

  /// No description provided for @lecturePrepLectureMode.
  ///
  /// In he, this message translates to:
  /// **'מצב הרצאה'**
  String get lecturePrepLectureMode;

  /// No description provided for @lecturePrepBackHome.
  ///
  /// In he, this message translates to:
  /// **'חזרה ל\"היום שלי\"'**
  String get lecturePrepBackHome;

  /// F1 lecture mode (Dina, S-8). All lectureMode* keys belong to lib/features/lecture_mode.
  ///
  /// In he, this message translates to:
  /// **'מתקיימת עכשיו'**
  String get lectureModeLiveNow;

  /// No description provided for @lectureModeLectureLine.
  ///
  /// In he, this message translates to:
  /// **'הרצאה {number} · {topic}'**
  String lectureModeLectureLine(int number, String topic);

  /// No description provided for @lectureModeSlideLabel.
  ///
  /// In he, this message translates to:
  /// **'שקופית'**
  String get lectureModeSlideLabel;

  /// No description provided for @lectureModeSlideOf.
  ///
  /// In he, this message translates to:
  /// **'מתוך {count}'**
  String lectureModeSlideOf(int count);

  /// Screen-reader value of the slide picker.
  ///
  /// In he, this message translates to:
  /// **'שקופית {slide} מתוך {count}'**
  String lectureModeSlideValue(int slide, int count);

  /// No description provided for @lectureModePreviousSlide.
  ///
  /// In he, this message translates to:
  /// **'השקופית הקודמת'**
  String get lectureModePreviousSlide;

  /// No description provided for @lectureModeNextSlide.
  ///
  /// In he, this message translates to:
  /// **'השקופית הבאה'**
  String get lectureModeNextSlide;

  /// No description provided for @lectureModeMarkButton.
  ///
  /// In he, this message translates to:
  /// **'לא הבנתי'**
  String get lectureModeMarkButton;

  /// Screen-reader label of the big button.
  ///
  /// In he, this message translates to:
  /// **'לא הבנתי. סימון של שקופית {slide}'**
  String lectureModeMarkSemantics(int slide);

  /// No description provided for @lectureModeMarked.
  ///
  /// In he, this message translates to:
  /// **'שקופית {slide} סומנה'**
  String lectureModeMarked(int slide);

  /// Read by screen readers with the undo snackbar (FR-9).
  ///
  /// In he, this message translates to:
  /// **'אפשר לבטל בתוך {seconds} שניות מהסימון'**
  String lectureModeUndoHint(int seconds);

  /// No description provided for @lectureModeUndo.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get lectureModeUndo;

  /// No description provided for @lectureModeUndone.
  ///
  /// In he, this message translates to:
  /// **'הסימון של שקופית {slide} בוטל'**
  String lectureModeUndone(int slide);

  /// No description provided for @lectureModeUndoExpired.
  ///
  /// In he, this message translates to:
  /// **'עברו {seconds} שניות, ולכן אי אפשר לבטל. הסימון נשאר.'**
  String lectureModeUndoExpired(int seconds);

  /// No description provided for @lectureModeUndoGone.
  ///
  /// In he, this message translates to:
  /// **'הסימון הזה כבר לא קיים.'**
  String get lectureModeUndoGone;

  /// No description provided for @lectureModeUndoFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לבטל את הסימון. כדאי לנסות שוב'**
  String get lectureModeUndoFailed;

  /// No description provided for @lectureModeDuplicate.
  ///
  /// In he, this message translates to:
  /// **'כבר סימנת את השקופית הזו'**
  String get lectureModeDuplicate;

  /// No description provided for @lectureModeMarkFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור את הסימון. כדאי לנסות שוב'**
  String get lectureModeMarkFailed;

  /// No description provided for @lectureModeInvalidSlide.
  ///
  /// In he, this message translates to:
  /// **'השקופית הזו לא קיימת בהרצאה. כדאי לבדוק את המספר'**
  String get lectureModeInvalidSlide;

  /// No description provided for @lectureModeEndedTitle.
  ///
  /// In he, this message translates to:
  /// **'ההרצאה הסתיימה'**
  String get lectureModeEndedTitle;

  /// No description provided for @lectureModeEndedBody.
  ///
  /// In he, this message translates to:
  /// **'{course} · הרצאה {number}. אפשר לעבור עכשיו להסברים ולתרגול.'**
  String lectureModeEndedBody(String course, int number);

  /// No description provided for @lectureModeEndedNotSaved.
  ///
  /// In he, this message translates to:
  /// **'ההרצאה הסתיימה, ולכן הסימון לא נשמר.'**
  String get lectureModeEndedNotSaved;

  /// No description provided for @lectureModeGoToLiveLecture.
  ///
  /// In he, this message translates to:
  /// **'להרצאה שמתקיימת עכשיו'**
  String get lectureModeGoToLiveLecture;

  /// No description provided for @lectureModeNoLectureTitle.
  ///
  /// In he, this message translates to:
  /// **'אין הרצאה כרגע'**
  String get lectureModeNoLectureTitle;

  /// No description provided for @lectureModeNoLectureBody.
  ///
  /// In he, this message translates to:
  /// **'מצב הרצאה נפתח בזמן הרצאה, לפי מערכת השעות. אפשר לחזור לכאן כשההרצאה מתחילה.'**
  String get lectureModeNoLectureBody;

  /// No description provided for @lectureModeOpenPractice.
  ///
  /// In he, this message translates to:
  /// **'להסברים ולתרגול'**
  String get lectureModeOpenPractice;

  /// No description provided for @lectureModeMarksHeader.
  ///
  /// In he, this message translates to:
  /// **'הסימונים שלך'**
  String get lectureModeMarksHeader;

  /// No description provided for @lectureModeMarkTitle.
  ///
  /// In he, this message translates to:
  /// **'שקופית {slide}'**
  String lectureModeMarkTitle(int slide);

  /// time is HH:MM, 24-hour, wrapped in bidi isolates.
  ///
  /// In he, this message translates to:
  /// **'{time} · {status}'**
  String lectureModeMarkDetails(String time, String status);

  /// No description provided for @lectureModeMarkPending.
  ///
  /// In he, this message translates to:
  /// **'ממתין לשליחה'**
  String get lectureModeMarkPending;

  /// No description provided for @lectureModeMarkSynced.
  ///
  /// In he, this message translates to:
  /// **'נשמר'**
  String get lectureModeMarkSynced;

  /// No description provided for @lectureModeNoMarks.
  ///
  /// In he, this message translates to:
  /// **'עוד לא סימנת שקופיות בהרצאה הזו.'**
  String get lectureModeNoMarks;

  /// No description provided for @lectureModeMarksFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון את הסימונים.'**
  String get lectureModeMarksFailed;

  /// No description provided for @lectureModeDemoBody.
  ///
  /// In he, this message translates to:
  /// **'בהדגמה יש הרצאה בכל שעה. הסימונים נשמרים רק במכשיר הזה עד סגירת האפליקציה, והשליחה לשרת מדומה.'**
  String get lectureModeDemoBody;

  /// S-9 header (F2): the lecture of the explanations.
  ///
  /// In he, this message translates to:
  /// **'הרצאה {number} · {topic}'**
  String practiceHeaderLine(int number, String topic);

  /// No description provided for @practiceMarkedCount.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{שקופית אחת שסימנת} other{{count} שקופיות שסימנת}}'**
  String practiceMarkedCount(int count);

  /// No description provided for @practiceSlideTitle.
  ///
  /// In he, this message translates to:
  /// **'שקופית {slide}'**
  String practiceSlideTitle(int slide);

  /// Time is HH:MM wrapped in bidi isolates.
  ///
  /// In he, this message translates to:
  /// **'סימנת ב-{time}'**
  String practiceMarkedAt(String time);

  /// No description provided for @practicePreparingTitle.
  ///
  /// In he, this message translates to:
  /// **'ההסבר בהכנה'**
  String get practicePreparingTitle;

  /// No description provided for @practicePreparingBody.
  ///
  /// In he, this message translates to:
  /// **'ההסבר והשאלות יופיעו כאן כשיהיו מוכנים.'**
  String get practicePreparingBody;

  /// No description provided for @practiceFailedTitle.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו להכין הסבר'**
  String get practiceFailedTitle;

  /// No description provided for @practiceFailedBody.
  ///
  /// In he, this message translates to:
  /// **'אפשר לנסות שוב, או לחזור לשקופית {slide} בחומרי ההרצאה.'**
  String practiceFailedBody(int slide);

  /// No description provided for @practiceRetry.
  ///
  /// In he, this message translates to:
  /// **'לנסות שוב'**
  String get practiceRetry;

  /// No description provided for @practiceOpenMaterials.
  ///
  /// In he, this message translates to:
  /// **'לחומרי ההרצאה'**
  String get practiceOpenMaterials;

  /// No description provided for @practiceRetryFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לנסות שוב. כדאי לנסות בעוד רגע'**
  String get practiceRetryFailed;

  /// No description provided for @practiceRetryGone.
  ///
  /// In he, this message translates to:
  /// **'הסימון הזה כבר לא קיים.'**
  String get practiceRetryGone;

  /// No description provided for @practiceRetryUnavailable.
  ///
  /// In he, this message translates to:
  /// **'אי אפשר להכין את ההסבר הזה שוב כרגע.'**
  String get practiceRetryUnavailable;

  /// No description provided for @practiceDemoContent.
  ///
  /// In he, this message translates to:
  /// **'תוכן הדגמה'**
  String get practiceDemoContent;

  /// No description provided for @practiceDemoContentSemantics.
  ///
  /// In he, this message translates to:
  /// **'תוכן הדגמה: הטקסט נכתב ביד ולא נוצר ב-AI'**
  String get practiceDemoContentSemantics;

  /// No description provided for @practiceRateQuestion.
  ///
  /// In he, this message translates to:
  /// **'ההסבר עזר לך?'**
  String get practiceRateQuestion;

  /// No description provided for @practiceRateUp.
  ///
  /// In he, this message translates to:
  /// **'ההסבר עזר'**
  String get practiceRateUp;

  /// No description provided for @practiceRateDown.
  ///
  /// In he, this message translates to:
  /// **'ההסבר לא עזר'**
  String get practiceRateDown;

  /// No description provided for @practiceRateFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור את הדירוג. כדאי לנסות שוב'**
  String get practiceRateFailed;

  /// No description provided for @practiceQuestionsHeader.
  ///
  /// In he, this message translates to:
  /// **'שאלות לתרגול'**
  String get practiceQuestionsHeader;

  /// No description provided for @practiceQuestionOf.
  ///
  /// In he, this message translates to:
  /// **'שאלה {index} מתוך {total}'**
  String practiceQuestionOf(int index, int total);

  /// One letter per answer option, in order (4 options, FR-11).
  ///
  /// In he, this message translates to:
  /// **'אבגד'**
  String get practiceOptionLetters;

  /// No description provided for @practiceOptionSemantics.
  ///
  /// In he, this message translates to:
  /// **'תשובה {letter}: {text}'**
  String practiceOptionSemantics(String letter, String text);

  /// No description provided for @practiceYourChoice.
  ///
  /// In he, this message translates to:
  /// **'הבחירה שלך'**
  String get practiceYourChoice;

  /// No description provided for @practiceCorrectAnswer.
  ///
  /// In he, this message translates to:
  /// **'התשובה הנכונה'**
  String get practiceCorrectAnswer;

  /// No description provided for @practiceFeedbackCorrect.
  ///
  /// In he, this message translates to:
  /// **'נכון!'**
  String get practiceFeedbackCorrect;

  /// No description provided for @practiceFeedbackWrong.
  ///
  /// In he, this message translates to:
  /// **'לא נכון. התשובה הנכונה היא {letter}: {answer}'**
  String practiceFeedbackWrong(String letter, String answer);

  /// No description provided for @practiceAnsweredBefore.
  ///
  /// In he, this message translates to:
  /// **'כבר ענית על השאלה הזו, וזו התשובה שנשמרה.'**
  String get practiceAnsweredBefore;

  /// No description provided for @practiceNextQuestion.
  ///
  /// In he, this message translates to:
  /// **'לשאלה הבאה'**
  String get practiceNextQuestion;

  /// No description provided for @practiceScore.
  ///
  /// In he, this message translates to:
  /// **'ענית נכון על {correct} מתוך {total}'**
  String practiceScore(int correct, int total);

  /// No description provided for @practiceAnswerFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לבדוק את התשובה. כדאי לנסות שוב'**
  String get practiceAnswerFailed;

  /// No description provided for @practiceAnswerGone.
  ///
  /// In he, this message translates to:
  /// **'השאלה הזו כבר לא זמינה.'**
  String get practiceAnswerGone;

  /// No description provided for @practiceQuestionsFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון את השאלות.'**
  String get practiceQuestionsFailed;

  /// No description provided for @practiceNoQuestions.
  ///
  /// In he, this message translates to:
  /// **'להסבר הזה אין שאלות לתרגול.'**
  String get practiceNoQuestions;

  /// No description provided for @practiceEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'אין סימונים בהרצאה הזו'**
  String get practiceEmptyTitle;

  /// No description provided for @practiceEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'הסברים ושאלות מופיעים כאן אחרי שמסמנים \"לא הבנתי\" בזמן ההרצאה. אפשר לחזור על החומר בעמוד הקורס.'**
  String get practiceEmptyBody;

  /// No description provided for @practiceOpenCourse.
  ///
  /// In he, this message translates to:
  /// **'לעמוד הקורס'**
  String get practiceOpenCourse;

  /// No description provided for @practiceNotFoundTitle.
  ///
  /// In he, this message translates to:
  /// **'ההרצאה לא נמצאה'**
  String get practiceNotFoundTitle;

  /// No description provided for @practiceNotFoundBody.
  ///
  /// In he, this message translates to:
  /// **'אולי הקישור ישן, או שההרצאה לא שייכת לקורסים שלך.'**
  String get practiceNotFoundBody;

  /// No description provided for @practiceDemoBody.
  ///
  /// In he, this message translates to:
  /// **'בהדגמה ההסברים והשאלות נכתבו ביד ולא נוצרו ב-AI. התשובות והדירוגים נשמרים רק במכשיר הזה עד סגירת האפליקציה.'**
  String get practiceDemoBody;

  /// S-6 (F3): how many notifications are unread.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =0{אין התראות חדשות} =1{התראה חדשה אחת} other{{count} התראות חדשות}}'**
  String notificationsUnreadCount(int count);

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In he, this message translates to:
  /// **'לסמן הכול כנקרא'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsMarkReadFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לסמן את ההתראה כנקראה.'**
  String get notificationsMarkReadFailed;

  /// No description provided for @notificationsMarkAllFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לסמן הכול כנקרא. כדאי לנסות שוב'**
  String get notificationsMarkAllFailed;

  /// Title of an assignmentDue notification (FR-14).
  ///
  /// In he, this message translates to:
  /// **'ההגשה מתקרבת'**
  String get notificationsTitleAssignmentDue;

  /// Title of a moodleChange notification (FR-16).
  ///
  /// In he, this message translates to:
  /// **'עדכון במודל'**
  String get notificationsTitleMoodleChange;

  /// Title of a summaryReady notification (FR-6).
  ///
  /// In he, this message translates to:
  /// **'הסיכום לפני ההרצאה מוכן'**
  String get notificationsTitleSummaryReady;

  /// Title of an explanationReady notification (US-5).
  ///
  /// In he, this message translates to:
  /// **'ההסבר מוכן'**
  String get notificationsTitleExplanationReady;

  /// Read out before an unread notification.
  ///
  /// In he, this message translates to:
  /// **'לא נקראה'**
  String get notificationsUnread;

  /// No description provided for @notificationsTimeNow.
  ///
  /// In he, this message translates to:
  /// **'עכשיו'**
  String get notificationsTimeNow;

  /// No description provided for @notificationsTimeMinutes.
  ///
  /// In he, this message translates to:
  /// **'{minutes, plural, =1{לפני דקה} other{לפני {minutes} דקות}}'**
  String notificationsTimeMinutes(int minutes);

  /// No description provided for @notificationsTimeHours.
  ///
  /// In he, this message translates to:
  /// **'{hours, plural, =1{לפני שעה} =2{לפני שעתיים} other{לפני {hours} שעות}}'**
  String notificationsTimeHours(int hours);

  /// Time is HH:MM wrapped in bidi isolates.
  ///
  /// In he, this message translates to:
  /// **'אתמול, {time}'**
  String notificationsTimeYesterday(String time);

  /// No description provided for @notificationsTimeDays.
  ///
  /// In he, this message translates to:
  /// **'{days, plural, =2{לפני יומיים} other{לפני {days} ימים}}'**
  String notificationsTimeDays(int days);

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'אין התראות'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'כאן יופיעו תזכורות להגשות, עדכונים ממודל, וסיכומים והסברים כשהם מוכנים.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsPermissionTitle.
  ///
  /// In he, this message translates to:
  /// **'התראות לטלפון עוד לא פעילות'**
  String get notificationsPermissionTitle;

  /// No description provided for @notificationsPermissionBody.
  ///
  /// In he, this message translates to:
  /// **'בהדגמה ההתראות מופיעות רק כאן, בתוך האפליקציה. לא מבקשים הרשאה, ושום דבר לא נשלח לטלפון.'**
  String get notificationsPermissionBody;

  /// No description provided for @notificationsDemoBody.
  ///
  /// In he, this message translates to:
  /// **'בהדגמה ההתראות נבנות מהנתונים הבדויים של נועה ומהסימונים שלך. מה שקראת נשמר רק במכשיר הזה עד סגירת האפליקציה.'**
  String get notificationsDemoBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
