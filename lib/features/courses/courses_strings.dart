/// Hebrew UI text for M2 (Moodle connection, my courses, course page).
///
/// Sprint 01 exception (as in M1): kept in the feature folder, moves to the
/// shared ARB after Sprint 01.
abstract final class CoursesStrings {
  // Connect Moodle (US-1).
  static const connectTitle = 'חיבור למודל';
  static const connectIntro =
      'מדביקים כאן את הטוקן האישי שלך ממודל. ahead קוראת ממנו בלבד, ולעולם לא מבקשת את סיסמת המודל.';
  static const tokenLabel = 'טוקן אישי של מודל';
  static const showToken = 'הצגת הטוקן';
  static const hideToken = 'הסתרת הטוקן';
  static const checkToken = 'בדיקת הטוקן';
  static const checkingToken = 'בודקת את הטוקן…';
  static const tokenRequired = 'צריך להדביק טוקן';
  static const helpTitle = 'איך משיגים טוקן?';
  static const helpSteps =
      '1. נכנסים לאתר המודל של המכללה.\n'
      '2. פותחים את תפריט המשתמש ← העדפות ← מפתחות אבטחה.\n'
      '3. מעתיקים את המפתח של שירות האפליקציה (Moodle mobile web service).\n'
      '4. מדביקים אותו כאן. לא מדביקים סיסמה.';
  static const demoBody =
      'אין חיבור אמיתי למודל. להדגמה מקלידים \u2066noa-ok\u2069 (שני קורסים) או \u2066noa-empty\u2069 (בלי קורסים). לא להדביק טוקן אמיתי.';

  static const tokenInvalid = 'הטוקן לא תקין';
  static const tokenInvalidHelp =
      'ייתכן שהוא שגוי או שפג תוקפו. אפשר להעתיק אותו שוב ממודל.';
  static const noActiveCourses = 'לא נמצאו קורסים פעילים';
  static const noActiveCoursesHelp =
      'הטוקן תקין, אבל אין לך כרגע קורסים פעילים במודל.';
  static const tryAgain = 'לנסות שוב';

  // Choose courses.
  static const chooseTitle = 'אילו קורסים לייבא?';
  static const chooseHelp = 'אפשר לבחור קורס אחד או יותר, ולהוסיף עוד בהמשך.';
  static const importAction = 'ייבוא קורסים';
  static const importing = 'מייבאת…';
  static String selectedCount(int n) =>
      n == 1 ? 'נבחר קורס אחד' : 'נבחרו $n קורסים';

  // My courses.
  static const myCoursesTitle = 'הקורסים שלי';
  static const addCourses = 'הוספת קורסים';
  static const notConnectedTitle = 'עוד לא חיברת את מודל';
  static const notConnectedMessage =
      'מחברים את מודל עם טוקן אישי ובוחרים אילו קורסים לראות כאן.';
  static const connectAction = 'חיבור למודל';

  // Course page (S-4).
  static const coursePageTitle = 'דף קורס';
  static const lecturesHeader = 'הרצאות';
  static const materialsHeader = 'חומרים';
  static const assignmentsHeader = 'מטלות';
  static const noLectures = 'אין עדיין הרצאות בקורס הזה.';
  static const noMaterials = 'אין עדיין חומרים בקורס הזה.';
  static const noAssignments = 'אין מטלות בקורס הזה.';
  static String lectureTitle(int number, String topic) =>
      'הרצאה $number · $topic';
  static String updatedOn(String date) => 'עודכן ב-$date';
  static String dueOn(String date) => 'להגשה עד $date';
  static const submitted = 'הוגש';
  static const courseNotFoundTitle = 'הקורס לא נמצא';
  static const courseNotFoundMessage =
      'אולי הקורס לא יובא ממודל, או שהחיבור למודל נותק.';

  // Errors.
  static const errorNetwork =
      'אין חיבור לאינטרנט. כדאי לבדוק את החיבור ולנסות שוב';
  static const errorUnavailable = 'מודל לא זמין כרגע. כדאי לנסות שוב בעוד רגע';
  static const errorUnknown = 'משהו השתבש. כדאי לנסות שוב';
}
