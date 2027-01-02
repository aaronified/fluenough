import 'dart:math' as math;

import '../core/models/deck.dart';
import '../core/scheduling/daily_budget.dart';
import '../core/scheduling/daily_timer.dart';

/// One language's day on Today (#521, #485): the minutes it is given, how
/// many are spent, what is waiting, and how the app divides the rest of the
/// day between reviews and new words.
class DailyPlan {
  const DailyPlan({
    required this.language,
    required this.goalMinutes,
    required this.extraMinutes,
    required this.spent,
    required this.secondsPerCard,
    required this.due,
    required this.newAvailable,
    required this.split,
    this.secondsPerTeach = DailyBudget.defaultSecondsPerTeach,
    this.finished = false,
    this.hasLessons = true,
  });

  final LanguageInfo language;

  /// The day's session ran to its end today ([SettingsNotifier.finishDay]),
  /// with its minutes spent or with nothing left to ask before they were.
  final bool finished;

  /// Whether the course has anything to teach this learner. A course with
  /// none has no day, so it is never [done] (#2406).
  final bool hasLessons;

  /// The minutes a day the learner chose for this language (15 at first).
  final int goalMinutes;

  /// Minutes added to today with "+ 5 min" or "Keep going", or taken off
  /// with a long press: gone tomorrow.
  final int extraMinutes;

  /// Time spent today on this language's cards, each answer capped as hours
  /// spent caps it (#227).
  final Duration spent;

  /// Seconds a card takes this learner, for turning minutes to cards.
  final double secondsPerCard;

  /// Seconds teaching a new word takes this learner, for turning the new
  /// words of the split into minutes.
  final double secondsPerTeach;

  /// Reviews waiting, whatever today's budget.
  final int due;

  /// New words a session could teach.
  final int newAvailable;

  /// What the rest of today's budget buys. With the budget spent, what
  /// "Keep going" would buy: one step of minutes.
  final DailySplit split;

  /// The minutes of today's time that go to reviews, as [split] divides it
  /// (#1009): its reviews at [secondsPerCard] each, about, in whole minutes.
  int get reviewMinutes =>
      DailyBudget.minutesOfSeconds(split.reviews * secondsPerCard);

  /// The minutes that go to new words, as [split] divides it: each word is
  /// taught, then asked [DailyPlanner.teachPasses] times (#1009).
  ///
  /// The remainder of the time left, so that the two never add up to more
  /// than is left: with one minute left, 1 min review and 0 min new.
  int get newMinutes {
    final planned = DailyBudget.minutesOfSeconds(
      split.newWords *
          (secondsPerTeach + DailyPlanner.teachPasses * secondsPerCard),
    );
    final leftSeconds = minutes * 60 - spent.inSeconds;
    final left = DailyBudget.minutesOfSeconds(leftSeconds.toDouble());
    return math.max(0, math.min(planned, left - reviewMinutes));
  }

  /// The minutes today's session is for: the goal and what was added.
  int get minutes =>
      math.max(DailyBudget.minMinutes, goalMinutes + extraMinutes);

  /// Whole minutes done, rounded down and never more than [minutes], for
  /// "12 of 15 min": the minutes really spent, also once the day is [done]
  /// (#2403).
  int get minutesDone => math.min(minutes, totalMinutes);

  /// How much of today's budget is spent, from 0 to 1: the ring. Full once
  /// the day is [done].
  double get fraction => !hasLessons
      ? 0
      : done
      ? 1.0
      : math.min(1.0, spent.inSeconds / (minutes * 60));

  /// Today's minutes are all spent.
  bool get budgetDone => spent.inSeconds >= minutes * 60;

  /// Some of today's minutes are spent, and some are left.
  bool get inProgress => spent > Duration.zero && !done;

  /// Nothing waits, nothing can be taught, and no review would fill the
  /// time: the session's own plan is empty ([DailyPlanner.whole]).
  bool get nothingLeft => split.cards == 0;

  /// The button reads "Done for today": the budget is spent, the day's
  /// session ran to its end, or there is nothing left to ask.
  bool get done => hasLessons && (budgetDone || finished || nothingLeft);

  /// The day's whole time in minutes, rounded down: the goal's minutes and
  /// any Keep going time, which the clock adds to [spent] (#1009).
  int get totalMinutes => spent.inSeconds ~/ 60;

  /// More time was spent than the day's [minutes]: Keep going time exists.
  bool get keptGoing => totalMinutes > minutes;

  /// Today reads the day's total, "5 min today", rather than "5 of 15 min":
  /// the day is [done] and its time is not the goal's, whether it went on
  /// past it or ended early with nothing left to ask (#2403).
  bool get showsTotal => done && totalMinutes != minutes;

  /// About how many minutes the waiting reviews take, for the catching-up
  /// line.
  int get dueMinutes =>
      DailyBudget.minutesFor(due, secondsPerCard: secondsPerCard);

  /// How many days at the goal it takes to clear the waiting reviews.
  int get daysToCatchUp => DailyBudget.daysToCatchUp(
    due,
    DailyBudget.cardsFor(goalMinutes, secondsPerCard: secondsPerCard),
  );

  /// Reviews and new words are shown only while there is something to do.
  bool get showsSplit => hasLessons && !done;
}

/// One day's session while it runs (#886): its clock, and what it has asked
/// and taught so far, so that each round is planned on what is left.
class DailyRun {
  DailyRun({
    required this.language,
    required this.clock,
    this.spentAtStart = Duration.zero,
    this.dayMinutes = DailyBudget.defaultMinutes,
    this.keepGoing = false,
    this.taughtBefore = 0,
    this.pairsBefore = 0,
    this.scriptBefore = 0,
  });

  final String language;
  final DailyCountdown clock;

  /// A Keep going stretch (#1010): the day's session after its minutes are
  /// done, which serves the cards closest to due and some new words under
  /// the guards of [DailyBudget].
  final bool keepGoing;

  /// The words already taught today when the session began (#1010): Keep
  /// going's cap counts them with the words this session teaches, which the
  /// log does not hold until they are answered.
  final int taughtBefore;

  /// The new skills of taught words introduced today when the session
  /// began ([AppStateToday.newPairsToday]), counted with those this session
  /// serves against [DailyBudget.newPairsPerDay].
  final int pairsBefore;

  /// The script words taught today when the session began
  /// ([AppStateToday.scriptWordsToday]), counted with those it teaches against
  /// [DailyBudget.catchUpScriptWords].
  final int scriptBefore;

  /// The minutes the day was for when the session began
  /// ([DailyPlan.minutes]).
  final int dayMinutes;

  /// The time Today counted as spent when the session began.
  final Duration spentAtStart;

  /// The cards asked or taught so far this session: none is asked twice
  /// as a review.
  final Set<String> asked = <String>{};

  /// How many new words the session has taught.
  int taught = 0;

  /// How many new skills of taught words the session has served.
  int pairs = 0;

  /// How many script words the session has taught.
  int scriptTaught = 0;
}
