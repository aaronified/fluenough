// The rules of onboarding and reviewing (wiki/Plan-Onboarding.md, sections 6
// to 8 and 11): who can review what, when they are asked, which tests wait,
// the pace of invitations, and what is kept of what was offered.

import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/models/review_event.dart';
import 'package:fluenough/core/onboarding/intros.dart';
import 'package:fluenough/core/onboarding/pace.dart';
import 'package:fluenough/core/onboarding/review_rules.dart';
import 'package:fluenough/core/review/review_pairs.dart';
import 'package:fluenough/core/scheduling/fsrs.dart';

const ReviewPair _teEn = ReviewPair('te', 'en');
const ReviewPair _teTa = ReviewPair('te', 'ta');
const ReviewPair _hiEn = ReviewPair('hi', 'en');

ReviewerLanguages _knows(Map<String, bool> scripts) =>
    ReviewerLanguages(known: scripts.keys.toSet(), readsScript: scripts);

/// An answer on [day], or what a level test credits with no answer.
ReviewEvent _event(DateTime day, {bool credit = false}) => ReviewEvent(
  at: day,
  deckId: 'te-en-review-words',
  cardId: 'te-9901',
  mode: DrillMode.recognition,
  grade: credit ? 5 : 3,
  elapsed: credit ? Duration.zero : const Duration(seconds: 2),
  before: null,
  after: _state(day),
);

FsrsState _state(DateTime at) => FsrsState(
  stability: 3,
  difficulty: 5,
  intervalDays: 3,
  dueAt: at.add(const Duration(days: 3)),
  lastReviewAt: at,
);

DateTime _day(int n) => DateTime(2026, 10, 1 + n);

void main() {
  group('the courses a person can review', () {
    test('are Fluenough\'s own, listed or on the phone: added decks and '
        'private languages do not count', () {
      final courses = fluenoughCourses(
        listed: const <ReviewPair>[_teEn],
        onPhone: const <PhoneCourse>[
          (pair: _teEn, added: false, private: false),
          (pair: _teTa, added: false, private: false),
          (pair: _hiEn, added: true, private: false),
          (pair: ReviewPair('qaa', 'en'), added: false, private: true),
        ],
      );
      expect(courses, <ReviewPair>[_teEn, _teTa]);
    });

    test('are those whose two languages are known and scripts read', () {
      const courses = <ReviewPair>[_teEn, _teTa, _hiEn];
      expect(
        reviewableCourses(
          courses,
          _knows(const <String, bool>{'te': true, 'en': true}),
        ),
        <ReviewPair>[_teEn],
      );
      // Two known languages need not make a course, and one is none.
      expect(
        reviewableCourses(
          courses,
          _knows(const <String, bool>{'ta': true, 'en': true}),
        ),
        isEmpty,
      );
      expect(
        reviewableCourses(courses, _knows(const <String, bool>{'en': true})),
        isEmpty,
      );
      // Hindustani read in no script of its course.
      expect(
        reviewableCourses(
          courses,
          _knows(const <String, bool>{'hi': false, 'en': true}),
        ),
        isEmpty,
      );
    });

    test('a language never asked about its script is the one named', () {
      const reviewer = ReviewerLanguages(
        known: <String>{'en', 'te'},
        readsScript: <String, bool>{'en': true},
      );
      expect(unansweredScript(reviewer), 'te');
      expect(
        unansweredScript(_knows(const <String, bool>{'en': true})),
        isNull,
      );
    });
  });

  group('the reviewer as setup\'s answers leave them', () {
    const all = <String, int>{
      'speak': SkillLevel.getBy,
      'hear': SkillLevel.getBy,
      'read:telugu': SkillLevel.getBy,
      'write:telugu': SkillLevel.getBy,
    };

    test('a language known needs both speech skills and one script read and '
        'written; one learned needs them known well', () {
      expect(knownToReview(all), isTrue);
      expect(knownToReview(all, learned: true), isFalse);
      expect(
        knownToReview(<String, int>{...all, 'hear': SkillLevel.little}),
        isFalse,
      );
      expect(
        knownToReview(<String, int>{...all, 'write:telugu': SkillLevel.little}),
        isFalse,
      );
      expect(knownToReview(<String, int>{'gesture': SkillLevel.getBy}), isTrue);
      // The app's letters are read and written already.
      expect(
        knownToReview(const <String, int>{
          'speak': SkillLevel.getBy,
          'hear': SkillLevel.getBy,
        }, appScript: 'latin'),
        isTrue,
      );
    });

    test('the app\'s language counts as known', () {
      final reviewer = reviewerFromAnswers(
        known: <String, Map<String, int>>{'te': all},
        learning: const <String>{},
        scriptsRead: const <String, bool>{'te': true},
        app: 'en',
      );
      expect(reviewer.known, <String>{'te', 'en'});
      expect(reviewer.canReview(_teEn), isTrue);
    });
  });

  group('the reviewing question', () {
    bool due({
      Intro? asked,
      bool on = false,
      bool code = false,
      bool key = false,
      bool wished = false,
      bool guide = false,
      List<ReviewPair> reviewable = const <ReviewPair>[_teEn],
    }) => reviewQuestionDue(
      asked: asked,
      reviewingOn: on,
      hasCode: code,
      hasKey: key,
      wished: wished,
      guideSeen: guide,
      reviewable: reviewable,
    );

    test('is asked of someone never asked, who never reviewed and has a '
        'course to review', () {
      expect(due(), isTrue);
      expect(due(asked: const Intro()), isFalse);
      expect(due(on: true), isFalse);
      expect(due(code: true), isFalse);
      expect(due(key: true), isFalse);
      expect(due(wished: true), isFalse);
      expect(due(guide: true), isFalse);
      expect(due(reviewable: const <ReviewPair>[]), isFalse);
    });

    test('comes with the first course to review, and names the language '
        'just saved', () {
      expect(gaveFirstCourse(const [], const [_teEn]), isTrue);
      expect(gaveFirstCourse(const [_hiEn], const [_hiEn, _teEn]), isFalse);
      expect(gaveFirstCourse(const [], const []), isFalse);
      expect(questionCourse(const [_hiEn, _teEn], justSaved: 'te'), _teEn);
      expect(questionCourse(const [_hiEn, _teEn], justSaved: 'ta'), _hiEn);
      expect(questionCourse(const []), isNull);
    });
  });

  group('the tests that wait', () {
    test('a level test waits for a course skipped, with a test, neither taken '
        'nor ended', () {
      final intros = const Intros().ended(
        IntroId.level('bn'),
        IntroOutcome.refused,
      );
      expect(
        levelTestsWaiting(
          learning: const <String>['te', 'bn', 'hi', 'ta', 'es'],
          hasTest: (code) => code != 'ta',
          placed: (code) => code == 'hi',
          skipped: (code) => code != 'es',
          intros: intros,
        ),
        <String>['te'],
      );
    });

    test('a review test waits for a wish with no code or key, for the ticked '
        'courses first', () {
      List<String> waiting({
        bool wants = true,
        bool code = false,
        bool key = false,
        List<ReviewPair> ticked = const <ReviewPair>[],
      }) => reviewTestsWaiting(
        wants: wants,
        hasCode: code,
        hasKey: key,
        ticked: ticked,
        reviewable: const <ReviewPair>[_teEn, _hiEn],
        hasTest: (language) => language != 'ta',
      );
      expect(waiting(), <String>['te', 'hi']);
      expect(waiting(ticked: const <ReviewPair>[_hiEn]), <String>['hi']);
      // A ticked course with no test falls back to those reviewable.
      expect(
        waiting(ticked: const <ReviewPair>[ReviewPair('ta', 'en')]),
        <String>['te', 'hi'],
      );
      expect(waiting(wants: false), isEmpty);
      expect(waiting(code: true), isEmpty);
      expect(waiting(key: true), isEmpty);
    });

    test('the review card returns a week after "Not now", twice and no '
        'more', () {
      expect(reviewCardShows(const [], _day(0)), isTrue);
      expect(reviewCardShows([_day(0)], _day(6)), isFalse);
      expect(reviewCardShows([_day(0)], _day(7)), isTrue);
      expect(reviewCardShows([_day(0), _day(7)], _day(13)), isFalse);
      expect(reviewCardShows([_day(0), _day(7)], _day(14)), isTrue);
      expect(reviewCardShows([_day(0), _day(7), _day(14)], _day(90)), isFalse);
      expect(levelCardShows(const []), isTrue);
      expect(levelCardShows([_day(0)]), isFalse);
    });
  });

  group('the pace', () {
    test('practice days count answers, not a level test\'s credit', () {
      expect(
        practiceDays([
          _event(DateTime(2026, 10, 2, 9)),
          _event(DateTime(2026, 10, 2, 21)),
          _event(DateTime(2026, 10, 4), credit: true),
          _event(DateTime(2026, 10, 5)),
        ]),
        <DateTime>[DateTime(2026, 10, 2), DateTime(2026, 10, 5)],
      );
    });

    bool allowed(
      int today,
      List<int> shown,
      List<int> practised, {
      bool catchingUp = false,
      bool busy = false,
    }) => invitationAllowed(
      today: _day(today),
      shownOn: <DateTime>[for (final d in shown) _day(d)],
      practised: <DateTime>[for (final d in practised) _day(d)],
      catchingUp: catchingUp,
      busyOpen: busy,
    );

    test('one invitation a day, with a day of practice between two', () {
      expect(allowed(0, [], []), isTrue);
      expect(allowed(1, [1], [0, 1]), isFalse);
      // Shown on day 1, nothing practised since before today.
      expect(allowed(2, [1], [0, 1]), isFalse);
      expect(allowed(3, [1], [0, 1, 2]), isTrue);
    });

    test('after the 14th day of practice, a week apart', () {
      final many = <int>[for (var i = 0; i < 20; i++) i];
      expect(allowed(20, [15], many), isFalse);
      expect(allowed(22, [15], many), isTrue);
    });

    test('none while catching up, in a busy open, or on the first day back '
        'after more than two weeks', () {
      expect(allowed(5, [], [4], catchingUp: true), isFalse);
      expect(allowed(5, [], [4], busy: true), isFalse);
      expect(allowed(20, [], [4]), isFalse);
      expect(allowed(18, [], [4]), isTrue);
    });

    test('an offer comes once more, 30 days and 10 practice days after "Not '
        'now", and never after it is taken or refused', () {
      final shown = Intro(days: <DateTime>[_day(0)]);
      List<DateTime> practised(int days) => <DateTime>[
        for (var i = 1; i <= days; i++) _day(i),
      ];
      bool may(Intro? intro, int today, int days) =>
          mayOffer(intro, today: _day(today), practised: practised(days));
      expect(may(null, 0, 0), isTrue);
      expect(may(shown, 29, 12), isFalse);
      expect(may(shown, 30, 9), isFalse);
      expect(may(shown, 30, 10), isTrue);
      expect(may(Intro(days: <DateTime>[_day(0), _day(30)]), 90, 60), isFalse);
      expect(may(const Intro(outcome: IntroOutcome.done), 90, 60), isFalse);
      expect(may(const Intro(outcome: IntroOutcome.refused), 90, 60), isFalse);
    });
  });

  group('the summary\'s invitations', () {
    test('are paced by the days an invitation was shown, not by a hint\'s or '
        'the test card\'s', () {
      final intros = const Intros()
          .shownOn(IntroId.reviewAsk, _day(1))
          .shownOn(IntroId.reminder, _day(2))
          .shownOn(IntroId.level('te'), _day(3))
          .shownOn(IntroId.reviewCard, _day(4))
          .shownOn(IntroId.levelCard('te'), _day(5))
          .shownOn(IntroId.swipe, _day(6));
      expect(
        invitationDays(intros),
        unorderedEquals(<DateTime>[_day(1), _day(2), _day(3)]),
      );
    });

    test('the daily reminder waits for the fourth day of practice, and is not '
        'offered to someone who has it or set its time', () {
      bool due(int days, {bool on = false, bool moved = false}) =>
          reminderOfferDue(
            asked: null,
            today: _day(days),
            practised: <DateTime>[for (var i = 1; i <= days; i++) _day(i)],
            on: on,
            timeChanged: moved,
          );
      expect(due(3), isFalse);
      expect(due(4), isTrue);
      expect(due(4, on: true), isFalse);
      expect(due(4, moved: true), isFalse);
    });

    test('the question\'s card waits for a day after the offers were filled, '
        'as an update or a restore fills them', () {
      expect(reviewCardDayReached(null, _day(3)), isFalse);
      expect(reviewCardDayReached(_day(3), _day(3)), isFalse);
      expect(reviewCardDayReached(_day(3), _day(4)), isTrue);
    });
  });

  group('what was offered', () {
    test('is kept by permanent id, and read back', () {
      final intros = const Intros()
          .shownOn(IntroId.levelCard('te'), _day(0))
          .shownOn(IntroId.levelCard('te'), _day(0))
          .ended(IntroId.reviewAsk, IntroOutcome.refused)
          .filledWith(<String>[IntroId.swipe], _day(3));
      final read = Intros.tryParse(intros.toStored())!;
      expect(read.toStored(), intros.toStored());
      expect(read['level_card:te']!.days, <DateTime>[_day(0)]);
      expect(read['review_ask']!.outcome, IntroOutcome.refused);
      expect(read['swipe']!.outcome, IntroOutcome.done);
      expect(read.version, kIntroVersion);
      expect(read.filled, _day(3));
      expect(const Intros().toStored(), isEmpty);
      expect(Intros.tryParse('')!.entries, isEmpty);
      expect(Intros.tryParse('not json'), isNull);
    });

    test('a later version fills only the offers it brought, and leaves one '
        'shown and undecided to come back', () {
      // Filled for the first version, then a level card shown once.
      final kept = const Intros()
          .filledWith(const <String>[], _day(0))
          .shownOn(IntroId.levelCard('te'), _day(1));
      int since(String id) => id == 'brought_later' ? kIntroVersion + 1 : 1;
      final filled = kept.filledWith(
        <String>['brought_later', IntroId.levelCard('te'), IntroId.swipe],
        _day(5),
        since: since,
      );
      expect(filled['brought_later']!.outcome, IntroOutcome.done);
      expect(filled[IntroId.levelCard('te')]!.outcome, isNull);
      expect(filled[IntroId.levelCard('te')]!.days, <DateTime>[_day(1)]);
      expect(filled[IntroId.swipe], isNull);
      // A restore reads history for every offer again.
      final restored = kept.filledWith(
        <String>[IntroId.levelCard('te')],
        _day(5),
        again: true,
      );
      expect(restored[IntroId.levelCard('te')]!.outcome, IntroOutcome.done);
    });

    test('filling never undoes a refusal', () {
      final intros = const Intros()
          .ended(IntroId.reminder, IntroOutcome.refused)
          .filledWith(<String>[IntroId.reminder], _day(1));
      expect(intros[IntroId.reminder]!.outcome, IntroOutcome.refused);
    });

    test('a restore keeps what this phone decided, adds the backup\'s, and '
        'joins the days', () {
      final phone = const Intros()
          .ended(IntroId.reviewAsk, IntroOutcome.refused)
          .shownOn(IntroId.reminder, _day(2));
      final backup = const Intros()
          .shownOn(IntroId.reviewAsk, _day(0))
          .ended(IntroId.reviewAsk, IntroOutcome.done)
          .shownOn(IntroId.reminder, _day(1))
          .ended(IntroId.widget, IntroOutcome.done);
      final merged = phone.mergedWith(backup);
      expect(merged['review_ask']!.outcome, IntroOutcome.refused);
      expect(merged['review_ask']!.days, <DateTime>[_day(0)]);
      expect(merged['reminder']!.days, <DateTime>[_day(1), _day(2)]);
      expect(merged['widget']!.outcome, IntroOutcome.done);
    });

    test('history fills the offers already met', () {
      const evidence = IntroEvidence(
        answered: true,
        started: <String>{'te'},
        setUp: true,
        reviewing: true,
        reminder: true,
        hardCards: true,
        readingWithoutLatin: <String>{'te'},
        widget: true,
        backup: true,
      );
      expect(
        evidence.done,
        unorderedEquals(<String>[
          'swipe',
          'sound',
          'language_bar',
          'level:te',
          'level_card:te',
          'languages',
          'speaking',
          'review_ask',
          'reminder',
          'hard_cards',
          'reading:te',
          'widget',
          'backup',
        ]),
      );
      expect(const IntroEvidence().done, isEmpty);
    });

    test('a review test is kept by the language tested, whole ones only', () {
      final tests = <String, ReviewTestRecord>{
        'te': (day: _day(1), native: 'en', result: 'B1'),
      };
      final stored = reviewTestsToStored(tests);
      expect(tryParseReviewTests(stored), tests);
      expect(reviewTestsToStored(const {}), isEmpty);
      expect(tryParseReviewTests(''), isEmpty);
      expect(tryParseReviewTests('{"te": {"day": "2026-10-02"}}'), isEmpty);
    });
  });
}
