// The skills on a course card (owner, 2026-12-26: "Use different colours for
// each level, so the pills on the cards can inherit the colours", with an
// icon a level, and "Several scripts: each script should have their own read
// write"; the mockup `skills-practise`, design B, which parts level from
// practise), on the Languages card, the setup summary card and the cards
// they are set with.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/language_levels.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/core/languages/setup_draft.dart';
import 'package:fluenough/features/languages/course_pills.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/features/languages/skill_sliders.dart';
import 'package:fluenough/features/onboarding/onboarding_flow.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/script_name.dart';
import 'package:fluenough/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/picker.dart';

SpokenLanguage _language(String code) =>
    pickerSpokenList.firstWhere((l) => l.code == code);

/// Hindustani at every level: Understand "A little", Speak "New", Devanagari
/// read "Know it" and written "I get by", Perso-Arabic not practised.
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
  final context = tester.element(tile);
  final modes = ModeColors.of(context);
  final scheme = Theme.of(context).colorScheme;
  final devanagari = l10n.scriptNameOr('devanagari', 'Hindustani');
  final arabic = l10n.scriptNameOr('perso_arabic', 'Hindustani');
  const no = Colors.transparent;
  // Each pill's id, name, level icon, fill and what a screen reader hears.
  final off = l10n.skillNotPractised;
  final sep = l10n.commonListSeparator;
  final read = l10n.skillReadScriptIn(devanagari);
  final write = l10n.skillWriteScriptIn(devanagari);
  final readArabic = l10n.skillReadScriptIn(arabic);
  final writeArabic = l10n.skillWriteScriptIn(arabic);
  String at(String name, String level) => l10n.languagesSkillState(name, level);
  final pills = <(String, String, IconData?, Color, String)>[
    (
      'hear',
      l10n.skillUnderstand,
      Icons.keyboard_arrow_up,
      modes.levelLittle.container,
      at(l10n.skillUnderstand, l10n.levelLittle),
    ),
    (
      'speak',
      l10n.skillSpeak,
      Icons.school_outlined,
      modes.levelNew.container,
      at(l10n.skillSpeak, l10n.levelNew),
    ),
    // Read and Write say only whether lessons practise them.
    ('read:devanagari', read, null, no, '$read$sep$off'),
    ('write:devanagari', write, null, scheme.secondaryContainer, write),
    ('read:perso_arabic', readArabic, null, no, '$readArabic$sep$off'),
    ('write:perso_arabic', writeArabic, null, no, '$writeArabic$sep$off'),
    // A script's letters are as well known as the lesser of the two.
    (
      'letters:devanagari',
      l10n.coursePillLetters(devanagari),
      Icons.keyboard_double_arrow_up,
      modes.levelGetBy.container,
      at(l10n.coursePillLetters(devanagari), l10n.levelGetBy),
    ),
    (
      'letters:perso_arabic',
      l10n.coursePillLetters(arabic),
      Icons.school_outlined,
      modes.levelNew.container,
      at(l10n.coursePillLetters(arabic), l10n.levelNew),
    ),
  ];
  for (final (id, name, icon, fill, _) in pills) {
    final pill = _pill(tile, id);
    expect(pill, findsOneWidget, reason: id);
    Finder within(Finder finder) => find.descendant(of: pill, matching: finder);
    expect(within(find.text(name)), findsOneWidget, reason: id);
    expect(
      within(find.byType(Icon)),
      icon == null ? findsNothing : findsOneWidget,
      reason: id,
    );
    if (icon != null) {
      expect(within(find.byIcon(icon)), findsOneWidget, reason: id);
    }
    final box = tester.widget<DecoratedBox>(within(find.byType(DecoratedBox)));
    expect((box.decoration as BoxDecoration).color, fill, reason: id);
    // Each script's pill shows the script's letter.
    for (final script in <String>['devanagari', 'perso_arabic']) {
      expect(
        within(find.byKey(ValueKey<String>('script-mark-$script'))),
        id.endsWith(':$script') ? findsOneWidget : findsNothing,
        reason: id,
      );
    }
  }
  // A screen reader hears every pill, with its level where it has one.
  expect(
    tester.getSemantics(tile).label,
    contains(
      l10n.courseTileSkills(
        'Hindustani',
        <String>[for (final (_, _, _, _, said) in pills) said].join(sep),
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

  testWidgets('the Languages card has a pill for each skill practised or '
      'known, in its level\'s colour and icon', (tester) async {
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

  test('the app\'s own language has no Read or Write pill and is locked, '
      'and a skill neither practised nor known has none', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    const shape = <SkillKey>[
      SkillKey(SkillKind.hear),
      SkillKey(SkillKind.speak),
      SkillKey(SkillKind.read, 'latin'),
      SkillKey(SkillKind.write, 'latin'),
    ];
    Map<String, PillKind> pills({
      required LanguageStanding standing,
      Set<SkillKey> locked = const <SkillKey>{},
    }) => <String, PillKind>{
      for (final pill in coursePills(
        l10n,
        standing,
        shape,
        language: 'Spanish',
        locked: locked,
        untaught: locked,
      ))
        pill.id: pill.kind,
    };

    expect(
      pills(standing: LanguageStanding(), locked: shape.toSet()),
      <String, PillKind>{
        'hear': PillKind.locked,
        'speak': PillKind.locked,
        'letters:latin': PillKind.locked,
      },
    );
    expect(pills(standing: LanguageStanding()), <String, PillKind>{
      'read:latin': PillKind.off,
      'write:latin': PillKind.off,
      'letters:latin': PillKind.level,
    });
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
      // A screen reader tells the scripts' knobs apart.
      for (final (kind, name) in <(String, String)>[
        ('read', l10n.skillReadScriptIn(named)),
        ('write', l10n.skillWriteScriptIn(named)),
      ]) {
        final knob = find.byKey(ValueKey<String>('slider-$kind:$script'));
        expect(tester.getSemantics(knob).label, name);
      }
      // The letter shows which card is which.
      expect(
        find.descendant(
          of: find.byKey(ValueKey<String>('skill-card-read:$script')),
          matching: find.byKey(ValueKey<String>('script-mark-$script')),
        ),
        findsWidgets,
      );
    }

    final modes = ModeColors.of(tester.element(find.byType(SkillSliders)));
    final levels = <(IconData, ModeColor)>[
      (Icons.school_outlined, modes.levelNew),
      (Icons.keyboard_arrow_up, modes.levelLittle),
      (Icons.keyboard_double_arrow_up, modes.levelGetBy),
      (Icons.star, modes.levelKnow),
    ];
    // The Understand and Speak track, whose knobs stand on New and A little.
    Finder stop(int i) => find.byKey(ValueKey<String>('stop-hear-$i'));
    Color fill(int i) =>
        (tester.widget<Container>(stop(i)).decoration! as BoxDecoration).color!;
    for (final (at, (icon, colours)) in levels.indexed) {
      expect(
        find.descendant(of: stop(at), matching: find.byIcon(icon)),
        findsOneWidget,
      );
      // Full colour where a knob stands, soft elsewhere.
      final chosen = at <= 1;
      expect(
        fill(at),
        chosen ? colours.container : colours.container.withValues(alpha: 0.3),
        reason: 'stop $at',
      );
    }
    expect(tester.takeException(), isNull);
  });
}
