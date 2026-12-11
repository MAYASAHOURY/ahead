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

  /// M1 authentication (Maya, PRD M1). All auth_ keys belong to lib/features/auth.
  ///
  /// In he, this message translates to:
  /// **'כניסה'**
  String get auth_signInTitle;

  /// No description provided for @auth_signUpTitle.
  ///
  /// In he, this message translates to:
  /// **'הרשמה'**
  String get auth_signUpTitle;

  /// No description provided for @auth_welcome.
  ///
  /// In he, this message translates to:
  /// **'ברוכה הבאה ל-ahead'**
  String get auth_welcome;

  /// No description provided for @auth_signUpIntro.
  ///
  /// In he, this message translates to:
  /// **'יוצרים חשבון ומתחילים להתכונן להרצאות.'**
  String get auth_signUpIntro;

  /// No description provided for @auth_nameLabel.
  ///
  /// In he, this message translates to:
  /// **'שם'**
  String get auth_nameLabel;

  /// No description provided for @auth_emailLabel.
  ///
  /// In he, this message translates to:
  /// **'אימייל'**
  String get auth_emailLabel;

  /// No description provided for @auth_passwordLabel.
  ///
  /// In he, this message translates to:
  /// **'סיסמה'**
  String get auth_passwordLabel;

  /// No description provided for @auth_confirmPasswordLabel.
  ///
  /// In he, this message translates to:
  /// **'אימות סיסמה'**
  String get auth_confirmPasswordLabel;

  /// No description provided for @auth_passwordHint.
  ///
  /// In he, this message translates to:
  /// **'לפחות 8 תווים, אות וספרה'**
  String get auth_passwordHint;

  /// No description provided for @auth_signInAction.
  ///
  /// In he, this message translates to:
  /// **'כניסה'**
  String get auth_signInAction;

  /// No description provided for @auth_signUpAction.
  ///
  /// In he, this message translates to:
  /// **'יצירת חשבון'**
  String get auth_signUpAction;

  /// No description provided for @auth_signingIn.
  ///
  /// In he, this message translates to:
  /// **'נכנסת…'**
  String get auth_signingIn;

  /// No description provided for @auth_signingUp.
  ///
  /// In he, this message translates to:
  /// **'יוצרת חשבון…'**
  String get auth_signingUp;

  /// No description provided for @auth_goToSignUp.
  ///
  /// In he, this message translates to:
  /// **'אין לך חשבון? להרשמה'**
  String get auth_goToSignUp;

  /// No description provided for @auth_goToSignIn.
  ///
  /// In he, this message translates to:
  /// **'כבר יש לך חשבון? לכניסה'**
  String get auth_goToSignIn;

  /// No description provided for @auth_signOut.
  ///
  /// In he, this message translates to:
  /// **'יציאה מהחשבון'**
  String get auth_signOut;

  /// No description provided for @auth_showPassword.
  ///
  /// In he, this message translates to:
  /// **'הצגת הסיסמה'**
  String get auth_showPassword;

  /// No description provided for @auth_hidePassword.
  ///
  /// In he, this message translates to:
  /// **'הסתרת הסיסמה'**
  String get auth_hidePassword;

  /// No description provided for @auth_demoModeTitle.
  ///
  /// In he, this message translates to:
  /// **'מצב הדגמה'**
  String get auth_demoModeTitle;

  /// No description provided for @auth_demoModeBody.
  ///
  /// In he, this message translates to:
  /// **'החשבון נשמר רק במכשיר עד סגירת האפליקציה, ואין כאן אימות מאובטח אמיתי.'**
  String get auth_demoModeBody;

  /// No description provided for @auth_nameInvalid.
  ///
  /// In he, this message translates to:
  /// **'צריך למלא שם בין 2 ל-50 תווים'**
  String get auth_nameInvalid;

  /// No description provided for @auth_emailInvalid.
  ///
  /// In he, this message translates to:
  /// **'צריך להזין כתובת אימייל תקינה'**
  String get auth_emailInvalid;

  /// No description provided for @auth_passwordWeak.
  ///
  /// In he, this message translates to:
  /// **'הסיסמה צריכה לכלול לפחות 8 תווים, אות וספרה'**
  String get auth_passwordWeak;

  /// No description provided for @auth_passwordRequired.
  ///
  /// In he, this message translates to:
  /// **'צריך להזין סיסמה'**
  String get auth_passwordRequired;

  /// No description provided for @auth_passwordsDontMatch.
  ///
  /// In he, this message translates to:
  /// **'הסיסמאות לא תואמות'**
  String get auth_passwordsDontMatch;

  /// No description provided for @auth_errorInvalidCredentials.
  ///
  /// In he, this message translates to:
  /// **'האימייל או הסיסמה שגויים'**
  String get auth_errorInvalidCredentials;

  /// No description provided for @auth_errorEmailInUse.
  ///
  /// In he, this message translates to:
  /// **'כבר קיים חשבון עם האימייל הזה'**
  String get auth_errorEmailInUse;

  /// No description provided for @auth_errorNetwork.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב'**
  String get auth_errorNetwork;

  /// No description provided for @auth_errorUnavailable.
  ///
  /// In he, this message translates to:
  /// **'השירות לא זמין כרגע. כדאי לנסות שוב בעוד רגע'**
  String get auth_errorUnavailable;

  /// No description provided for @auth_errorUnknown.
  ///
  /// In he, this message translates to:
  /// **'משהו השתבש. כדאי לנסות שוב'**
  String get auth_errorUnknown;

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
