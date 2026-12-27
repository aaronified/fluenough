/// Setup's third question: the languages the learner knows
/// (wiki/Plan-Language-Selection.md, the mockup `language-selection`).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/language_skills.dart';
import '../../app/setup.dart';
import '../../core/languages/language_skills.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/deck_tile.dart';
import '../languages/explaining_sheets.dart';
import '../languages/known_languages_page.dart' show levelsSummary;
import '../languages/language_sheets.dart';
import '../languages/language_views.dart';
import '../languages/skill_sliders.dart';
import 'onboarding_step.dart';
import 'step_widgets.dart';

final OnboardingStep knownStep = OnboardingStep(
  id: SetupSteps.known,
  content: (context, at) => KnownContent(setup: at.setup, lead: at.lead),
);

/// A card for the app's language and each other one known, and a few to add.
class KnownContent extends StatelessWidget {
  const KnownContent({super.key, required this.setup, this.lead});

  final SetupAnswers setup;
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final views = <String, LanguageView>{
      for (final view in languageViews(state, setup.all)) view.code: view,
    };
    String own(String code) => explainerName(state, setup.all, code);
    void add(String code) {
      state.haptics.select();
      setup.addKnown(code);
    }

    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      children: <Widget>[
        ?lead,
        StepHeading(l10n.setupKnown, voice: appVoice(state, setup)),
        StepNote(l10n.setupKnownSub),
        for (final code in setup.knownCodes)
          if (views[code] case final view?)
            if (code == setup.appLanguageCode)
              _AppCard(
                key: ValueKey<String>('setup-known-$code'),
                view: view,
                name: own(code),
              )
            else
              _KnownCard(
                key: ValueKey<String>('setup-known-$code'),
                setup: setup,
                view: view,
                name: own(code),
              ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 4),
          child: Semantics(
            header: true,
            child: Text(l10n.setupOthers, style: theme.textTheme.titleMedium),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final code in setup.suggestions.take(4))
                ActionChip(
                  key: ValueKey<String>('setup-add-$code'),
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(own(code)),
                  onPressed: () => add(code),
                ),
              ActionChip(
                key: const ValueKey<String>('setup-another'),
                avatar: const Icon(Icons.search, size: 18),
                label: Text(l10n.setupAnother),
                onPressed: () => unawaited(
                  showAddKnownSheet(
                    context,
                    setup.all,
                    onPick: (view) => add(view.code),
                    listed: setup.knownCodes.toSet(),
                    learning: setup.learningCodes,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The app's own language: known, so there is nothing to say of it here.
class _AppCard extends StatelessWidget {
  const _AppCard({super.key, required this.view, required this.name});

  final LanguageView view;

  /// The language's own name.
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: AppCards.shape(scheme),
        child: MergeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 16, 10),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: DeckGlyph(glyph: view.glyph, size: 36, muted: true),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(l10n.setupAppKnown, style: muted),
                      Text(l10n.setupAppLanguageNote, style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.lock,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: l10n.skillLockedState,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One language known: what is said of it, and, open, its skill cards.
class _KnownCard extends StatelessWidget {
  const _KnownCard({
    super.key,
    required this.setup,
    required this.view,
    required this.name,
  });

  final SetupAnswers setup;
  final LanguageView view;

  /// The language's own name.
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final code = view.code;
    final language = view.language;
    final open = setup.openCard == code;
    final standing = setup.knownStanding(language);
    final shape = state.skillShape(language);
    final facts = SkillFacts.of(state, language, app: setup.appLanguageCode);
    final summary = levelsSummary(l10n, setup.shownKnown(language));
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );

    void move(SkillKey key, int stop) {
      if (facts.locked.contains(key)) return;
      final next = standing.withLevel(key, stop, shape: shape);
      final moved = next.changedFrom(standing);
      if (moved.isEmpty) return;
      state.haptics.select();
      announceLinked(
        context,
        <SkillKey>[
          for (final k in moved)
            if (k != key) k,
        ],
        standing: next,
        shape: shape,
        course: false,
        language: view.nameIn(l10n),
        notation: language.isNotation,
      );
      setup.setKnown(code, next);
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: open
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.group),
                side: BorderSide(color: scheme.primary, width: 2),
              )
            : AppCards.shape(scheme),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    button: true,
                    expanded: open,
                    // hint-ok: shows text
                    child: InkWell(
                      key: ValueKey<String>('setup-known-head-$code'),
                      onTap: () {
                        state.haptics.tap();
                        setup.openKnown(open ? null : code);
                      },
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          10,
                          4,
                          10,
                        ),
                        child: Row(
                          children: <Widget>[
                            ExcludeSemantics(
                              child: DeckGlyph(glyph: view.glyph, size: 36),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  if (!open) Text(summary, style: muted),
                                ],
                              ),
                            ),
                            Icon(
                              open ? Icons.expand_less : Icons.expand_more,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: ValueKey<String>('setup-forget-$code'),
                  tooltip: '${l10n.forgetRow}: $name',
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    state.haptics.tap();
                    setup.removeKnown(code);
                  },
                ),
              ],
            ),
            if (open && setup.warnCard) StepWarning(l10n.setupNeedLevel(name)),
            if (open)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SkillSliders(
                      standing: standing,
                      shape: shape,
                      course: false,
                      language: view.nameIn(l10n),
                      notation: language.isNotation,
                      facts: facts,
                      onSet: move,
                    ),
                    if (setup.teaching.contains(code))
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          6,
                          0,
                          6,
                          8,
                        ),
                        child: Text(l10n.levelReadHint, style: muted),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
