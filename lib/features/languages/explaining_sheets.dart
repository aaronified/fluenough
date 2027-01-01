/// What explains lessons (ADR-0064), as the learner sees and chooses it: the
/// line that says why, "Explain X in" for one course, the usual language for
/// every course, and the question asked before a change takes a language out
/// of the lessons it explains.
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/language_skills.dart';
import '../../app/learner_reading.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/decks/deck_index.dart';
import '../../core/languages/explaining.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/snack.dart';
import '../downloads/download_text.dart';
import 'language_names.dart';
import 'skill_sliders.dart';

/// [code] as a language that is known or explains: its own name, Hindi and
/// never Hindustani.
String explainerName(AppState state, List<SpokenLanguage> all, String code) {
  if (shippedName(code) case final name?) return name;
  final spoken = all.where((l) => l.code == code).firstOrNull;
  if (spoken != null && spoken.ownName.isNotEmpty) return spoken.ownName;
  final named = state.languages.where((l) => l.code == code).firstOrNull;
  return spoken?.name ?? named?.name ?? code;
}

/// [code]'s name in the interface language, as a course is called.
String courseName(
  AppLocalizations l10n,
  AppState state,
  List<SpokenLanguage> all,
  String code,
) => l10n.languageNameOf(
  code,
  all.where((l) => l.code == code).firstOrNull?.name ??
      state.languages.where((l) => l.code == code).firstOrNull?.name ??
      code,
);

/// The title of a course's page and sheets, "తెలుగు · तेलुगु": [languageTitle]
/// with its name in the language its lessons are in.
String courseTitle(
  AppLocalizations l10n,
  AppState state,
  List<SpokenLanguage> all,
  String code,
) {
  final language = all.where((l) => l.code == code).firstOrNull;
  if (language == null) return courseName(l10n, state, all, code);
  return languageTitle(
    l10n,
    language,
    state.standingOf(language),
    nameInLessons(
      l10n,
      state.courseNative(code) ??
          state.settings.courseUse(code) ??
          state.usualExplaining,
      code,
      language.name,
    ),
  );
}

/// A language's page or sheet title: its own name, in the one script lessons
/// practise where there is one, then [named], its name in another language.
String languageTitle(
  AppLocalizations l10n,
  SpokenLanguage? language,
  LanguageStanding? standing,
  String named,
) {
  if (language == null) return named;
  final practised = standing?.practised ?? const <SkillKey>{};
  final scripts = <String>{for (final key in practised) ?key.script};
  final own = language.ownNameIn(scripts.length == 1 ? scripts.first : null);
  if (own.isEmpty) return named;
  if (practised.isEmpty || own == named || l10n.localeName == language.code) {
    return own;
  }
  return '$own · $named';
}

/// Why [course] is explained in [use]: nothing where it is the usual
/// language. In setup, [reading] is what has been answered so far.
String explainWhyLine(
  AppLocalizations l10n,
  AppState state,
  List<SpokenLanguage> all,
  String course,
  String use, {
  LearnerReading? reading,
}) {
  final learner = reading ?? SavedReading(state);
  final usual = explainerName(state, all, learner.usualExplaining);
  final used = explainerName(state, all, use);
  return switch (learner.whyExplained(course, use)) {
    ExplainWhy.ownChoice => l10n.explainYourChoice,
    ExplainWhy.self => l10n.explainSelf,
    ExplainWhy.usual => '',
    ExplainWhy.notMade => l10n.explainNotMade(usual),
    ExplainWhy.little =>
      '${l10n.explainNotMade(usual)} ${l10n.explainLittle(used)}',
    ExplainWhy.noEnglish =>
      '${l10n.explainNotMade(usual)} ${l10n.explainNoEnglish(used)}',
    ExplainWhy.notSaid =>
      '${l10n.explainNotMade(usual)} ${l10n.explainNotSaid(used)}',
  };
}

/// Says what [course] is explained in now, with [undo].
void toastExplaining(
  BuildContext context,
  AppState state,
  List<SpokenLanguage> all,
  String course,
  VoidCallback undo,
) {
  final l10n = AppLocalizations.of(context)!;
  final name = courseName(l10n, state, all, course);
  final next = state.settings.courseNext(course);
  final use = state.settings.courseUse(course) ?? state.courseNative(course);
  if (use == null) return;
  showAppSnackBar(
    context,
    next == null
        ? l10n.toastExplained(name, explainerName(state, all, use))
        : l10n.toastStays(
            name,
            explainerName(state, all, use),
            explainerName(state, all, next),
          ),
    actionLabel: l10n.commonUndo,
    onAction: undo,
  );
}

/// Asks whether the lessons [move] names should move: false to keep them,
/// true to move them, null when the dialog is dismissed. [level] is what the
/// language is said to be read at now, or null when it is removed.
Future<bool?> askExplainingMove(
  BuildContext context,
  AppState state,
  List<SpokenLanguage> all,
  ExplainingMove move, {
  int? level,
}) {
  final l10n = AppLocalizations.of(context)!;
  final from = explainerName(state, all, move.from);
  final to = explainerName(state, all, move.to);
  String courses(Iterable<String> codes) =>
      <String>[for (final c in codes) courseName(l10n, state, all, c)]
          .join(', ');
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.moveTitle(from)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              level == null
                  ? l10n.moveBodyRemoved(from, to)
                  : l10n.moveBodyLevel(from, levelName(l10n, level), to),
            ),
            if (move.moved.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(l10n.moveChanges(courses(move.moved.keys))),
            ],
            if (move.stay.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(l10n.moveStays(to, from, courses(move.stay))),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.explainKeep(from)),
        ),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.moveTo(to)),
        ),
      ],
    ),
  );
}

/// "Explain X in" for [course]: the usual language or one of its own.
Future<void> showCourseExplainSheet(
  BuildContext context, {
  required List<SpokenLanguage> all,
  required String course,
}) => _showSheet(context, _ExplainSheet(all: all, course: course));

/// The language every course without its own choice is explained in.
Future<void> showUsualExplainSheet(
  BuildContext context, {
  required List<SpokenLanguage> all,
}) => _showSheet(context, _ExplainSheet(all: all));

Future<void> _showSheet(BuildContext context, Widget sheet) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      // The sheet's own safe area covers only the top, so the last row would
      // be drawn under the system navigation bar without this one.
      builder: (_) => SafeArea(top: false, child: sheet),
    );

class _ExplainSheet extends StatefulWidget {
  const _ExplainSheet({required this.all, this.course});

  final List<SpokenLanguage> all;

  /// Null for the usual language.
  final String? course;

  @override
  State<_ExplainSheet> createState() => _ExplainSheetState();
}

/// The value of the row that gives a course back to the usual language.
const String _same = '';

class _ExplainSheetState extends State<_ExplainSheet> {
  /// The row asking how well its language is read, if one is open.
  String? _asking;

  AppState get _state => AppScope.read(context);

  String _name(String code) => explainerName(_state, widget.all, code);

  /// Every language a course is explained in, the app's first.
  List<String> _teaching() {
    final state = _state;
    final codes = <String>{
      for (final language
          in state.deckDownloads?.index?.languages ?? const <IndexLanguage>[])
        for (final native in language.natives) native.code,
      ...state.explainingCounts().keys,
      if (widget.course case final course?)
        for (final option in state.madeIn(course)) option.native.code,
    }.toList();
    int rank(String code) => code == state.appLanguageCode
        ? 0
        : code == 'en'
        ? 1
        : 2;
    return codes..sort((a, b) {
      final by = rank(a).compareTo(rank(b));
      return by != 0 ? by : _name(a).compareTo(_name(b));
    });
  }

  /// Whether [code] is read well enough to be picked without being asked.
  bool _reads(String code) =>
      code == _state.appLanguageCode ||
      (_state.readLevelOf(code) ?? ReadLevel.notYet) >= ReadLevel.little;

  String? _littleNote(AppLocalizations l10n, String code) =>
      code != _state.appLanguageCode &&
          _state.readLevelOf(code) == ReadLevel.little
      ? l10n.levelReadLittle
      : null;

  /// Chooses [code]; [before] is what Undo puts back, where something was
  /// saved on the way here.
  void _choose(String code, [VoidCallback? before]) {
    final state = _state;
    final l10n = AppLocalizations.of(context)!;
    final course = widget.course;
    final undo = before ?? state.languageUndo();
    if (course == null) {
      state.chooseUsualExplaining(code);
      showAppSnackBar(
        context,
        l10n.toastExplainedAll(_name(code)),
        actionLabel: l10n.commonUndo,
        onAction: undo,
      );
    } else {
      code == _same
          ? state.followUsualExplaining(course)
          : state.chooseNative(course, code);
      toastExplaining(context, state, widget.all, course, undo);
    }
    state.haptics.select();
    Navigator.of(context).pop();
  }

  void _answer(String code, int level) {
    final language = widget.all.where((l) => l.code == code).firstOrNull;
    if (language == null) return;
    final undo = _state.languageUndo();
    _state.setReadLevel(language, level);
    _state.haptics.select();
    if (level > ReadLevel.notYet) {
      _choose(code, undo);
    } else {
      setState(() => _asking = null);
    }
  }

  /// "All 34 units", or how many there are and what fills the rest.
  String _covers(AppLocalizations l10n, String course, String code) {
    final option = _state
        .madeIn(course)
        .where((o) => o.native.code == code)
        .firstOrNull;
    final covered = option?.covered;
    final total = option?.total;
    if (covered == null || total == null) return '';
    if (covered >= total) return l10n.nativeChoiceCoverageAll(total);
    final chain = _state.courseChain(course, code);
    return chain.length > 1
        ? l10n.explainSomeUnits(covered, total, _name(chain[1]))
        : l10n.explainUnitsComing(covered, total);
  }

  /// What choosing [code] takes: nothing, or a download.
  String _phone(AppLocalizations l10n, String course, String code) {
    final downloads = _state.deckDownloads;
    if (downloads == null) return '';
    final missing = downloads.missingIn(
      course,
      _state.courseChain(course, code),
    );
    if (missing.isEmpty) {
      return downloads.hasDecks(course) ? l10n.explainOnPhone : '';
    }
    return l10n.explainToDownload(
      formatSize(l10n, missing.fold(0, (sum, file) => sum + file.size)),
    );
  }

  String _line(List<String?> parts) => <String>[
    for (final part in parts)
      if (part != null && part.isNotEmpty) part,
  ].join(' · ');

  Widget _radioRow(String value, String title, String subtitle) => GroupedTile(
    key: ValueKey<String>('explain-$value'),
    title: title,
    subtitle: subtitle.isEmpty ? null : subtitle,
    onTap: () => _choose(value),
    leading: Radio<String>(
      value: value,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: const VisualDensity(
        horizontal: VisualDensity.minimumDensity,
        vertical: VisualDensity.minimumDensity,
      ),
    ),
  );

  Widget _deadRow(String title, String subtitle) => GroupedTile(
    leading: const Icon(Icons.block),
    title: title,
    subtitle: subtitle,
    titleColor: Theme.of(context).colorScheme.onSurfaceVariant,
  );

  /// A language never read from: a tap asks how well first.
  Widget _askRow(String code, String subtitle) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final open = _asking == code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GroupedTile(
          key: ValueKey<String>('explain-ask-$code'),
          title: _name(code),
          subtitle: _line(<String?>[
            subtitle,
            _state.readLevelOf(code) == ReadLevel.notYet
                ? l10n.levelReadNot
                : l10n.levelTapToSay,
          ]),
          expanded: open,
          onTap: () => setState(() => _asking = open ? null : code),
          leading: const Icon(Icons.radio_button_unchecked),
        ),
        if (open)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.levelAskRead, style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    for (var level = 0; level <= ReadLevel.well; level++)
                      ActionChip(
                        key: ValueKey<String>('read-$code-$level'),
                        label: Text(levelName(l10n, level)),
                        onPressed: () => _answer(code, level),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _courseRows(AppLocalizations l10n, String course) {
    final state = _state;
    final usual = state.usualExplaining;
    final own = state.settings.courseNative(course);
    final made = <String>{
      for (final option in state.madeIn(course)) option.native.code,
    }..remove(course);
    final usualMade = made.contains(usual);
    return <Widget>[
      if (usualMade)
        _radioRow(
          _same,
          l10n.explainSameAll(_name(usual)),
          _line(<String?>[
            _covers(l10n, course, usual),
            _phone(l10n, course, usual),
          ]),
        )
      else
        _deadRow(
          l10n.explainSameAll(_name(usual)),
          usual == course ? l10n.explainCourseItself : l10n.explainNotMadeYet,
        ),
      for (final code in _teaching())
        if (code != usual || own == usual)
          if (!made.contains(code))
            _deadRow(
              _name(code),
              code == course
                  ? l10n.explainCourseItself
                  : l10n.explainNotMadeYet,
            )
          else
            () {
              final subtitle = _line(<String?>[
                _covers(l10n, course, code),
                _phone(l10n, course, code),
                _littleNote(l10n, code),
              ]);
              return _reads(code) ||
                      own == code ||
                      state.courseNative(course) == code
                  ? _radioRow(code, _name(code), subtitle)
                  : _askRow(code, subtitle);
            }(),
    ];
  }

  List<Widget> _usualRows(AppLocalizations l10n) {
    final state = _state;
    final counts = state.explainingCounts();
    final total = state.learningCodes.length;
    final codes = _teaching();
    final usual = state.usualExplaining;
    return <Widget>[
      // The one chosen now first.
      for (final code in <String>[
        if (codes.contains(usual)) usual,
        ...codes.where((c) => c != usual),
      ])
        if ((counts[code] ?? 0) == 0)
          _deadRow(_name(code), l10n.explainUnsupported)
        else
          () {
            final count = counts[code]!;
            final subtitle = _line(<String?>[
              count >= total
                  ? l10n.explainCoursesAll(total)
                  : l10n.explainCoursesSome(count, total),
              _littleNote(l10n, code),
            ]);
            return _reads(code) || code == state.usualExplaining
                ? _radioRow(code, _name(code), subtitle)
                : _askRow(code, subtitle);
          }(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final course = widget.course;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[
        state.settings,
        state.deckDownloads,
      ]),
      builder: (context, _) {
        final own = course == null ? null : state.settings.courseNative(course);
        final made = <String>{
          if (course != null)
            for (final option in state.madeIn(course)) option.native.code,
        };
        final chosen = course == null
            ? state.usualExplaining
            : own ??
                  (made.contains(state.usualExplaining)
                      ? _same
                      : state.courseNative(course));
        // "Tamil (English)": the courses that keep their own choice.
        final ownStay = <String>[
          if (course == null)
            for (final c in state.learningCodes)
              if (state.settings.courseNative(c) case final chosenFor?)
                l10n.commonLanguageWithCode(
                  courseName(l10n, state, widget.all, c),
                  _name(chosenFor),
                ),
        ];
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(top: 8),
                      child: Semantics(
                        header: true,
                        child: Text(
                          course == null
                              ? l10n.explainedIn
                              : l10n.explainSheetTitle(
                                  courseTitle(l10n, state, widget.all, course),
                                ),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('explain-close'),
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (course != null)
                Text(l10n.explainNoLoss, style: muted)
              else ...<Widget>[
                Text(
                  l10n.explainFollow(
                    state.learningCodes.length - ownStay.length,
                  ),
                  style: muted,
                ),
                if (ownStay.isNotEmpty)
                  Text(
                    l10n.explainOwnStay(
                      <String>[
                        ownStay.take(3).join(l10n.commonListSeparator),
                        if (ownStay.length > 3) '+${ownStay.length - 3}',
                      ].join(' '),
                    ),
                    style: muted,
                  ),
              ],
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: chosen,
                onChanged: (value) {
                  if (value != null) _choose(value);
                },
                child: GroupedList(
                  children: course == null
                      ? _usualRows(l10n)
                      : _courseRows(l10n, course),
                ),
              ),
              if (course != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const ValueKey<String>('explain-every'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () =>
                          showUsualExplainSheet(context, all: widget.all),
                      icon: const Icon(Icons.school_outlined),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(child: Text(l10n.explainEvery)),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
