/// What the Android home-screen widgets show (#108): the shown language,
/// the cards due and the streak (small, 2 by 1), and the languages with the
/// most cards due and a Start button (medium, 2 by 2). Pure Dart, so it tests
/// with no device; the platform side only stores the text this makes and
/// draws it.
///
/// The widget draws from stored text and never runs the app, so it cannot
/// work out a new day for itself. The text for today and for the next day
/// are both stored, with the day they were worked out for, and the widget
/// picks the right one when it draws ([HomeWidgetKeys.day]).
library;

/// The names the text is stored under, shared with
/// `tools/android_templates/widget/DueWidgetProvider.kt`, which reads them.
abstract final class HomeWidgetKeys {
  /// The shown language's name, or empty when there is none.
  static const String language = 'hw_language';

  /// The day the other keys were worked out for, as `yyyy-mm-dd`, local time.
  static const String day = 'hw_day';

  /// The line about cards due, for [day] itself.
  static const String dueToday = 'hw_due_today';

  /// The line about cards due, for the day after [day].
  static const String dueNext = 'hw_due_next';

  /// The streak line for [day], empty with no streak.
  static const String streakToday = 'hw_streak_today';

  /// The streak line for the day after [day], empty when it will have ended.
  static const String streakNext = 'hw_streak_next';

  /// What the widget says when what it holds is older than that.
  static const String open = 'hw_open';

  /// The medium widget's lines, one language and its cards due on each,
  /// joined by a line break, for [day] itself. Empty when nothing is due.
  static const String languagesToday = 'hw_langs_today';

  /// The same lines for the day after [day].
  static const String languagesNext = 'hw_langs_next';

  /// What the medium widget says when no language has a card due.
  static const String allDone = 'hw_all_done';

  /// The label of the medium widget's Start button.
  static const String start = 'hw_start';

  /// The class of the small widget's provider, as `home_widget` names it.
  static const String androidName = 'DueWidgetProvider';

  /// The class of the medium widget's provider.
  static const String mediumAndroidName = 'DueMediumWidgetProvider';

  /// The address the Start button opens the app with (a deep link, read by
  /// [isStart]); the widget's other taps open the app with no address.
  static const String startUri = 'fluenough://widget/start';

  /// Whether [uri], the address the app was opened with from a widget, is
  /// the Start button's: the app then opens Today, where the due session is.
  static bool isStart(Uri? uri) =>
      uri != null &&
      uri.scheme == 'fluenough' &&
      uri.host == 'widget' &&
      uri.path == '/start';
}

String _asIs(String code, String name) => name;

/// The widget's words, chosen where the locale is known.
class HomeWidgetTexts {
  const HomeWidgetTexts({
    required this.due,
    required this.allDone,
    required this.streak,
    required this.open,
    required this.languageDue,
    required this.start,
    this.languageName = _asIs,
  });

  /// The line for [count] cards due, [count] above zero.
  final String Function(int count) due;

  /// The line for nothing due.
  final String allDone;

  /// The line for a streak of [days] days, [days] above zero.
  final String Function(int days) streak;

  /// The line when the widget has not been refreshed for days.
  final String open;

  /// The medium widget's line for [language] with [count] cards due, [count]
  /// above zero.
  final String Function(String language, int count) languageDue;

  /// The label of the medium widget's Start button.
  final String start;

  /// The language [code]'s name in the widget's own language, where [name]
  /// is its English name.
  final String Function(String code, String name) languageName;
}

/// One language's cards due, for the medium widget.
class HomeWidgetLanguageDue {
  const HomeWidgetLanguageDue({
    required this.name,
    required this.dueToday,
    required this.dueNext,
    this.code = '',
  });

  /// The language's code.
  final String code;

  /// The language's English name.
  final String name;

  /// Cards due by the end of the summary's day, those already due included.
  final int dueToday;

  /// Cards due by the end of the day after.
  final int dueNext;
}

/// The numbers behind the widget, worked out for [day].
class HomeWidgetSummary {
  const HomeWidgetSummary({
    required this.language,
    required this.day,
    required this.dueToday,
    required this.dueNext,
    required this.streak,
    required this.practisedToday,
    this.languages = const <HomeWidgetLanguageDue>[],
    this.languageCode = '',
  });

  /// The shown language's English name, or empty when no language is shown.
  final String language;

  /// The shown language's code.
  final String languageCode;

  /// The calendar day the numbers are for (only the date part matters).
  final DateTime day;

  /// Cards due by the end of [day], those already due included.
  final int dueToday;

  /// Cards due by the end of the day after [day]: what is left to do then if
  /// nothing more is answered.
  final int dueNext;

  /// Days in a row with a review, as the Today page counts them: a day with
  /// none yet does not end it.
  final int streak;

  /// Whether a review was answered on [day].
  final bool practisedToday;

  /// Every language with its cards due, for the medium widget: the ones the
  /// learner learns, in any order. [toData] keeps the top
  /// [HomeWidgetSummary.mediumRows] for each day.
  final List<HomeWidgetLanguageDue> languages;

  /// How many languages the medium widget lists.
  static const int mediumRows = 3;

  /// The streak on the day after [day]: it holds only if [day] had a review.
  int get streakNext => practisedToday ? streak : 0;

  /// [day] as `yyyy-mm-dd`.
  static String dayKey(DateTime day) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${day.year}-${two(day.month)}-${two(day.day)}';
  }

  /// The lines of the top [mediumRows] languages by cards due on one day,
  /// most first, then by the name shown; a language with nothing due is left
  /// out. [countOf] picks the day's count.
  List<String> _topLines(
    HomeWidgetTexts texts,
    int Function(HomeWidgetLanguageDue language) countOf,
  ) {
    String named(HomeWidgetLanguageDue l) => texts.languageName(l.code, l.name);
    final due =
        <HomeWidgetLanguageDue>[
          for (final language in languages)
            if (countOf(language) > 0) language,
        ]..sort((a, b) {
          final byCount = countOf(b).compareTo(countOf(a));
          return byCount != 0 ? byCount : named(a).compareTo(named(b));
        });
    return <String>[
      for (final language in due.take(mediumRows))
        texts.languageDue(
          texts.languageName(language.code, language.name),
          countOf(language),
        ),
    ];
  }

  /// The text to store, by [HomeWidgetKeys].
  Map<String, String> toData(HomeWidgetTexts texts) {
    String due(int count) => count <= 0 ? texts.allDone : texts.due(count);
    String streakLine(int days) => days <= 0 ? '' : texts.streak(days);
    return <String, String>{
      HomeWidgetKeys.language: texts.languageName(languageCode, language),
      HomeWidgetKeys.day: dayKey(day),
      HomeWidgetKeys.dueToday: due(dueToday),
      HomeWidgetKeys.dueNext: due(dueNext),
      HomeWidgetKeys.streakToday: streakLine(streak),
      HomeWidgetKeys.streakNext: streakLine(streakNext),
      HomeWidgetKeys.open: texts.open,
      HomeWidgetKeys.languagesToday: _topLines(
        texts,
        (language) => language.dueToday,
      ).join('\n'),
      HomeWidgetKeys.languagesNext: _topLines(
        texts,
        (language) => language.dueNext,
      ).join('\n'),
      HomeWidgetKeys.allDone: texts.allDone,
      HomeWidgetKeys.start: texts.start,
    };
  }

  /// When to have the widget drawn again with no help from the app: a minute
  /// into each of the next two days. The first turns it to the next day's
  /// line, the second to [HomeWidgetKeys.open] if the app has not been
  /// opened since.
  static List<DateTime> refreshTimes(DateTime now) => <DateTime>[
    for (var i = 1; i <= 2; i++)
      DateTime(now.year, now.month, now.day + i, 0, 1),
  ];
}
