/// Setup's second question: what lessons are explained in
/// (wiki/Plan-Language-Selection.md, ADR-0064).
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/setup.dart';
import '../../core/languages/explaining.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/grouped_list.dart';
import '../languages/explaining_sheets.dart';
import '../languages/skill_sliders.dart' show levelName;
import 'onboarding_step.dart';
import 'step_widgets.dart';

final OnboardingStep explainStep = OnboardingStep(
  id: SetupSteps.explain,
  content: (context, at) => ExplainContent(setup: at.setup, lead: at.lead),
);

/// "Should lessons be explained in Hindi too?" where courses are made in the
/// app's language, else which of the languages that explain are read.
class ExplainContent extends StatelessWidget {
  const ExplainContent({super.key, required this.setup, this.lead});

  final SetupAnswers setup;
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final app = setup.appLanguageCode;
    String name(String code) => explainerName(state, setup.all, code);
    if (setup.needsListing) {
      return ListView(
        children: <Widget>[
          ?lead,
          ListingWait(setup: setup),
        ],
      );
    }
    final count = setup.courseCount(app);
    final total = setup.made.keys.where((c) => c != app).length;
    final answer = setup.draft.answer;
    final can = setup.canExplain;
    final cards = <Widget>[
      for (final code in setup.teaching)
        if (code != app) _ReadCard(setup: setup, code: code, name: name(code)),
    ];
    final which = <Widget>[
      if (can.isNotEmpty)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
          child: RadioGroup<String>(
            groupValue: setup.draft.explain,
            onChanged: (value) {
              if (value != null) _felt(state, () => setup.chooseExplain(value));
            },
            child: GroupedList(
              header: l10n.setupWhichExplains,
              children: <Widget>[
                for (final code in can)
                  _radioRow(
                    value: code,
                    title: name(code),
                    subtitle: <String>[
                      l10n.setupSomeCourses(
                        setup.courseCount(code),
                        setup.made.keys.where((c) => c != code).length,
                      ),
                      if ((setup.readLevelOf(code) ?? ReadLevel.notYet) <
                          ReadLevel.getBy)
                        setup.readLevelOf(code) == ReadLevel.little
                            ? l10n.levelReadLittle
                            : l10n.levelReadNot,
                    ].join(' · '),
                    onTap: () => _felt(state, () => setup.chooseExplain(code)),
                  ),
              ],
            ),
          ),
        ),
    ];

    final List<Widget> body;
    if (count > 0) {
      body = <Widget>[
        StepHeading(
          l10n.setupExplain(name(app)),
          voice: appVoice(state, setup),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: RadioGroup<SetupAnswer>(
            groupValue: answer,
            onChanged: (value) {
              if (value == SetupAnswer.yes) _felt(state, setup.chooseYes);
              if (value == SetupAnswer.other) _felt(state, setup.chooseOther);
            },
            child: GroupedList(
              children: <Widget>[
                _answerRow(
                  value: SetupAnswer.yes,
                  title: l10n.setupYes(name(app)),
                  subtitle: count >= total
                      ? l10n.setupAllCourses(total)
                      : l10n.setupPartCourses(count, total, total - count),
                  onTap: () => _felt(state, setup.chooseYes),
                ),
                _answerRow(
                  value: SetupAnswer.other,
                  title: l10n.setupOther,
                  onTap: () => _felt(state, setup.chooseOther),
                ),
              ],
            ),
          ),
        ),
        if (answer == SetupAnswer.other) ...<Widget>[
          const SizedBox(height: 8),
          ...cards,
          ...which,
        ],
      ];
    } else {
      final none = answer == SetupAnswer.none;
      body = <Widget>[
        StepHeading(
          l10n.setupNoCourses(name(app)),
          voice: appVoice(state, setup),
        ),
        StepNote(l10n.setupPickRead),
        ...cards,
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: RadioGroup<String>(
            groupValue: none ? 'none' : null,
            onChanged: (_) => _felt(state, setup.chooseNone),
            child: GroupedList(
              children: <Widget>[
                _radioRow(
                  value: 'none',
                  title: l10n.setupReadNone,
                  subtitle: l10n.setupNoneRead,
                  toggleable: true,
                  onTap: () => _felt(state, setup.chooseNone),
                ),
              ],
            ),
          ),
        ),
        ...which,
        if (can.isEmpty && !none && setup.teaching.every(setup.said))
          StepWarning(l10n.setupNoneRead),
      ];
    }
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      children: <Widget>[?lead, ...body, StepNote(l10n.setupExplainSub)],
    );
  }

  static void _felt(AppState state, VoidCallback answer) {
    state.haptics.select();
    answer();
  }

  static Widget _answerRow({
    required SetupAnswer value,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) => GroupedTile(
    key: ValueKey<String>('setup-explain-${value.name}'),
    title: title,
    subtitle: subtitle,
    onTap: onTap,
    leading: Radio<SetupAnswer>(
      value: value,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: const VisualDensity(
        horizontal: VisualDensity.minimumDensity,
        vertical: VisualDensity.minimumDensity,
      ),
    ),
  );

  static Widget _radioRow({
    required String value,
    required String title,
    String? subtitle,
    bool toggleable = false,
    required VoidCallback onTap,
  }) => GroupedTile(
    key: ValueKey<String>('setup-read-in-$value'),
    title: title,
    subtitle: subtitle,
    onTap: onTap,
    leading: Radio<String>(
      value: value,
      toggleable: toggleable,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: const VisualDensity(
        horizontal: VisualDensity.minimumDensity,
        vertical: VisualDensity.minimumDensity,
      ),
    ),
  );
}

/// A language that explains lessons, and how well it is read.
class _ReadCard extends StatelessWidget {
  const _ReadCard({
    required this.setup,
    required this.code,
    required this.name,
  });

  final SetupAnswers setup;
  final String code;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final read = setup.readLevelOf(code);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: AppCards.shape(scheme),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(name, style: theme.textTheme.titleMedium),
              Text(
                l10n.setupSomeCourses(
                  setup.courseCount(code),
                  setup.made.keys.where((c) => c != code).length,
                ),
                style: muted,
              ),
              const SizedBox(height: 8),
              Text(l10n.levelAskRead, style: theme.textTheme.bodyMedium),
              Semantics(
                container: true,
                label: '$name: ${l10n.levelAskRead}',
                explicitChildNodes: true,
                child: Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (var level = 0; level <= ReadLevel.well; level++)
                      ChoiceChip(
                        key: ValueKey<String>('setup-read-$code-$level'),
                        label: Text(levelName(l10n, level)),
                        selected: read == level,
                        onSelected: (_) {
                          state.haptics.select();
                          setup.sayRead(code, level);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
