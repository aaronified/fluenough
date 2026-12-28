/// What to learn (wiki/Plan-Onboarding.md, section 5; the mockup
/// `onboarding`): the finder, and under each course picked what it is
/// explained in and the scripts the learner may read already.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/setup.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../languages/explaining_sheets.dart';
import '../languages/language_names.dart';
import '../languages/language_page.dart' show askScript;
import '../languages/language_pick_list.dart';
import '../languages/language_views.dart';
import '../languages/read_ask_box.dart';
import 'onboarding_step.dart';
import 'setup_sheets.dart';
import 'step_widgets.dart';

final OnboardingStep learnStep = OnboardingStep(
  id: SetupSteps.learn,
  content: (context, at) => LearnContent(setup: at.setup, lead: at.lead),
);

/// The finder, what is picked above it, and, under a course picked, the
/// question about a language it is explained in that was never asked about.
class LearnContent extends StatelessWidget {
  const LearnContent({super.key, required this.setup, this.lead});

  final SetupAnswers setup;
  final Widget? lead;

  Future<void> _pick(BuildContext context, LanguageView view) async {
    final state = AppScope.read(context);
    final code = view.code;
    if (setup.draft.learn.contains(code)) {
      state.haptics.tap();
      setup.unlearn(code);
      return;
    }
    Set<String>? scripts;
    // Kana and Han are written together; other scripts are a choice, unless
    // what was practised before comes back.
    if (view.language.scripts.length > 1 &&
        code != 'ja' &&
        state.settings.stoppedSkillsOf(code).isEmpty) {
      scripts = await askScript(
        context,
        view.language,
        view.nameIn(AppLocalizations.of(context)!),
      );
      if (scripts == null) return;
    }
    state.haptics.confirm();
    setup.learn(code, scripts: scripts);
  }

  Widget? _below(BuildContext context, AppState state, LanguageView view) {
    final code = view.code;
    if (!setup.draft.learn.contains(code)) return null;
    String name(String of) => explainerName(state, setup.all, of);
    if (setup.openQuestion == code) {
      return ReadAskBox(
        key: ValueKey<String>('ask-box-$code'),
        codes: setup.unasked(code),
        name: name,
        onAnswer: (codes, level) {
          state.haptics.select();
          setup.answer(codes, level);
        },
      );
    }
    final made = setup.made[code] ?? const <String>[];
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final use = setup.explaining(code, made);
    final why = use == null
        ? ''
        : explainWhyLine(l10n, state, setup.all, code, use, reading: setup);
    final chips = _scriptChips(context, state, view);
    if (why.isEmpty && made.length < 2 && chips.isEmpty) return null;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(64, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (why.isNotEmpty)
            Text(
              why,
              key: ValueKey<String>('why-$code'),
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (made.length > 1)
            TextButton(
              key: ValueKey<String>('setup-change-$code'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                alignment: AlignmentDirectional.centerStart,
              ),
              onPressed: () {
                state.haptics.tap();
                unawaited(showSetupExplainSheet(context, setup, view));
              },
              child: Text(
                l10n.setupChangeExplained,
                semanticsLabel:
                    '${l10n.setupChangeExplained}: ${view.nameIn(l10n)}',
              ),
            ),
          if (chips.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 4),
              child: Wrap(spacing: 8, runSpacing: 4, children: chips),
            ),
        ],
      ),
    );
  }

  /// A chip for each script of a course picked that is neither Latin nor the
  /// app's own: one who reads and writes it says so, and is not taught its
  /// letters. Japanese kanji stay in the lessons.
  List<Widget> _scriptChips(
    BuildContext context,
    AppState state,
    LanguageView view,
  ) {
    final code = view.code;
    // Every course of a first run is a new one, one an earlier Start wrote
    // too.
    if ((setup.redo && setup.before.learn.contains(code)) ||
        view.language.isNotation) {
      return const <Widget>[];
    }
    final l10n = AppLocalizations.of(context)!;
    final standing = setup.courseStanding(view.language);
    final own = scriptOfApp(setup.appLanguageCode);
    bool known(String script) =>
        const <SkillKind>[SkillKind.read, SkillKind.write].every(
          (kind) => standing.levels[SkillKey(kind, script)] == SkillLevel.well,
        );
    final scripts = <String>{for (final key in standing.practised) ?key.script};
    return <Widget>[
      for (final script in scripts)
        if (script != latinScript &&
            script != own &&
            !(code == 'ja' && script == 'han') &&
            (setup.ticked(code, script) ||
                setup.markedByStart(code, script) ||
                !known(script)))
          FilterChip(
            key: ValueKey<String>('setup-read-script-$code-$script'),
            avatar: setup.ticked(code, script) ? null : const Icon(Icons.add),
            label: Text(
              l10n.setupReadScript(
                l10n.scriptNameOr(script, view.nameIn(l10n)),
              ),
              maxLines: 3,
              softWrap: true,
            ),
            selected: setup.ticked(code, script),
            onSelected: (_) {
              state.haptics.select();
              setup.tickScript(code, script);
            },
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final views = languageViews(state, setup.all);
    final byCode = <String, LanguageView>{
      for (final view in views) view.code: view,
    };
    final heading = <Widget>[
      ?lead,
      StepHeading(l10n.setupLearn, voice: appVoice(state, setup)),
    ];
    if (setup.needsListing) {
      return ListView(
        children: <Widget>[
          ...heading,
          ListingWait(setup: setup),
        ],
      );
    }
    final chips = <Widget>[
      for (final code in setup.draft.learn)
        if (byCode[code] case final view?)
          InputChip(
            key: ValueKey<String>('setup-learning-$code'),
            label: Text(
              ownTitle(
                l10n,
                view.language,
                setup.courseStanding(view.language).practised,
              ),
            ),
            deleteButtonTooltipMessage:
                '${l10n.stopLearning}: ${view.nameIn(l10n)}',
            onDeleted: () {
              state.haptics.tap();
              setup.unlearn(code);
            },
          ),
    ];
    return LanguagePickList(
      key: const ValueKey<String>('setup-finder'),
      views: views,
      reading: setup,
      header: <Widget>[
        ...heading,
        if (chips.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: Wrap(spacing: 8, runSpacing: 4, children: chips),
          ),
      ],
      isAdded: (view) => setup.draft.learn.contains(view.code),
      keep: setup.openQuestion,
      onPick: (view) => _pick(context, view),
      below: (view) => _below(context, state, view),
    );
  }
}
