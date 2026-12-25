// The IPA and English Braille on the Languages pages (owner, 2026-11-02: "This
// screen doesn't show ipa and braille, both of which are in my list"). They
// are notations taught like languages (ADR-0041, ADR-0043), listed at the end
// of assets/languages.yaml: the IPA is heard, spoken and read, never typed;
// English Braille is read and written, never spoken. Older lists that hold
// their codes read as skills with no migration.
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/features/languages/skill_widgets.dart';
import 'package:fluenough/features/onboarding/languages_step.dart';
import 'package:fluenough/features/onboarding/onboarding_step.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/picker.dart';

AppLocalizations l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

SpokenLanguage language(String code) =>
    pickerSpokenList.firstWhere((l) => l.code == code);

/// The older lists as the owner's profile holds them: Spanish, the IPA and
/// English Braille learned, nothing saved by the Languages page yet.
AppState learnsNotations() => AppState.test(
  settings: SettingsNotifier(
    spokenLanguages: const <String>['en'],
    learningLanguages: const <String>['es', 'ipa', 'qbe'],
    learningChosen: true,
  )..scriptsRead = <String, bool>{'en': true},
);

Future<AppState> pumpLanguages(
  WidgetTester tester, {
  required AppState state,
  ThemeMode mode = ThemeMode.light,
}) {
  usePhone(tester, textScale: 1.4);
  return pumpScreen(
    tester,
    LanguagesPage(spokenList: pickerSpokenList),
    state: state,
    themeMode: mode,
  );
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await scrollListTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The setup's pills for [code] over the page.
Future<void> openPills(WidgetTester tester, AppState state, String code) =>
    openSetupPills(
      tester,
      state,
      languageViews(state, pickerSpokenList).firstWhere((v) => v.code == code),
    );

Finder row(String code) => find.byKey(ValueKey<String>('language-$code'));

Finder known(String code) => find.byKey(ValueKey<String>('known-$code'));

/// The rows of [codes] with their skill chips, as the setup lists them.
Future<void> pumpRows(
  WidgetTester tester,
  AppState state,
  List<String> codes, {
  ThemeMode mode = ThemeMode.light,
}) {
  usePhone(tester, textScale: 1.4);
  return pumpScreen(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) {
          final views = languageViews(state, pickerSpokenList);
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: <Widget>[
              for (final code in codes)
                for (final view in views.where((v) => v.code == code))
                  LanguageRow(
                    key: ValueKey<String>('language-$code'),
                    view: view,
                    skills: state.skillsOf(view.language),
                    onTap: () {},
                  ),
            ],
          );
        },
      ),
    ),
    state: state,
    themeMode: mode,
  );
}

/// The chips of [code]'s row, in order.
List<SkillBadge> chipsOf(WidgetTester tester, String code) => tester
    .widgetList<SkillBadge>(
      find.descendant(of: row(code), matching: find.byType(SkillBadge)),
    )
    .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the list and its skills', () {
    test('the IPA is never typed, and braille has no speech', () {
      final ipa = language('ipa');
      final braille = language('qbe');
      expect(ipa.typed, isFalse);
      expect(ipa.scriptOnly, isFalse);
      expect(ipa.scripts, <String>['ipa']);
      expect(braille.scriptOnly, isTrue);
      expect(braille.typed, isTrue);
      expect(braille.scripts, <String>['braille']);
      expect(ipa.isNotation && braille.isNotation, isTrue);
      expect(language('es').isNotation, isFalse);
    });

    test('the IPA has Speak, Hear and Read, and no Write; braille has Read '
        'and Write only', () {
      final state = AppState.test();
      expect(state.skillShape(language('ipa')), const <SkillKey>[
        SkillKey(SkillKind.speak),
        SkillKey(SkillKind.hear),
        SkillKey(SkillKind.read, 'ipa'),
      ]);
      expect(state.skillShape(language('qbe')), const <SkillKey>[
        SkillKey(SkillKind.read, 'braille'),
        SkillKey(SkillKind.write, 'braille'),
      ]);
    });

    test('a script nothing is typed in cycles Leave, Learn, Read, Leave', () {
      final seen = <ScriptLevel>[];
      var skills = LanguageSkills();
      for (var i = 0; i < 4; i++) {
        skills = skills.cycledScript('ipa', canLearn: true, canWrite: false);
        seen.add(skills.scriptLevelOf('ipa'));
      }
      expect(seen, <ScriptLevel>[
        ScriptLevel.learn,
        ScriptLevel.read,
        ScriptLevel.leave,
        ScriptLevel.learn,
      ]);
      expect(
        skills.held.where((k) => k.kind == SkillKind.write),
        isEmpty,
        reason: 'no Write is ever held for it',
      );
    });

    test('an older list that learned the IPA reads as Speak, Hear and Read '
        'learned, with no Write', () async {
      final state = learnsNotations();
      await state.load();
      final skills = state.skillsOf(language('ipa'));
      expect(skills.stateOf(const SkillKey(SkillKind.speak)), SkillState.learn);
      expect(skills.stateOf(const SkillKey(SkillKind.hear)), SkillState.learn);
      expect(
        skills.stateOf(const SkillKey(SkillKind.read, 'ipa')),
        SkillState.learn,
      );
      expect(skills.held.any((k) => k.kind == SkillKind.write), isFalse);
    });

    test('an older list that learned braille reads as Read and Write '
        'learned, with no Speak or Hear', () async {
      final state = learnsNotations();
      await state.load();
      final skills = state.skillsOf(language('qbe'));
      expect(skills.held.toSet(), <SkillKey>{
        const SkillKey(SkillKind.read, 'braille'),
        const SkillKey(SkillKind.write, 'braille'),
      });
      expect(skills.anyLearn, isTrue);
    });
  });

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('learned in the older lists, both have only the pills that '
        'mean something, at 1.4x in ${mode.name}', (tester) async {
      final state = learnsNotations();
      await pumpRows(tester, state, <String>['ipa', 'qbe'], mode: mode);
      final text = l10n(tester);
      expect(row('ipa'), findsOneWidget);
      expect(row('qbe'), findsOneWidget);

      // The IPA: Spoken (hear, speak) and its script, which is read only.
      final ipa = chipsOf(tester, 'ipa');
      expect(ipa.map((c) => c.kind), <SkillKind>[
        SkillKind.hear,
        SkillKind.read,
      ]);
      expect(ipa.map((c) => c.mark), everyElement(SkillMark.learn));

      // Braille: the script alone, no Speak or Hear.
      final braille = chipsOf(tester, 'qbe');
      expect(braille.map((c) => c.kind), <SkillKind>[SkillKind.read]);
      expect(braille.single.mark, SkillMark.learn);

      // No dialect line under the IPA's name.
      expect(
        find.descendant(
          of: row('ipa'),
          matching: find.text(dialectOf(text, language('ipa'))),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('learned in the older lists, both have a card under Learning '
        'naming only the skills that mean something, at 1.4x in ${mode.name}', (
      tester,
    ) async {
      await pumpLanguages(tester, state: learnsNotations(), mode: mode);
      final text = l10n(tester);
      final heading = find.text(text.languagesSectionLearning(3));
      await scrollListTo(tester, heading);
      expect(heading, findsOneWidget);
      for (final entry in <String, List<String>>{
        'ipa': <String>[text.skillUnderstand, text.skillSpeak, text.skillRead],
        'qbe': <String>[text.skillRead, text.skillWrite],
      }.entries) {
        final tile = find.byKey(ValueKey<String>('tile-skills-${entry.key}'));
        await scrollListTo(tester, tile);
        for (final name in <String>[
          text.skillUnderstand,
          text.skillSpeak,
          text.skillRead,
          text.skillWrite,
        ]) {
          expect(
            find.descendant(of: tile, matching: find.text(name)),
            entry.value.contains(name) ? findsOneWidget : findsNothing,
            reason: '${entry.key}: $name',
          );
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('known in the older lists, both are among the languages known', (
    tester,
  ) async {
    final state = AppState.test(
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en', 'ipa', 'qbe'],
        learningLanguages: const <String>['es'],
        learningChosen: true,
      )..scriptsRead = <String, bool>{'en': true, 'qbe': true},
    );
    await pumpRows(tester, state, <String>['ipa', 'qbe']);
    expect(chipsOf(tester, 'ipa').map((c) => c.kind), <SkillKind>[
      SkillKind.hear,
      SkillKind.read,
    ]);
    expect(chipsOf(tester, 'ipa').first.mark, SkillMark.knowBoth);
    expect(chipsOf(tester, 'qbe').map((c) => c.kind), <SkillKind>[
      SkillKind.read,
    ]);
    expect(chipsOf(tester, 'qbe').single.mark, isNot(SkillMark.leave));

    await pumpLanguages(tester, state: state);
    final text = l10n(tester);
    expect(find.text(text.knownTitleCount(3)), findsOneWidget);
    await tapKey(tester, 'languages-known');
    Finder said(String code, String word) =>
        find.descendant(of: known(code), matching: find.textContaining(word));
    expect(said('ipa', text.skillSpeak), findsOneWidget);
    expect(said('ipa', text.skillWrite), findsNothing);
    expect(said('qbe', text.skillRead), findsOneWidget);
    expect(said('qbe', text.skillSpeak), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the IPA page has Understand, Speak and Read, no Write and no '
      'dialect', (tester) async {
    final state = await pumpLanguages(tester, state: learnsNotations());
    await tapKey(tester, 'language-ipa');
    final text = l10n(tester);
    for (final key in <String>['hear', 'speak', 'read:ipa']) {
      expect(find.byKey(ValueKey<String>('slider-$key')), findsOneWidget);
    }
    expect(
      find.byKey(const ValueKey<String>('slider-write:ipa')),
      findsNothing,
    );
    expect(find.text(text.languagesDialectLabel), findsNothing);
    await tapStop(tester, 'read:ipa', 4, stops: 5);
    expect(
      state.settings.languageSkillsOf('ipa')!.keys,
      isNot(contains('write:ipa')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the IPA setup pills are Spoken and a Read-only script pill', (
    tester,
  ) async {
    final state = await pumpLanguages(tester, state: learnsNotations());
    await openPills(tester, state, 'ipa');
    final pill = find.byKey(const ValueKey<String>('skill-script:ipa'));
    expect(find.byKey(const ValueKey<String>('skill-spoken')), findsOneWidget);
    // The IPA starts at Learn: Read, Leave, Learn (the IPA has decks to
    // learn), Read. Never Read and Write.
    final seen = <SkillMark>[];
    for (var i = 0; i < 4; i++) {
      await tapKey(tester, 'skill-script:ipa');
      seen.add(tester.widget<SkillBadge>(pill).mark);
    }
    expect(seen, <SkillMark>[
      SkillMark.know,
      SkillMark.leave,
      SkillMark.learn,
      SkillMark.know,
    ], reason: 'no Write level');
    await confirmSetupPills(tester, l10n(tester).languagesDone);
    expect(
      state.settings.languageSkillsOf('ipa')!.keys,
      isNot(contains('write:ipa')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the braille setup has no Spoken pill, and its script pill goes '
      'up to Read and Write', (tester) async {
    final state = await pumpLanguages(tester, state: learnsNotations());
    await openPills(tester, state, 'qbe');
    expect(find.byKey(const ValueKey<String>('skill-spoken')), findsNothing);
    await tapKey(tester, 'skill-script:braille');
    await tapKey(tester, 'skill-script:braille');
    await confirmSetupPills(tester, l10n(tester).languagesDone);
    expect(
      state.skillsOf(language('qbe')).scriptLevelOf('braille'),
      ScriptLevel.readWrite,
    );
    expect(
      state.settings.languageSkillsOf('qbe'),
      containsPair('write:braille', 'know'),
    );
    expect(tester.takeException(), isNull);
  });

  group('the details name what the script allows', () {
    Future<void> openDetails(WidgetTester tester, String code) async {
      await pumpLanguages(tester, state: learnsNotations());
      await tapKey(tester, 'language-$code');
      await tapKey(tester, 'languages-details');
      await tester.tap(find.byTooltip(l10n(tester).hintInfo));
      await tester.pumpAndSettle();
    }

    testWidgets('the IPA is read only', (tester) async {
      await openDetails(tester, 'ipa');
      final text = l10n(tester);
      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text(text.languagesScriptReadOnly),
        ),
        findsOneWidget,
      );
      expect(find.text(text.languagesScriptRW), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('braille is read and write', (tester) async {
      await openDetails(tester, 'qbe');
      final text = l10n(tester);
      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text(text.languagesScriptRW),
        ),
        findsOneWidget,
      );
      expect(find.text(text.languagesScriptReadOnly), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('the chips over a long list of languages known', () {
    testWidgets('Write leaves out the IPA, Speak and Hear leave out braille', (
      tester,
    ) async {
      final state = AppState.test(
        settings: SettingsNotifier(
          spokenLanguages: const <String>[
            'en',
            'fr',
            'de',
            'ta',
            'bn',
            'ipa',
            'qbe',
          ],
          learningLanguages: const <String>['es'],
          learningChosen: true,
        )..scriptsRead = <String, bool>{'en': true},
      );
      state.settings.setLanguageSkills('qbe', <String, String>{
        'read:braille': 'know',
        'write:braille': 'know',
      });
      await pumpLanguages(tester, state: state);
      await tapKey(tester, 'languages-known');
      await tapKey(tester, 'skill-filter-write');
      expect(known('qbe'), findsOneWidget);
      expect(known('ipa'), findsNothing, reason: 'nothing is typed in the IPA');
      for (final f in <String>['speak', 'hear']) {
        await tapKey(tester, 'skill-filter-$f');
        expect(known('ipa'), findsOneWidget, reason: f);
        expect(known('qbe'), findsNothing, reason: '$f: braille has no speech');
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('Add a language', () {
    Future<AppState> openAdd(WidgetTester tester) async {
      final state = await pumpLanguages(
        tester,
        state: AppState.test(
          settings: SettingsNotifier(
            spokenLanguages: const <String>['en'],
            learningLanguages: const <String>['es'],
            learningChosen: true,
          )..scriptsRead = <String, bool>{'en': true},
        ),
      );
      await tapKey(tester, 'languages-add');
      return state;
    }

    testWidgets('lists the IPA and braille, found by their names', (
      tester,
    ) async {
      await openAdd(tester);
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'phonetic',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('add-ipa')), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'braille',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('add-qbe')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap adds the IPA to lessons, not to the languages '
        'spoken', (tester) async {
      final state = await openAdd(tester);
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'IPA',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-ipa');
      expect(state.learningCodes, contains('ipa'));
      expect(state.settings.spokenLanguages, isNot(contains('ipa')));
      // The finder stays, and the row says it is learned.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('add-ipa')),
          matching: find.text(l10n(tester).languagesPillLearning),
        ),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      // On Languages it has a course card.
      await scrollListTo(tester, row('ipa'));
      expect(row('ipa'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap adds braille to be read and written', (tester) async {
      final state = await openAdd(tester);
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'braille',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-qbe');
      expect(state.learningCodes, contains('qbe'));
      expect(
        state.standingOf(language('qbe')).practised,
        containsAll(const <SkillKey>[
          SkillKey(SkillKind.read, 'braille'),
          SkillKey(SkillKind.write, 'braille'),
        ]),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('the first launch shares the list', () {
    testWidgets('the IPA and braille are offered, and a pick goes straight '
        'to the skills sheet', (tester) async {
      usePhone(tester, textScale: 1.4);
      await pumpScreen(
        tester,
        OnboardingAddLanguagePage(
          answers: OnboardingAnswers(),
          all: pickerSpokenList,
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'braille',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('add-qbe')), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'IPA',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-ipa');
      expect(
        find.byKey(const ValueKey<String>('skill-script:ipa')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('skill-spoken')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a course explained in English says so by name, and English '
        'is not listed', (tester) async {
      usePhone(tester, textScale: 1.4);
      await pumpScreen(
        tester,
        OnboardingAddLanguagePage(
          answers: OnboardingAnswers(),
          all: pickerSpokenList,
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'Spanish',
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('add-es')),
          matching: find.text(l10n(tester).explainedInBorrowedLabel('English')),
        ),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('languages-add-search')),
        'English',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('add-en')), findsNothing);
      expect(find.byKey(const ValueKey<String>('soon-en')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the list of what was set shows them in Learning', (
      tester,
    ) async {
      final answers = OnboardingAnswers(
        chosen: <String, ChosenLanguage>{
          'ipa': ChosenLanguage(
            language('ipa'),
            LanguageSkills().withSpokenLevel(SpokenLevel.learn),
          ),
          'qbe': ChosenLanguage(
            language('qbe'),
            LanguageSkills().withScriptLevel('braille', ScriptLevel.learn),
          ),
        },
      );
      usePhone(tester, textScale: 1.4);
      await pumpScreen(
        tester,
        Scaffold(
          body: OnboardingLanguages(
            answers: answers,
            choices: pickerSpokenList,
          ),
        ),
      );
      expect(row('ipa'), findsOneWidget);
      expect(
        find.text(l10n(tester).languagesSectionLearning(2)),
        findsOneWidget,
      );
      // The list builds only the rows near the screen (#2434), and at large
      // text the second is further down.
      await tester.scrollUntilVisible(
        row('qbe'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(OnboardingLanguages),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(row('qbe'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
