// The skills on a course card (owner, 2026-12-26: "Use different colours for
// each level, so the pills on the cards can inherit the colours and be
// somewhat understandable (add icons for proficiency as well, like pill will
// not be present if skipped, academic hat for new, single up chevron for
// little, double for get by, and a star for know)", then "Several scripts:
// each script should have their own read write"), on the Languages card, the
// setup summary card and the sliders they are set with.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/features/languages/skill_sliders.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/ui/script_name.dart';
import 'package:fluenough/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/picker.dart';

SpokenLanguage _language(String code) =>
    pickerSpokenList.firstWhere((l) => l.code == code);

/// Hindustani at every level: Understand "A little", Speak "New", Devanagari
/// read "Know it" and written "I get by", Perso-Arabic skipped.
const Map<String, int> _levels = <String, int>{
  'hear': SkillLevel.little,
  'speak': SkillLevel.notYet,
  'read:devanagari': SkillLevel.well,
  'write:devanagari': SkillLevel.getBy,
};
const List<String> _practised = <String>['hear', 'speak', 'write:devanagari'];

LanguageStanding _standing() => LanguageStanding(
  levels: <SkillKey, int>{
    for (final MapEntry(:key, :value) in _levels.entries)
      SkillKey.parse(key)!: value,
  },
  practised: <SkillKey>{for (final id in _practised) SkillKey.parse(id)!},
);

Finder _pill(Finder tile, String id) => find.descendant(
  of: tile,
  matching: find.byKey(ValueKey<String>('course-pill-$id')),
);

/// What the tile under [key] shows and says of [_standing].
void _expectPills(WidgetTester tester, String key) {
  final tile = find.byKey(ValueKey<String>(key));
  final l10n = l10nOf(tester);
  final modes = ModeColors.of(tester.element(tile));
  final devanagari = l10n.scriptNameOr('devanagari', 'Hindustani');
  final pills = <(String, String, IconData, ModeColor, String)>[
    (
      'hear',
      l10n.skillUnderstand,
      Icons.keyboard_arrow_up,
      modes.levelLittle,
      l10n.levelLittle,
    ),
    (
      'speak',
      l10n.skillSpeak,
      Icons.school_outlined,
      modes.levelNew,
      l10n.levelNew,
    ),
    (
      'read:devanagari',
      l10n.skillReadScriptIn(devanagari),
      Icons.star,
      modes.levelKnow,
      l10n.levelKnowIt,
    ),
    (
      'write:devanagari',
      l10n.skillWriteScriptIn(devanagari),
      Icons.keyboard_double_arrow_up,
      modes.levelGetBy,
      l10n.levelGetBy,
    ),
  ];
  for (final (id, name, icon, colours, _) in pills) {
    final pill = _pill(tile, id);
    expect(pill, findsOneWidget, reason: id);
    expect(
      find.descendant(of: pill, matching: find.text(name)),
      findsOneWidget,
      reason: id,
    );
    expect(
      find.descendant(of: pill, matching: find.byIcon(icon)),
      findsOneWidget,
      reason: id,
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: pill, matching: find.byType(DecoratedBox)),
    );
    expect(
      (box.decoration as BoxDecoration).color,
      colours.container,
      reason: id,
    );
    // Each script's skill shows the script's letter.
    expect(
      find.descendant(
        of: pill,
        matching: find.byKey(const ValueKey<String>('script-mark-devanagari')),
      ),
      id.endsWith(':devanagari') ? findsOneWidget : findsNothing,
      reason: id,
    );
  }
  // A skipped skill has no pill.
  expect(_pill(tile, 'read:perso_arabic'), findsNothing);
  expect(_pill(tile, 'write:perso_arabic'), findsNothing);
  // A screen reader hears every pill with its level, and no letter.
  expect(
    tester.getSemantics(tile).label,
    contains(
      l10n.courseTileSkills(
        'Hindustani',
        <String>[
          for (final (_, name, _, _, level) in pills)
            l10n.languagesSkillState(name, level),
        ].join(l10n.commonListSeparator),
      ),
    ),
  );
}

Future<void> _pumpSummary(
  WidgetTester tester, {
  required Map<String, int> levels,
  required List<String> practised,
}) async {
  usePhone(tester, textScale: 1.4);
  await pumpScreen(
    tester,
    OnboardingFlow(
      startAt: SetupSteps.check,
      choices: pickerSpokenList,
      draft: SetupDraft()
        ..app = 'en'
        ..settledApp = 'en'
        ..known['en'] = <String, int>{'speak': 2, 'hear': 2, 'read:latin': 2}
        ..learn.add('hi')
        ..skills['hi'] = (
          levels: levels,
          practised: practised,
          auto: const <String>[],
        ),
    ),
  );
  await scrollListTo(
    tester,
    find.byKey(const ValueKey<String>('setup-skills-hi')),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the Languages card has a pill for each skill not skipped, in '
      'its level\'s colour and icon', (tester) async {
    usePhone(tester, textScale: 1.4);
    final state = AppState.test(
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningLanguages: const <String>['hi'],
        learningChosen: true,
      ),
    );
    await state.load();
    state.applyStanding(_language('hi'), _standing());
    await pumpScreen(
      tester,
      LanguagesPage(spokenList: pickerSpokenList),
      state: state,
    );
    await scrollListTo(
      tester,
      find.byKey(const ValueKey<String>('tile-skills-hi')),
    );
    _expectPills(tester, 'tile-skills-hi');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the setup summary card has the same pills', (tester) async {
    await _pumpSummary(tester, levels: _levels, practised: _practised);
    _expectPills(tester, 'setup-skills-hi');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a course with every skill skipped says None', (tester) async {
    await _pumpSummary(
      tester,
      levels: const <String, int>{},
      practised: const <String>[],
    );
    final tile = find.byKey(const ValueKey<String>('setup-skills-hi'));
    expect(
      find.descendant(of: tile, matching: find.text(l10nOf(tester).skillsNone)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('each script has sliders of its own, and each level its colour '
      'and icon on them', (tester) async {
    usePhone(tester, textScale: 1.4);
    final state = AppState.test();
    await state.load();
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: SkillSliders(
            standing: _standing(),
            shape: state.skillShape(_language('hi')),
            course: true,
            language: 'Hindustani',
            onSet: (_, _) {},
          ),
        ),
      ),
      state: state,
    );
    final l10n = l10nOf(tester);
    for (final script in <String>['devanagari', 'perso_arabic']) {
      final named = l10n.scriptNameOr(script, 'Hindustani');
      expect(find.text(l10n.skillReadScriptIn(named)), findsOneWidget);
      expect(find.text(l10n.skillWriteScriptIn(named)), findsOneWidget);
      expect(
        find.byKey(ValueKey<String>('slider-read:$script')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey<String>('slider-write:$script')),
        findsOneWidget,
      );
      // The letter beside both names.
      expect(
        find.byKey(ValueKey<String>('script-mark-$script')),
        findsNWidgets(2),
      );
    }

    final modes = ModeColors.of(tester.element(find.byType(SkillSliders)));
    final levels = <(IconData, ModeColor)>[
      (Icons.school_outlined, modes.levelNew),
      (Icons.keyboard_arrow_up, modes.levelLittle),
      (Icons.keyboard_double_arrow_up, modes.levelGetBy),
      (Icons.star, modes.levelKnow),
    ];
    // The key to the colours: what lessons practise, so not "Know it", which
    // is not learnt.
    final legend = find
        .ancestor(
          of: find.text(l10n.levelLegendOn),
          matching: find.byType(Wrap),
        )
        .first;
    expect(
      <Color>[
        for (final box in tester.widgetList<ColoredBox>(
          find.descendant(of: legend, matching: find.byType(ColoredBox)),
        ))
          box.color,
      ],
      <Color>[
        modes.levelNew.container,
        modes.levelLittle.container,
        modes.levelGetBy.container,
      ],
    );
    // The Understand and Speak track, whose knobs stand on New and A little.
    Finder stop(int i) => find.byKey(ValueKey<String>('stop-hear-$i'));
    Color fill(int i) =>
        (tester.widget<Container>(stop(i)).decoration! as BoxDecoration).color!;
    expect(
      find.descendant(of: stop(skipStop), matching: find.byType(Icon)),
      findsNothing,
    );
    for (final (i, (icon, colours)) in levels.indexed) {
      final at = i + 1;
      expect(
        find.descendant(of: stop(at), matching: find.byIcon(icon)),
        findsOneWidget,
      );
      // Full colour where a knob stands, soft elsewhere.
      final chosen = at <= 2;
      expect(
        fill(at),
        chosen ? colours.container : colours.container.withValues(alpha: 0.3),
        reason: 'stop $at',
      );
    }
    expect(tester.takeException(), isNull);
  });
}
