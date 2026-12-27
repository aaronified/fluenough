/// Setup's last step: every answer, and, gone through again, what differs
/// from what is saved (wiki/Plan-Language-Selection.md, the mockup
/// `language-selection`).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/language_skills.dart';
import '../../app/setup.dart';
import '../../core/languages/explaining.dart';
import '../../core/languages/language_levels.dart';
import '../../core/languages/language_skills.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/app_language_picker.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/header_card.dart';
import '../../ui/widgets/snack.dart';
import '../downloads/download_text.dart';
import '../languages/course_pills.dart';
import '../languages/explaining_sheets.dart';
import '../languages/known_languages_page.dart' show levelsSummary;
import '../languages/language_names.dart';
import '../languages/language_views.dart';
import '../languages/skill_sliders.dart';
import '../settings/daily_minutes.dart';
import 'onboarding_step.dart';
import 'step_widgets.dart';

final OnboardingStep summaryStep = OnboardingStep(
  id: SetupSteps.check,
  content: (context, at) =>
      SummaryContent(setup: at.setup, jump: at.jump, lead: at.lead),
);

class SummaryContent extends StatelessWidget {
  const SummaryContent({
    super.key,
    required this.setup,
    required this.jump,
    this.lead,
  });

  final SetupAnswers setup;
  final ValueChanged<String> jump;
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final redo = setup.redo;
    final views = <String, LanguageView>{
      for (final view in languageViews(state, setup.all)) view.code: view,
    };
    String own(String code) => explainerName(state, setup.all, code);
    // The app's language by the name step 1 and Languages give it.
    String appName(String code) => AppLanguagePicker.ownName(Locale(code));
    void go(String step) {
      state.haptics.tap();
      jump(step);
    }

    final app = setup.appLanguageCode;
    final usual = setup.usualExplaining;
    final bytes = _bytes(state, views);
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      children: <Widget>[
        ?lead,
        StepHeading(l10n.setupCheck, voice: appVoice(state, setup)),
        if (redo && !setup.changed) StepNote(l10n.setupNothingChanged),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: GroupedList(
            children: <Widget>[
              _EditRow(
                key: const ValueKey<String>('setup-edit-app'),
                label: l10n.settingsAppLanguage,
                onTap: () => go(SetupSteps.app),
                children: <Widget>[
                  Text(appName(app)),
                  if (redo && setup.appChanged)
                    _Mark(
                      l10n.setupChanged,
                      was: setup.before.app == null
                          ? null
                          : appName(setup.before.app!),
                    ),
                ],
              ),
              _EditRow(
                key: const ValueKey<String>('setup-edit-explain'),
                label: l10n.explainedIn,
                onTap: () => go(SetupSteps.explain),
                children: <Widget>[
                  Text(own(usual)),
                  if (redo && setup.explainChanged)
                    _Mark(
                      l10n.setupChanged,
                      was: own(setup.before.explain ?? app),
                    ),
                ],
              ),
              _EditRow(
                key: const ValueKey<String>('setup-edit-known'),
                label: l10n.knownTitle,
                onTap: () => go(SetupSteps.known),
                children: _known(context, l10n, views, own),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 8),
          child: Semantics(
            header: true,
            child: Text(
              l10n.languagesLearningHeading,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        for (final code in setup.draft.learn)
          if (views[code] case final view?)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: _CourseCard(
                setup: setup,
                view: view,
                onTap: () => go(SetupSteps.learn),
              ),
            ),
        if (redo)
          for (final code in setup.dropped)
            if (views[code] case final view?)
              _Dropped(setup: setup, view: view),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: GroupedList(
            children: <Widget>[
              GroupedTile(
                key: const ValueKey<String>('setup-add-course'),
                leading: const Icon(Icons.add),
                title: l10n.languagesAdd,
                onTap: () => go(SetupSteps.learn),
              ),
            ],
          ),
        ),
        if (bytes > 0)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 0),
            child: Row(
              children: <Widget>[
                const Icon(Icons.download, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.setupSize(formatSize(l10n, bytes)))),
              ],
            ),
          ),
        if (usual != englishCode) StepNote(l10n.setupAlsoLater),
        if (!redo) StepNote(l10n.setupCheckSub),
      ],
    );
  }

  /// The languages known, a line each.
  List<Widget> _known(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, LanguageView> views,
    String Function(String) own,
  ) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final redo = setup.redo;
    // As in the mockup, one said to be read not at all is not listed.
    final said = <String>[
      for (final code in setup.knownCodes)
        if (code == setup.appLanguageCode ||
            (setup.draft.known[code]?.values.any(
                  (level) => level > SkillLevel.notYet,
                ) ??
                false))
          code,
    ];
    return <Widget>[
      for (final code in said)
        if (views[code] case final view?) ...<Widget>[
          Text(own(code)),
          Text(switch (levelsSummary(l10n, setup.shownKnown(view.language))) {
            '' => l10n.settingsAppLanguage,
            final summary => summary,
          }, style: muted),
          if (redo && setup.knownAdded(code) && setup.before.app != null)
            _Mark(l10n.setupNew),
          if (redo && setup.knownLevelsChanged(code))
            _Mark(
              l10n.setupChanged,
              was: levelsSummary(l10n, setup.standingBefore(view.language)),
            ),
        ],
      if (redo)
        for (final code in setup.before.known.keys)
          if (!setup.draft.known.containsKey(code) &&
              !setup.draft.learn.contains(code) &&
              views[code] != null)
            Text(
              own(code),
              style: const TextStyle(decoration: TextDecoration.lineThrough),
            ),
    ];
  }

  /// What the courses answered will download.
  int _bytes(AppState state, Map<String, LanguageView> views) {
    final downloads = state.deckDownloads;
    if (downloads == null) return 0;
    var sum = 0;
    for (final code in setup.draft.learn) {
      final use = setup.explaining(code, setup.made[code] ?? const <String>[]);
      final changed = setup.redo && setup.explainedBefore(code) != null;
      if (changed && use != null) {
        sum += downloads
            .missingIn(code, state.courseChain(code, use))
            .fold(0, (total, file) => total + file.size);
      } else if (!downloads.hasDecks(code)) {
        final size = views[code]?.course?.size ?? 0;
        if (size > 0) sum += size + downloads.fontBytesToFetch(code);
      }
    }
    return sum;
  }
}

/// One answer, with what was changed, and a tap back to its step.
class _EditRow extends StatelessWidget {
  const _EditRow({
    super.key,
    required this.label,
    required this.children,
    required this.onTap,
  });

  final String label;
  final List<Widget> children;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        // hint-ok: shows text
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: GroupedTile.defaultPadding,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      DefaultTextStyle.merge(
                        style: theme.textTheme.bodyLarge,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: children,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Changed", "New", and what it was.
class _Mark extends StatelessWidget {
  const _Mark(this.label, {this.was});

  final String label;
  final String? was;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 2, bottom: 2),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 8,
              vertical: 1,
            ),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelMedium!.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
          if (was case final old? when old.isNotEmpty)
            Text(
              l10n.setupWas(old),
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// One course chosen: what explains it, its minutes a day and its skills.
class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.setup,
    required this.view,
    required this.onTap,
  });

  final SetupAnswers setup;
  final LanguageView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final code = view.code;
    final language = view.language;
    final standing = setup.courseStanding(language);
    final made = setup.made[code] ?? const <String>[];
    final use = setup.explaining(code, made);
    final own = ownTitle(l10n, language, standing.practised);
    final others = otherNames(l10n, language, own, use);
    final course = view.nameIn(l10n);
    final explainer = use == null ? '—' : explainerName(state, setup.all, use);
    final minutes = l10n.minutesValue(setup.minutesOf(code));
    List<String> practisedNames(LanguageStanding standing) => <String>[
      for (final kind in skillOrder)
        if (standing.practised.any((key) => key.kind == kind))
          shortSkillName(l10n, kind),
    ];
    final pills = coursePills(
      l10n,
      standing,
      state.skillShape(language),
      language: course,
      locked: setup.lockedKeys(language),
      untaught: state.untaughtKeys(language, app: setup.appLanguageCode),
    );
    final was = setup.explainedBefore(code);
    void felt(Future<void> Function() open) {
      state.haptics.tap();
      unawaited(open());
    }

    return HeaderCard(
      badge: DeckGlyph(
        glyph: view.glyph,
        language: state.languages.where((l) => l.code == code).firstOrNull,
        size: CardBadge.size,
        filled: true,
      ),
      bandKey: ValueKey<String>('setup-course-$code'),
      title: Text(own),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (others.isNotEmpty) Text(others.join(' · ')),
          if (setup.redo && setup.courseAdded(code)) _Mark(l10n.setupNew),
          if (setup.redo && was != null)
            _Mark(l10n.setupChanged, was: explainerName(state, setup.all, was)),
          if (setup.redo && setup.skillsChanged(code))
            _Mark(
              l10n.setupChanged,
              was: practisedNames(state.standingOf(language))
                  .join(l10n.commonListSeparator),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      child: CardTiles(
        tiles: <CardTile>[
          CardTile(
            key: ValueKey<String>('setup-explained-$code'),
            icon: Icons.school_outlined,
            label: l10n.tileExplained,
            value: Text(explainer),
            semanticsLabel: l10n.courseTileExplained(course, explainer),
            onTap: use == null
                ? null
                : () => felt(() => _explainSheet(context)),
          ),
          CardTile(
            key: ValueKey<String>('setup-minutes-$code'),
            icon: Icons.timer_outlined,
            label: l10n.minutesTitle,
            value: Text(minutes),
            semanticsLabel: l10n.courseTileMinutes(course, minutes),
            onTap: () => felt(
              () => _sheet(
                context,
                l10n.minutesSheetTitle(course),
                (context) => DailyMinutes(
                  language: code,
                  minutes: setup.minutesOf(code),
                  onChanged: (value) => setup.setMinutes(code, value),
                ),
              ),
            ),
          ),
          CardTile(
            key: ValueKey<String>('setup-skills-$code'),
            icon: Icons.tune,
            label: l10n.topicSkills,
            value: CoursePills(pills, language: course),
            semanticsLabel: l10n.courseTileSkills(
              course,
              coursePillsSaid(l10n, pills),
            ),
            wide: true,
            onTap: () => felt(
              () => _sheet(
                context,
                course,
                (context) => _Skills(setup: setup, view: view),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _explainSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final code = view.code;
    final title = l10n.explainSheetTitle(
      languageTitle(
        l10n,
        view.language,
        setup.courseStanding(view.language),
        view.nameIn(l10n),
      ),
    );
    return _sheet(context, title, (context) {
      final state = AppScope.of(context);
      final made = setup.made[code] ?? const <String>[];
      final own = setup.draft.natives[code];
      final usual = setup.usualExplaining;
      final follows = made.contains(usual);
      final chosen = own ?? (follows ? '' : setup.explaining(code, made));
      void choose(String value) {
        state.haptics.select();
        setup.chooseCourseNative(code, value.isEmpty ? null : value);
        Navigator.of(context).pop();
      }

      Widget row(String value, String name, [String? subtitle]) => GroupedTile(
        key: ValueKey<String>('setup-explain-in-$value'),
        title: name,
        subtitle: subtitle,
        onTap: () => choose(value),
        leading: Radio<String>(
          value: value,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: const VisualDensity(
            horizontal: VisualDensity.minimumDensity,
            vertical: VisualDensity.minimumDensity,
          ),
        ),
      );
      return RadioGroup<String>(
        groupValue: chosen,
        onChanged: (value) {
          if (value != null) choose(value);
        },
        child: GroupedList(
          children: <Widget>[
            if (follows) row('', explainerName(state, setup.all, usual)),
            for (final native in made)
              if (!follows || native != usual)
                row(
                  native,
                  explainerName(state, setup.all, native),
                  _readNote(l10n, native),
                ),
          ],
        ),
      );
    });
  }

  String? _readNote(AppLocalizations l10n, String code) {
    if (code == setup.appLanguageCode) return null;
    return switch (setup.readLevelOf(code)) {
      ReadLevel.little => l10n.levelReadLittle,
      ReadLevel.notYet => l10n.levelReadNot,
      _ => null,
    };
  }

  /// A sheet with [title] and a Close button, redrawn as the answers change.
  Future<void> _sheet(BuildContext context, String title, WidgetBuilder body) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => ListenableBuilder(
          listenable: setup,
          builder: (context, _) {
            final l10n = AppLocalizations.of(context)!;
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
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
                                title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey<String>('sheet-close'),
                          tooltip: l10n.commonClose,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Builder(builder: body),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

/// A course's skill cards, held in the answers.
class _Skills extends StatelessWidget {
  const _Skills({required this.setup, required this.view});

  final SetupAnswers setup;
  final LanguageView view;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // "Turn on" changes Settings, not the answers.
    return ListenableBuilder(
      listenable: state.settings,
      builder: (context, _) => _cards(context),
    );
  }

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final language = view.language;
    final shape = state.skillShape(language);
    final standing = setup.courseStanding(language);
    final facts = SkillFacts.of(state, language, app: setup.appLanguageCode);

    void move(SkillKey key, int stop) {
      if (facts.locked.contains(key)) return;
      final result = standing.moved(key, stop, shape: shape);
      final next = result.standing;
      final moved = next.changedFrom(standing);
      if (moved.isEmpty) return;
      result.keptOn ? state.haptics.error() : state.haptics.select();
      announceLinked(
        context,
        <SkillKey>[
          for (final k in moved)
            if (k != key) k,
        ],
        standing: next,
        shape: shape,
        course: true,
        language: view.nameIn(l10n),
        notation: language.isNotation,
      );
      // "Know it" left the only skill of lessons in them.
      if (result.keptOn) showAppSnackBar(context, l10n.skillsKeptOn);
      setup.setCourseSkills(view.code, next);
    }

    void flip(SkillKey key) {
      final result = standing.flipped(key, held: facts.held);
      if (result.refused) {
        state.haptics.error();
        showAppSnackBar(context, l10n.skillsNeedOne);
        return;
      }
      state.haptics.toggle(result.standing.practises(key));
      setup.setCourseSkills(view.code, result.standing);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: <Widget>[
        Text(
          l10n.skillsIntro,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SkillSliders(
          standing: standing,
          shape: shape,
          course: true,
          language: view.nameIn(l10n),
          notation: language.isNotation,
          facts: facts,
          onSet: move,
          onFlip: flip,
        ),
      ],
    );
  }
}

/// A course taken off, with what that does and the way back.
class _Dropped extends StatelessWidget {
  const _Dropped({required this.setup, required this.view});

  final SetupAnswers setup;
  final LanguageView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            view.titleIn(l10n),
            style: theme.textTheme.titleMedium!.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Text(l10n.setupStopped, style: muted),
          ActionChip(
            key: ValueKey<String>('setup-put-back-${view.code}'),
            label: Text(l10n.setupPutBack),
            onPressed: () {
              state.haptics.tap();
              setup.putBack(view.code);
            },
          ),
        ],
      ),
    );
  }
}
