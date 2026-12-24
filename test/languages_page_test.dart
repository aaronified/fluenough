// The merged Languages page (#907): four skills a language, three states,
// one list. Behaviour a learner sees, at 1.4x text in light and dark.
import 'dart:async';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/language_skills.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/decks/culture_options.dart';
import 'package:fluenough/core/languages/language_skills.dart';
import 'package:fluenough/features/languages/language_skills_sheet.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/features/languages/pictures_download_tile.dart';
import 'package:fluenough/features/languages/skill_widgets.dart';
import 'package:fluenough/features/languages/languages_page.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/ui/script_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/picker.dart';

AppLocalizations l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

/// An English speaker who reads Latin and learns Spanish, as the older
/// lists held it.
AppState learner() => AppState.test(
  settings: SettingsNotifier(
    spokenLanguages: const <String>['en'],
    learningLanguages: const <String>['es'],
    learningChosen: true,
  )..scriptsRead = <String, bool>{'en': true},
);

Future<AppState> pumpLanguages(
  WidgetTester tester, {
  AppState? state,
  List<SpokenLanguage>? list,
  ThemeMode mode = ThemeMode.light,
  double textScale = 1.4,
}) {
  usePhone(tester, textScale: textScale);
  return pumpScreen(
    tester,
    LanguagesPage(spokenList: list ?? pickerSpokenList),
    state: state ?? learner(),
    themeMode: mode,
  );
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the older lists show as skills: Spanish learning, English '
      'known, Learning first', (tester) async {
    await pumpLanguages(tester);
    final text = l10n(tester);
    expect(find.text(text.languagesSectionLearning(1)), findsOneWidget);
    expect(find.text(text.languagesSectionKnow(1)), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('language-es')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('language-en')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the sheet fits at 1.4x text in ${mode.name}, its pills 48 px '
        'tall', (tester) async {
      await pumpLanguages(tester, mode: mode);
      await tapKey(tester, 'language-es');
      final speak = find.byKey(const ValueKey<String>('skill-spoken'));
      expect(speak, findsOneWidget);
      expect(tester.getSize(speak).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  }

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the details show the language family as a tag, and none '
        'for a language without one, at 1.4x text in ${mode.name} (#698)', (
      tester,
    ) async {
      await pumpLanguages(tester, mode: mode);
      await tapKey(tester, 'language-es');
      await tester.tap(find.text('i'));
      await tester.pumpAndSettle();
      final tag = find.byKey(const ValueKey<String>('language-family'));
      expect(tag, findsOneWidget);
      expect(
        find.descendant(of: tag, matching: find.text('Romance')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a language with no family shows no family tag in its details '
      '(#698)', (tester) async {
    final es = pickerSpokenList.firstWhere((l) => l.code == 'es');
    final unfiled = <SpokenLanguage>[
      for (final l in pickerSpokenList)
        if (l.code == 'es')
          SpokenLanguage(
            code: es.code,
            iso639_3: es.iso639_3,
            name: es.name,
            ownName: es.ownName,
            scripts: es.scripts,
          )
        else
          l,
    ];
    await pumpLanguages(tester, list: unfiled);
    await tapKey(tester, 'language-es');
    await tester.tap(find.text('i'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('language-family')), findsNothing);
    // The skills sheet stays open under the info dialog and shows the same
    // dialect label, so the finder is scoped to the info dialog.
    final info = find.byType(AlertDialog);
    expect(
      find.descendant(
        of: info,
        matching: find.text(l10n(tester).languagesInfoDialect),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long press on a skill pill shows its skill and state, and a '
      'tap still cycles it (#913)', (tester) async {
    final state = await pumpLanguages(tester);
    await tapKey(tester, 'language-es');
    final text = l10n(tester);
    final speak = find.byKey(const ValueKey<String>('skill-spoken'));
    // Null until the learner edits Spanish on this page; the pill reads the
    // older lists (Learn, from the learner fixture) until then.
    final before = state.settings.languageSkillsOf('es');
    await tester.ensureVisible(speak);
    await tester.pumpAndSettle();
    // The pill's own tooltip carries the level in a word: Spanish is Learn.
    final pillTip = tester.widget<Tooltip>(
      find.descendant(of: speak, matching: find.byType(Tooltip)),
    );
    expect(pillTip.message, text.languagesPillLearning);
    // The page also shows the word elsewhere (the filter pill, the legend),
    // so the bubble that the long press opens is counted as one more.
    final onPage = find.text(text.languagesPillLearning).evaluate().length;
    await tester.longPress(speak);
    await tester.pumpAndSettle();
    expect(
      find.text(text.languagesPillLearning),
      findsNWidgets(onPage + 1),
      reason: 'the long press opens one bubble with the level',
    );
    expect(state.settings.languageSkillsOf('es'), before, reason: 'no cycle');
    await tapKey(tester, 'skill-spoken');
    expect(state.settings.languageSkillsOf('es'), isNot(before));
  });

  testWidgets('the sheet and page icons show a one-word hint on a long '
      'press (#913)', (tester) async {
    await pumpLanguages(tester);
    final text = l10n(tester);
    await tester.longPress(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text(text.languagesMenuMoreHint), findsOneWidget);
    await tapKey(tester, 'language-es');
    await tester.longPress(find.text('i'));
    await tester.pumpAndSettle();
    expect(find.text(text.hintInfo), findsOneWidget);
  });

  testWidgets('English is fixed: both pills show the double tick and a '
      'tap changes nothing', (tester) async {
    final state = await pumpLanguages(tester);
    await tapKey(tester, 'language-en');
    final text = l10n(tester);
    expect(find.text(text.languagesEnglishLocked), findsOneWidget);
    for (final id in <String>['spoken', 'script:latin']) {
      await tapKey(tester, 'skill-$id');
      expect(
        find.descendant(
          of: find.byKey(ValueKey<String>('skill-$id')),
          matching: find.byKey(const ValueKey<String>('pill-mark-verified')),
        ),
        findsOneWidget,
        reason: id,
      );
    }
    final skills = state.skillsOf(
      pickerSpokenList.firstWhere((l) => l.code == 'en'),
    );
    expect(skills, englishKnownByDefault());
    expect(find.byKey(const ValueKey<String>('language-en')), findsOneWidget);
  });

  testWidgets('the skill chips are as wide as their icons and share lines, at '
      '1.4x text', (tester) async {
    await pumpLanguages(tester);
    final row = find.byKey(const ValueKey<String>('language-es'));
    final chips = find.descendant(of: row, matching: find.byType(SkillBadge));
    // One Spoken pill and one pill for the Latin script.
    expect(chips, findsNWidgets(2));
    final rowWidth = tester.getSize(row).width;
    final tops = <double>{};
    for (var i = 0; i < 2; i++) {
      final size = tester.getSize(chips.at(i));
      expect(size.width, lessThan(rowWidth / 3), reason: 'chip $i');
      tops.add(tester.getTopLeft(chips.at(i)).dy);
    }
    expect(tops.length, 1, reason: 'the two chips share a line');
  });

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('a Hindustani row shows the skill icons at Learn and tells '
        'its two scripts apart by their letters, at 1.4x in ${mode.name}', (
      tester,
    ) async {
      // Skills are read only while they agree with the learned list, so
      // Hindustani, with Learn skills, is a language this profile learns.
      final state = AppState.test(
        settings: SettingsNotifier(
          spokenLanguages: const <String>['en'],
          learningLanguages: const <String>['es', 'hi'],
          learningChosen: true,
        )..scriptsRead = <String, bool>{'en': true},
      );
      state.settings.setLanguageSkills('hi', <String, String>{
        'speak': 'learn',
        'hear': 'learn',
        'read:devanagari': 'learn',
        'write:devanagari': 'learn',
        'read:perso_arabic': 'learn',
      });
      await pumpLanguages(tester, state: state, mode: mode);
      final row = find.byKey(const ValueKey<String>('language-hi'));
      final chips = find.descendant(of: row, matching: find.byType(SkillBadge));
      // Spoken, Devanagari and Perso-Arabic.
      expect(chips, findsNWidgets(3));
      Finder icon(int i, SkillKind k) => find.descendant(
        of: chips.at(i),
        matching: find.byKey(ValueKey<String>('pill-icon-${k.name}')),
      );
      expect(icon(0, SkillKind.hear), findsOneWidget);
      expect(icon(0, SkillKind.speak), findsOneWidget);
      expect(
        find.descendant(
          of: chips.at(0),
          matching: find.byKey(const ValueKey<String>('pill-mark-learn')),
        ),
        findsOneWidget,
      );
      expect(icon(1, SkillKind.read), findsOneWidget);
      expect(icon(1, SkillKind.write), findsOneWidget);
      // Perso-Arabic is at Learn too: its eye and keyboard, with the cap.
      expect(icon(2, SkillKind.read), findsOneWidget);
      expect(icon(2, SkillKind.write), findsOneWidget);
      expect(
        find.descendant(
          of: chips.at(2),
          matching: find.byKey(const ValueKey<String>('pill-mark-learn')),
        ),
        findsOneWidget,
      );
      String glyph(int i) => tester
          .widget<Text>(
            find.descendant(
              of: chips.at(i),
              matching: find.byKey(const ValueKey<String>('pill-glyph')),
            ),
          )
          .data!;
      expect(
        find.descendant(
          of: chips.at(0),
          matching: find.byKey(const ValueKey<String>('pill-glyph')),
        ),
        findsNothing,
      );
      // The first letter of each script's sample word (नमस्ते, شکریہ).
      expect(glyph(1), 'न');
      expect(glyph(2), 'ش');
      expect(glyph(1), isNot(glyph(2)));
      // The two script chips carry their own names, so a screen reader tells
      // them apart.
      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel(RegExp('Script Devanagari')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Script Perso-Arabic')),
        findsOneWidget,
      );
      handle.dispose();
      // Three wider chips still fit the row: they wrap, none overflows.
      final rowWidth = tester.getSize(row).width;
      for (var i = 0; i < 3; i++) {
        expect(tester.getSize(chips.at(i)).width, lessThan(rowWidth));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the sheet pills for a script show no letter and Learn as '
        'the cap alone, at 1.4x in ${mode.name}', (tester) async {
      await pumpLanguages(tester, mode: mode);
      await tapKey(tester, 'language-es');
      final spoken = find.byKey(const ValueKey<String>('skill-spoken'));
      expect(
        find.descendant(
          of: spoken,
          matching: find.byKey(const ValueKey<String>('pill-icon-hear')),
        ),
        findsNothing,
      );
      final script = find.byKey(const ValueKey<String>('skill-script:latin'));
      expect(
        find.descendant(
          of: script,
          matching: find.byKey(const ValueKey<String>('pill-glyph')),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the sheet has one Spoken pill and one pill for the script, '
        'at 1.4x in ${mode.name}', (tester) async {
      await pumpLanguages(tester, mode: mode);
      await tapKey(tester, 'language-es');
      final sheet = find.byKey(const ValueKey<String>('skill-spoken'));
      expect(sheet, findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('skill-script:latin')),
        findsOneWidget,
      );
      // The page's rows of Spanish and English have two chips each; the sheet
      // adds its two pills.
      expect(find.byType(SkillBadge), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a script pill cycles Leave, Learn, Read, Read and Write and '
      'keeps the stored Read and Write', (tester) async {
    final state = await pumpLanguages(tester);
    await tapKey(tester, 'language-es');
    final es = pickerSpokenList.firstWhere((l) => l.code == 'es');
    // Latin is known to read and write to begin with.
    expect(state.skillsOf(es).scriptLevelOf('latin'), ScriptLevel.readWrite);
    final seen = <ScriptLevel>[];
    for (var i = 0; i < 4; i++) {
      await tapKey(tester, 'skill-script:latin');
      seen.add(state.skillsOf(es).scriptLevelOf('latin'));
    }
    expect(seen, <ScriptLevel>[
      ScriptLevel.leave,
      ScriptLevel.learn,
      ScriptLevel.read,
      ScriptLevel.readWrite,
    ]);
    expect(
      state.settings.languageSkillsOf('es'),
      containsPair('write:latin', 'know'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a skill toast says in plain words whether you are learning, '
      'know or are not learning, without the level names', (tester) async {
    await pumpLanguages(tester);
    await tapKey(tester, 'language-es');
    final text = l10n(tester);
    final spanish = pickerSpokenList.firstWhere((l) => l.code == 'es').name;
    final speaking = text.languagesToastPhraseSpoken;
    final listening = text.languagesToastPhraseHear;
    // Spanish is Learn; the pill goes Hear, Hear and Speak, Leave, Learn.
    final expected = <String>[
      text.languagesToastSkill(spanish, listening, 'know'),
      text.languagesToastSkill(spanish, speaking, 'know'),
      text.languagesToastSkill(spanish, speaking, 'leave'),
      text.languagesToastSkill(spanish, speaking, 'learn'),
    ];
    expect(expected[0], '$spanish: you already know listening');
    expect(expected[2], '$spanish: not learning speaking and listening now');
    expect(expected[3], '$spanish: you’re learning speaking and listening');
    for (final message in expected) {
      await tapKey(tester, 'skill-spoken');
      expect(find.text(message), findsOneWidget, reason: message);
    }
  });

  testWidgets('Learn on a skill downloads nothing here but leaves the button '
      'testing the sound; a failed sound test is skipped, not owed', (
    tester,
  ) async {
    final state = await pumpLanguages(tester);
    await tapKey(tester, 'language-es');
    final text = l10n(tester);
    // Spanish is Learn already; go round Hear, Hear and Speak, Leave, Learn.
    for (var i = 0; i < 4; i++) {
      await tapKey(tester, 'skill-spoken');
    }
    expect(
      state
          .skillsOf(pickerSpokenList.firstWhere((l) => l.code == 'es'))
          .anyLearn,
      isTrue,
    );
    expect(find.text(text.languagesTestSound), findsOneWidget);
    await tester.tap(find.text(text.languagesTestSound));
    await tester.pumpAndSettle();
    // The test phone has no Spanish voice.
    expect(find.text(text.languagesCheckSoundBad), findsOneWidget);
    await tester.tap(find.text(text.commonClose));
    await tester.pumpAndSettle();
    // Skipped: it never blocks Done, and the Voices page tests it again.
    expect(find.text(text.languagesTestSound), findsNothing);
    expect(find.text(text.languagesDone), findsOneWidget);
  });

  testWidgets('minutes a day step by 5 and show just "20 mins"', (
    tester,
  ) async {
    final state = await pumpLanguages(tester);
    await tapKey(tester, 'language-es');
    final text = l10n(tester);
    expect(find.text(text.languagesMinutesMins(15)), findsOneWidget);
    await tapKey(tester, 'minutes-more');
    expect(state.settings.dailyMinutesFor('es'), 20);
    expect(find.text(text.languagesMinutesMins(20)), findsOneWidget);
  });

  group('the Culture group of a language\'s details', () {
    // "Culture" is also a bar label on the sheet: the switch has a key.
    final cultureSwitch = find.byKey(const ValueKey<String>('culture-switch'));

    Future<void> tapShown(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('is one switch that opens in place to its two options', (
      tester,
    ) async {
      final state = await pumpLanguages(tester);
      await tapKey(tester, 'language-es');
      final text = l10n(tester);
      await tester.ensureVisible(cultureSwitch);
      await tester.pumpAndSettle();
      // On by default, so it is open, with the mockup's wording and no
      // "applies to all languages" line.
      expect(find.text(text.languagesCultureOn), findsOneWidget);
      expect(find.text(text.cultureSettingCounts), findsOneWidget);
      expect(find.text(text.cultureSettingCreators), findsOneWidget);
      expect(state.settings.cultureFor('es'), CultureOptions.defaults);

      await tapShown(tester, cultureSwitch);
      expect(state.settings.cultureFor('es').items, isFalse);
      expect(find.text(text.languagesCultureOff), findsOneWidget);
      expect(find.text(text.cultureSettingCounts), findsNothing);
      expect(find.text(text.cultureSettingCreators), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('has a Show pictures switch, off hides the download row', (
      tester,
    ) async {
      final state = await pumpLanguages(tester);
      await tapKey(tester, 'language-es');
      final text = l10n(tester);
      final pictures = find.byKey(const ValueKey<String>('pictures-switch'));
      await tester.ensureVisible(pictures);
      await tester.pumpAndSettle();
      expect(find.text(text.culturePicturesShow), findsOneWidget);
      expect(find.byType(PicturesDownloadTile), findsOneWidget);
      expect(state.settings.cultureFor('es').pictures, isTrue);
      await tapShown(tester, pictures);
      expect(state.settings.cultureFor('es').pictures, isFalse);
      // The other options of the language are as they were.
      expect(state.settings.cultureFor('es').items, isTrue);
      expect(find.byType(PicturesDownloadTile), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chooses the two switches for this language only', (
      tester,
    ) async {
      final state = await pumpLanguages(tester);
      await tapKey(tester, 'language-es');
      final text = l10n(tester);
      await tapShown(tester, find.text(text.cultureSettingCounts));
      expect(state.settings.cultureFor('es').counts, isTrue);
      expect(find.text(text.cultureSettingCountsOn), findsOneWidget);
      await tapShown(tester, find.text(text.cultureSettingCreators));
      expect(state.settings.cultureFor('es').creators, isFalse);
      expect(find.text(text.cultureSettingCreatorsOff), findsOneWidget);

      // Another language keeps what it had.
      expect(state.settings.cultureFor('hi'), CultureOptions.defaults);
      expect(state.settings.cultureFor('te'), CultureOptions.defaults);
    });

    testWidgets('shows what the language chose before, and fits at 1.4x text '
        'in dark', (tester) async {
      final state = learner();
      state.settings.setCultureFor('es', const CultureOptions(counts: true));
      await pumpLanguages(tester, state: state, mode: ThemeMode.dark);
      await tapKey(tester, 'language-es');
      final text = l10n(tester);
      await tester.ensureVisible(cultureSwitch);
      await tester.pumpAndSettle();
      expect(find.text(text.cultureSettingCountsOn), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a script known from another language starts as Know when '
      'adding', (tester) async {
    final state = learner()
      ..settings.setLanguageSkills('hi', <String, String>{
        'read:devanagari': 'know',
      });
    await pumpLanguages(tester, state: state);
    final text = l10n(tester);
    await tester.tap(find.byTooltip(text.hintAdd));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('languages-add-search')),
      'Marathi',
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'add-mr');
    expect(
      find.text(text.languagesKnownFrom(text.languagesSkillRead, 'Hindustani')),
      findsOneWidget,
    );
    SkillMark spoken() => tester
        .widget<SkillBadge>(find.byKey(const ValueKey<String>('skill-spoken')))
        .mark;
    for (var i = 0; i < 4 && spoken() != SkillMark.knowBoth; i++) {
      await tapKey(tester, 'skill-spoken');
    }
    expect(spoken(), SkillMark.knowBoth);
    await tester.tap(find.text(text.languagesAddLanguage('Marathi')));
    await tester.pumpAndSettle();
    expect(
      state.settings.languageSkillsOf('mr'),
      containsPair('speak', 'know'),
    );
    expect(state.settings.spokenLanguages, contains('mr'));
  });

  /// Ticks "Remove this language" on [code]'s sheet and confirms it.
  Future<void> remove(WidgetTester tester, String code, String name) async {
    await tapKey(tester, 'language-$code');
    await tester.tap(find.byTooltip(l10n(tester).hintDelete));
    await tester.pumpAndSettle();
    await tapKey(tester, 'delete-decks');
    await tester.enterText(
      find.byKey(const ValueKey<String>('delete-name')),
      name,
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'delete-confirm');
  }

  testWidgets('Remove this language takes a language in Latin letters off the '
      'page, though its script is known from English (#2518)', (tester) async {
    final state = learner()
      ..settings.setLanguageSkills('es', <String, String>{
        'speak': 'learn',
        'hear': 'learn',
        'read:latin': 'know',
        'write:latin': 'know',
      });
    await pumpLanguages(tester, state: state);
    await remove(tester, 'es', 'Spanish');
    expect(find.byType(LanguageSkillsSheet), findsNothing);
    expect(find.byKey(const ValueKey<String>('language-es')), findsNothing);
    expect(state.settings.learningLanguages, isNot(contains('es')));
  });

  testWidgets('Remove this language keeps what the learner said they know '
      'themselves', (tester) async {
    final state = learner()
      ..settings.setLanguageSkills('es', <String, String>{
        'speak': 'learn',
        'hear': 'know',
        'read:latin': 'know',
        'write:latin': 'know',
      });
    await pumpLanguages(tester, state: state);
    await remove(tester, 'es', 'Spanish');
    expect(state.settings.languageSkillsOf('es'), <String, String>{
      'hear': 'know',
      'read:latin': 'know',
      'write:latin': 'know',
    });
  });

  testWidgets('opened with a course name (the deck search shortcut), Add a '
      'language shows that course (#918)', (tester) async {
    usePhone(tester, textScale: 1.4);
    await pumpScreen(
      tester,
      LanguagesPage(spokenList: pickerSpokenList, initialQuery: 'Marathi'),
      state: learner(),
    );
    await tester.pumpAndSettle();
    final search = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('languages-add-search')),
    );
    expect(search.controller!.text, 'Marathi');
    expect(find.byKey(const ValueKey<String>('add-mr')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('add-hi')), findsNothing);
  });

  testWidgets('opened to add a language, it opens Add a language with an '
      'empty search (#2430)', (tester) async {
    usePhone(tester, textScale: 1.4);
    await pumpScreen(
      tester,
      LanguagesPage(spokenList: pickerSpokenList, initialQuery: ''),
      state: learner(),
    );
    await tester.pumpAndSettle();
    final search = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('languages-add-search')),
    );
    expect(search.controller!.text, isEmpty);
  });

  testWidgets('a filter pill keeps only the languages with that state', (
    tester,
  ) async {
    await pumpLanguages(tester);
    await tapKey(tester, 'filter-learning');
    expect(find.byKey(const ValueKey<String>('language-es')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('language-en')), findsNothing);
    await tapKey(tester, 'filter-learning');
    expect(find.byKey(const ValueKey<String>('language-en')), findsOneWidget);
  });

  testWidgets('a sign language has one skill, Gestures, with its own icon, '
      'and its cycle is stored and restored (owner, 2026-11-01)', (
    tester,
  ) async {
    final state = AppState.test(
      settings: SettingsNotifier(
        spokenLanguages: const <String>['en'],
        learningChosen: true,
      )..scriptsRead = <String, bool>{'en': true},
    );
    await pumpLanguages(tester, state: state);
    // No course, so Add a language lists it under Coming soon, where it
    // cannot be picked: open its draft sheet as a pick would.
    final ase = pickerSpokenList.firstWhere((l) => l.code == 'ase');
    unawaited(
      showModalBottomSheet<bool>(
        context: tester.element(find.byType(LanguagesPage)),
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) =>
            LanguageSkillsSheet(view: LanguageView(ase, null), draft: true),
      ),
    );
    await tester.pumpAndSettle();
    final text = l10n(tester);
    Finder pill(String id) => find.byKey(ValueKey<String>('skill-$id'));
    expect(pill('gesture'), findsOneWidget);
    expect(find.text(text.languagesGestures), findsWidgets);
    for (final id in <String>['speak', 'hear', 'read:latin', 'write:latin']) {
      expect(pill(id), findsNothing, reason: 'a sign language has no $id');
    }
    expect(find.text(text.languagesSpeakHear), findsNothing);
    expect(find.text(text.languagesScriptRW), findsNothing);
    // Leave shows the block mark alone, no skill icon (skill_widgets.dart).
    expect(
      find.descendant(
        of: pill('gesture'),
        matching: find.byKey(const ValueKey<String>('pill-mark-leave')),
      ),
      findsOneWidget,
    );
    final used = <IconData>{for (final k in SkillKind.values) k.icon};
    expect(used.length, SkillKind.values.length, reason: 'each its own icon');

    // No course, so the cycle is Leave, Know, Leave.
    SkillState stored() {
      final restored = SettingsNotifier()..restore(state.settings.toStored());
      final map = restored.languageSkillsOf('ase');
      return map == null
          ? SkillState.leave
          : LanguageSkills.fromStored(map)
                .stateOf(const SkillKey(SkillKind.gesture));
    }

    await tapKey(tester, 'skill-gesture');
    // Know shows the sign language's own icon, the raised hand.
    expect(
      find.descendant(
        of: pill('gesture'),
        matching: find.byKey(const ValueKey<String>('pill-icon-gesture')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: pill('gesture'),
        matching: find.byIcon(SkillKind.gesture.icon),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.text(text.languagesAddLanguage('American Sign Language')),
    );
    await tester.pumpAndSettle();
    expect(stored(), SkillState.know);
    await tapKey(tester, 'language-ase');
    await tapKey(tester, 'skill-gesture');
    expect(stored(), SkillState.leave);
    expect(tester.takeException(), isNull);
  });

  group('the Gestures filter (owner, 2026-11-01)', () {
    AppState withSign(List<String> spoken) => AppState.test(
      settings: SettingsNotifier(
        spokenLanguages: spoken,
        learningLanguages: const <String>['es'],
        learningChosen: true,
      )..scriptsRead = <String, bool>{'en': true},
    );
    Finder chip() => find.byKey(const ValueKey<String>('filter-gesture'));
    Finder row(String code) => find.byKey(ValueKey<String>('language-$code'));

    testWidgets('is absent with no sign language listed', (tester) async {
      await pumpLanguages(tester);
      expect(chip(), findsNothing);
    });

    testWidgets('shows with ASL listed, keeps only sign languages, and Speak '
        'and Hear leave them out', (tester) async {
      await pumpLanguages(tester, state: withSign(const <String>['en', 'ase']));
      expect(chip(), findsOneWidget);
      expect(row('ase'), findsOneWidget);
      await tapKey(tester, 'filter-gesture');
      expect(row('ase'), findsOneWidget);
      expect(row('es'), findsNothing);
      expect(row('en'), findsNothing);
      await tapKey(tester, 'filter-gesture');
      for (final f in <String>['speak', 'hear']) {
        await tapKey(tester, 'filter-$f');
        expect(row('ase'), findsNothing, reason: '$f leaves out signs');
        await tapKey(tester, 'filter-$f');
      }
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('every script in assets/languages.yaml gives a chip one glyph, '
      'and one with no sample draws its own name (#981)', (tester) async {
    await pumpLanguages(tester);
    final text = l10n(tester);
    final scripts = <String>{for (final l in pickerSpokenList) ...l.scripts};
    expect(scripts, isNotEmpty);
    for (final script in scripts) {
      final glyph = scriptGlyph(script, text.scriptNameOr(script, 'Language'));
      expect(glyph, isNotEmpty, reason: script);
      expect(glyph.characters.length, 1, reason: '$script: "$glyph"');
    }
    // No sample for Arabic: the glyph is the first letter of its name.
    expect(
      scriptGlyph('arabic', text.scriptNameOr('arabic', 'Language')),
      text.scriptNameOr('arabic', 'Language').characters.first,
    );
    expect(tester.takeException(), isNull);
  });
}
