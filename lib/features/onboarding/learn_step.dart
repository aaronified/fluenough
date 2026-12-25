/// Setup's fourth question: what to learn (wiki/Plan-Language-Selection.md,
/// the mockup `language-selection`).
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/setup.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';
import '../languages/explaining_sheets.dart';
import '../languages/language_names.dart';
import '../languages/language_page.dart' show askScript;
import '../languages/language_pick_list.dart';
import '../languages/language_views.dart';
import '../languages/read_ask_box.dart';
import 'onboarding_step.dart';
import 'step_widgets.dart';

final OnboardingStep learnStep = OnboardingStep(
  id: SetupSteps.learn,
  content: (context, at) => LearnContent(setup: at.setup, lead: at.lead),
);

/// The finder, what is picked above it, and the question about a language a
/// course is explained in that was never asked about.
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
    final use = setup.explaining(code, setup.made[code] ?? const <String>[]);
    if (use == null) return null;
    final why = explainWhyLine(
      AppLocalizations.of(context)!,
      state,
      setup.all,
      code,
      use,
      reading: setup,
    );
    if (why.isEmpty) return null;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(64, 0, 16, 12),
      child: Text(
        why,
        key: ValueKey<String>('why-$code'),
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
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
