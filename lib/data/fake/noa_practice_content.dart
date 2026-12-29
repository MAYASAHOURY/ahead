/// **Mock** explanations and practice questions for the Noa scenario
/// (S-9). Written by hand for the demo: this is not AI output, and the real
/// product generates them from the lecture's slides on the backend.
///
/// Only the lectures that can be "live" in the demo have content (Data
/// Structures lectures 5 and 6, Operating Systems lecture 4). A mark on any
/// other lecture gets a failed explanation, which shows the US-5 error state.
class NoaPracticeContent {
  const NoaPracticeContent._(this.body, this.questions);

  /// The explanation for [slide]; at most 250 words (FR-10).
  final String Function(int slide) body;

  /// Exactly 3 multiple-choice questions with 4 options each (FR-11).
  final List<MockQuestion> questions;

  /// Content for [lectureId], or null when the demo has none.
  static NoaPracticeContent? forLecture(String lectureId) =>
      _byLecture[lectureId];

  static final Map<String, NoaPracticeContent> _byLecture = {
    'lecture-ds-5': NoaPracticeContent._(
      (slide) =>
          'שקופית $slide: ברשימה מקושרת כל איבר (צומת) שומר ערך ומצביע '
          'לאיבר הבא. בניגוד למערך, האיברים לא יושבים ברצף בזיכרון, ולכן אין '
          'גישה ישירה לאיבר לפי אינדקס: כדי להגיע לאיבר ה-k עוברים על k '
          'צמתים מההתחלה, כלומר O(k). מצד שני, הוספה או מחיקה אחרי צומת '
          'שכבר מחזיקים בו דורשות לשנות מצביע אחד או שניים בלבד, בזמן O(1), '
          'בלי להזיז את שאר האיברים כמו במערך.',
      const [
        MockQuestion(
          'מה הסיבוכיות של גישה לאיבר ה-k ברשימה מקושרת חד-כיוונית?',
          ['O(1)', 'O(log k)', 'O(k)', 'O(k²)'],
          2,
        ),
        MockQuestion('מה צריך לשנות כדי להוסיף צומת חדש אחרי צומת קיים p?', [
          'להזיז את כל האיברים שאחרי p',
          'את המצביע של p ואת המצביע של הצומת החדש',
          'למיין מחדש את הרשימה',
          'להקצות מערך גדול יותר',
        ], 1),
        MockQuestion('מה היתרון העיקרי של רשימה מקושרת על פני מערך?', [
          'גישה מהירה לפי אינדקס',
          'פחות זיכרון לכל איבר',
          'הוספה ומחיקה זולות באמצע הרשימה',
          'האיברים תמיד ממוינים',
        ], 2),
      ],
    ),
    'lecture-ds-6': NoaPracticeContent._(
      (slide) =>
          'שקופית $slide: פונקציה רקורסיבית קוראת לעצמה על קלט קטן יותר, עד '
          'שמגיעים לתנאי עצירה שמחזיר תשובה בלי קריאה נוספת. בלי תנאי עצירה, '
          'או אם הקלט לא קטן בכל קריאה, הקריאות לא מסתיימות והמחסנית '
          'מתמלאת. כדי לבדוק פתרון רקורסיבי שואלים שתי שאלות: האם תנאי '
          'העצירה נכון, והאם בהנחה שהקריאה על הקלט הקטן נכונה, גם התוצאה על '
          'הקלט המלא נכונה.',
      const [
        MockQuestion('מה התפקיד של תנאי העצירה ברקורסיה?', [
          'להאיץ את החישוב',
          'לעצור את הקריאות ולהחזיר תשובה ישירה',
          'לשמור משתנים גלובליים',
          'למנוע שימוש בזיכרון',
        ], 1),
        MockQuestion('מה יקרה אם הקלט לא קטן בכל קריאה רקורסיבית?', [
          'הפונקציה תחזיר 0',
          'הקריאות לא יסתיימו והמחסנית תתמלא',
          'הקומפיילר יתקן זאת אוטומטית',
          'החישוב יהיה מהיר יותר',
        ], 1),
        MockQuestion(
          'כמה קריאות מבצעת factorial(4), כולל הראשונה, אם תנאי העצירה הוא '
          'n == 0?',
          ['3', '4', '5', '6'],
          2,
        ),
      ],
    ),
    'lecture-os-4': NoaPracticeContent._(
      (slide) =>
          'שקופית $slide: מתזמן התהליכים מחליט איזה תהליך ירוץ על המעבד '
          'ולכמה זמן. ב-Round Robin כל תהליך מקבל פרוסת זמן קבועה (quantum), '
          'ואם לא סיים בתוכה הוא חוזר לסוף תור המוכנים. quantum קטן מדי גורם '
          'להרבה החלפות הקשר שמבזבזות זמן מעבד; quantum גדול מדי הופך את '
          'השיטה ל-FCFS ופוגע בזמן התגובה.',
      const [
        MockQuestion('מה קורה ב-Round Robin לתהליך שלא סיים בתוך ה-quantum?', [
          'הוא נעצר לצמיתות',
          'הוא חוזר לסוף תור המוכנים',
          'הוא מקבל עדיפות גבוהה יותר',
          'הוא ממשיך לרוץ עד הסוף',
        ], 1),
        MockQuestion('מה החיסרון של quantum קטן מאוד?', [
          'זמן תגובה ארוך',
          'הרבה החלפות הקשר שמבזבזות זמן מעבד',
          'תהליכים לא יקבלו מעבד לעולם',
          'אין חיסרון',
        ], 1),
        MockQuestion('לאיזו שיטה דומה Round Robin עם quantum גדול מאוד?', [
          'SJF',
          'FCFS',
          'Priority',
          'Multilevel queue',
        ], 1),
      ],
    ),
  };
}

/// One hand-written practice question.
class MockQuestion {
  const MockQuestion(this.question, this.options, this.correct);

  final String question;
  final List<String> options;
  final int correct;
}
