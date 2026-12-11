/// Hebrew UI text for M1 (sign-up, sign-in, sign-out).
///
/// Sprint 01 exception: kept inside the feature folder so M1 does not edit
/// the shared ARB files while other features change them in parallel. Moves
/// to `lib/core/l10n/app_he.arb` after Sprint 01.
abstract final class AuthStrings {
  static const signInTitle = 'כניסה';
  static const signUpTitle = 'הרשמה';
  static const welcome = 'ברוכה הבאה ל-ahead';
  static const signUpIntro = 'יוצרים חשבון ומתחילים להתכונן להרצאות.';

  static const nameLabel = 'שם';
  static const emailLabel = 'אימייל';
  static const passwordLabel = 'סיסמה';
  static const confirmPasswordLabel = 'אימות סיסמה';
  static const passwordHint = 'לפחות 8 תווים, אות וספרה';

  static const signInAction = 'כניסה';
  static const signUpAction = 'יצירת חשבון';
  static const signingIn = 'נכנסת…';
  static const signingUp = 'יוצרת חשבון…';
  static const goToSignUp = 'אין לך חשבון? להרשמה';
  static const goToSignIn = 'כבר יש לך חשבון? לכניסה';
  static const signOut = 'יציאה מהחשבון';

  static const showPassword = 'הצגת הסיסמה';
  static const hidePassword = 'הסתרת הסיסמה';

  static const demoModeTitle = 'מצב הדגמה';
  static const demoModeBody =
      'החשבון נשמר רק במכשיר עד סגירת האפליקציה, ואין כאן אימות מאובטח אמיתי.';

  // Validation (PRD M1 §6).
  static const nameInvalid = 'צריך למלא שם בין 2 ל-50 תווים';
  static const emailInvalid = 'צריך להזין כתובת אימייל תקינה';
  static const passwordWeak = 'הסיסמה צריכה לכלול לפחות 8 תווים, אות וספרה';
  static const passwordRequired = 'צריך להזין סיסמה';
  static const passwordsDontMatch = 'הסיסמאות לא תואמות';

  // Errors from the auth service (PRD M1 §5).
  static const errorInvalidCredentials = 'האימייל או הסיסמה שגויים';
  static const errorEmailInUse = 'כבר קיים חשבון עם האימייל הזה';
  static const errorNetwork =
      'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב';
  static const errorUnavailable =
      'השירות לא זמין כרגע. כדאי לנסות שוב בעוד רגע';
  static const errorUnknown = 'משהו השתבש. כדאי לנסות שוב';
}
