import 'package:flutter/material.dart' hide Card;

import '../../core/feedback/content_report.dart';
import '../../core/models/card.dart';
import '../../core/models/deck.dart';
import '../../core/placement/placement_questions.dart' show PlacementSkill;
import '../../core/placement/reviewer_check_rules.dart';
import '../../core/placement/v3_result.dart';
import '../../core/placement/v3_session.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/snack.dart';
import '../review/reviewer_check_page.dart';
import 'find_level_labels.dart' show FindLevelRecheck;
import 'path_places.dart';
import 'placement_questions.dart' show PlacementShell;
import 'v3_question_view.dart';
import 'v3_result_page.dart';

/// Two listens in a row, over the whole run, that heard nothing give the
/// microphone up.
const int _unheardLimit = 2;

/// Find my level's V3 run (wiki/Plan-Placement-V3.md, step 7): one question
/// at a time from a [V3Run], the script check first where the course has one,
/// a pause at the soft stop (about 22 questions) with "Keep going" and "See my
/// result", the five-minute budget in the progress wave, and the result at
/// the end.
///
/// Nothing is written while it runs: [onProgress] is told after each change
/// so that the host can save the run (it is resumed within 7 days), and
/// [onFinish] writes the result when the learner presses Done. Leaving
/// part-way (the close button or Back) pauses the run; the page pops with
/// `false`. Done pops with `true`.
class V3RunPage extends StatefulWidget {
  const V3RunPage({
    super.key,
    required this.run,
    required this.restart,
    required this.languageName,
    required this.language,
    this.shown,
    required this.native,
    required this.onProgress,
    required this.onFinish,
    this.cardOf,
    this.recheck,
    this.places = PathPlaces.none,
    this.untested = const <PlacementSkill>[],
    this.lowers,
    this.onKeepOld,
    this.onTaken,
  });

  final V3Run run;

  /// A new run after "I do read it" or "Check the letters again".
  final V3Run Function(V3ScriptStart start) restart;

  final String languageName;
  final LanguageInfo language;

  /// [language] in the script the questions are written in, when that is not
  /// its own.
  final LanguageInfo? shown;
  final LanguageInfo native;

  /// Told after every answer and change: saves the paused run.
  final ValueChanged<V3Run> onProgress;

  /// Writes the result, with the learner's changed starts (how many word
  /// decks each skill starts after). Throws when the write fails.
  final void Function(V3Result result, Map<PlacementSkill, int> overrides)
  onFinish;

  final Card? Function(String id)? cardOf;

  /// The units of the path the result is shown in.
  final PathPlaces places;

  /// The skills the learner has in play that this phone cannot check.
  final List<PlacementSkill> untested;

  /// Whether a result starts the learner below what an earlier check
  /// credited. Done then asks before it is written: use it, or [onKeepOld].
  final bool Function(V3Result result, Map<PlacementSkill, int> overrides)?
  lowers;
  final VoidCallback? onKeepOld;

  /// A Check again over credit nobody confirmed: the result offers its two
  /// choices in place of Done.
  final FindLevelRecheck? recheck;

  /// A review test (wiki/Plan-Onboarding.md, section 7): the run shows no
  /// result and asks nothing at the soft stop. When it ends this is told
  /// what was found, once, and the page pops with `true`; [onFinish] is
  /// never called. Throws when the test cannot be kept.
  final ValueChanged<V3Result>? onTaken;

  @override
  State<V3RunPage> createState() => _V3RunPageState();
}

class _V3RunPageState extends State<V3RunPage> {
  late V3Run _run = widget.run;
  V3Result? _result;
  bool _failed = false;
  bool _handedOver = false;
  int _unheardInARow = 0;

  @override
  void initState() {
    super.initState();
    if (widget.onTaken == null) return;
    // A paused test can have ended at the soft stop.
    if (_run.atCheckpoint) _run.keepGoing();
    if (_run.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handOver());
    }
  }

  void _changed() {
    if (widget.onTaken != null) {
      if (_run.atCheckpoint) _run.keepGoing();
      if (_run.finished) return _handOver();
    }
    if (!_run.finished) widget.onProgress(_run);
    setState(() {});
  }

  /// Ends a review test: tells what was found and leaves.
  void _handOver() {
    if (_handedOver || !mounted) return;
    _handedOver = true;
    try {
      widget.onTaken!(V3Result.of(_run));
    } on Object catch (error, stack) {
      debugPrint('Review test: keeping it failed: $error\n$stack');
      showAppSnackBar(
        context,
        AppLocalizations.of(context)!.findLevelFinishFailed,
      );
      Navigator.of(context).pop(false);
      return;
    }
    Navigator.of(context).pop(true);
  }

  void _listened({required bool heard}) {
    _unheardInARow = heard ? 0 : _unheardInARow + 1;
    if (_unheardInARow >= _unheardLimit) {
      _unheardInARow = 0;
      _run.giveUpMicrophone();
      showAppSnackBar(
        context,
        AppLocalizations.of(context)!.findLevelSkippedSaying,
      );
      _changed();
    }
  }

  void _pause() {
    if (_run.events.isNotEmpty) {
      final l10n = AppLocalizations.of(context)!;
      showAppSnackBar(
        context,
        widget.onTaken == null ? l10n.findLevelPaused : l10n.reviewTestPaused,
      );
    }
    Navigator.of(context).pop(false);
  }

  void _restart(V3ScriptStart start) {
    final run = widget.restart(start);
    widget.onProgress(run);
    setState(() {
      _run = run;
      _result = null;
      _failed = false;
    });
  }

  Future<void> _done(Map<PlacementSkill, int> overrides) async {
    // A Check again has its own two choices on the page.
    if (widget.recheck == null &&
        (widget.lowers?.call(_result!, overrides) ?? false)) {
      final use = await _askLower();
      if (use == null || !mounted) return;
      if (!use) return _keepOld(widget.onKeepOld ?? () {});
    }
    try {
      // At the soft stop, Done ends the run with what it holds.
      if (_run.atCheckpoint) _run.stop();
      widget.onFinish(_result!, overrides);
    } on Object catch (error, stack) {
      debugPrint('Find my level: writing the outcome failed: $error\n$stack');
      setState(() => _failed = true);
      return;
    }
    Navigator.of(context).pop(true);
  }

  /// Whether to use a level lower than the earlier one; null when put off.
  Future<bool?> _askLower() {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.findLevelLowerTitle),
        content: Text(l10n.findLevelTakeBackBody),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('find-level-lower-keep'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.findLevelKeepOld),
          ),
          TextButton(
            key: const ValueKey<String>('find-level-lower-use'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.findLevelUseNew),
          ),
        ],
      ),
    );
  }

  void _keepOld(VoidCallback keep) {
    try {
      keep();
    } on Object catch (error, stack) {
      debugPrint('Find my level: writing the choice failed: $error\n$stack');
      showAppSnackBar(
        context,
        AppLocalizations.of(context)!.findLevelFinishFailed,
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final recheck = widget.recheck;
    // A review test that has ended is on its way out.
    if (widget.onTaken != null && (_run.finished || _run.atCheckpoint)) {
      return const Scaffold();
    }
    // The result card shows at once, at the soft stop too, where it offers
    // Keep going for a sharper answer.
    if (_run.finished || _run.atCheckpoint) {
      final result = _result ??= V3Result.of(_run);
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _pause();
        },
        child: V3ResultPage(
          result: result,
          places: widget.places,
          untested: widget.untested,
          failed: _failed,
          onKeepGoing: _run.atCheckpoint
              ? () {
                  _result = null;
                  _run.keepGoing();
                  _changed();
                }
              : null,
          // The quiet offer to help check cards, after a placement that
          // reached the top band (ADR-0058, W6): off until launch.
          extra: kReviewerCheckEnabled && _run.finished
              ? ReviewerCheckOffer(
                  result: result,
                  data: _run.data,
                  code: _run.data.language,
                  name: widget.languageName,
                )
              : null,
          onDone: _done,
          onRestart: _restart,
          recheck: recheck == null
              ? null
              : FindLevelRecheck(
                  before: recheck.before,
                  onUse: recheck.onUse,
                  onKeep: () => _keepOld(recheck.onKeep),
                ),
        ),
      );
    }
    final question = _run.question;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pause();
      },
      child: question == null
          ? const SizedBox.shrink()
          : PlacementShell(
              onClose: _pause,
              deckName: widget.languageName,
              // The wave is the share of the five minutes and 40 questions
              // used.
              progress: _run.progress,
              report: ContentTarget(
                subject: ContentSubject.card,
                id: question.id,
                pair: languagePair(widget.language.code, widget.native.code),
              ),
              child: V3QuestionView(
                key: ValueKey<String>('${question.id}#${_run.answered}'),
                question: question,
                number: _run.number,
                language: widget.language,
                shown: widget.shown,
                native: widget.native,
                run: _run,
                cardOf: widget.cardOf,
                onChanged: _changed,
                onListened: _listened,
              ),
            ),
    );
  }
}
