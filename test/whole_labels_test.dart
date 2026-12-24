// What a learner must be able to read is never torn, covered or too faint:
// words stay in one piece, lists keep one edge, labels keep their contrast
// (#2453 to #2481).

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/letter_cards.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/decks/other_meanings.dart';
import 'package:fluenough/core/languages/kana_chart.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/progress/mastery.dart';
import 'package:fluenough/features/decks/card_blocks.dart';
import 'package:fluenough/features/drill/drill_page.dart';
import 'package:fluenough/features/drill/drill_preset.dart';
import 'package:fluenough/features/drill/input_mode_choice.dart';
import 'package:fluenough/features/drill/taught_details.dart';
import 'package:fluenough/features/drill/teach_card.dart';
import 'package:fluenough/features/settings/settings_page.dart';
import 'package:fluenough/features/stats/over_time_page.dart';
import 'package:fluenough/features/today/streak_card.dart';
import 'package:fluenough/features/today/today_numbers.dart';
import 'package:fluenough/features/topics/topic_page.dart';
import 'package:fluenough/app/skill.dart';
import 'package:fluenough/l10n/app_localizations.dart';
import 'package:fluenough/l10n/app_localizations_en.dart';
import 'package:fluenough/ui/skill_ink.dart';
import 'package:fluenough/ui/theme.dart';
import 'package:fluenough/ui/widgets/reading_first.dart';
import 'package:fluenough/ui/widgets/whole_words.dart';
import 'package:fluenough/ui/widgets/word_and_meaning.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/japanese_kanji_course.dart';
import 'support/kinds_world.dart';

final AppLocalizationsEn _l10n = AppLocalizationsEn();

/// [child] in a box [width] wide, its text 20 high: every letter of the test
/// font is as wide as it is high, so 20 as well.
Future<void> _inBox(WidgetTester tester, double width, Widget child) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: DefaultTextStyle(
              style: const TextStyle(fontSize: 20, height: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[child],
              ),
            ),
          ),
        ),
      ),
    );

int _linesOf(WidgetTester tester, String text) =>
    (tester.renderObject<RenderParagraph>(find.text(text)).size.height / 20)
        .round();

Future<AppState> _japanese() async {
  final state = AppState.test(
    decks: MemoryDeckSource(japaneseKanjiCourse()),
    settings: SettingsNotifier(spokenLanguages: const <String>['en']),
  );
  await state.load();
  return state;
}

void main() {
  group('a word stays in one piece', () {
    testWidgets('drawn smaller where its line is too narrow for it', (
      tester,
    ) async {
      await _inBox(tester, 100, const WholeWords(child: Text('abcdefghij')));
      expect(_linesOf(tester, 'abcdefghij'), 1);
      expect(
        tester.getRect(find.text('abcdefghij')).width,
        moreOrLessEquals(100, epsilon: 0.5),
      );
    });

    testWidgets('a text of several words wraps between them at its own size', (
      tester,
    ) async {
      await _inBox(tester, 100, const WholeWords(child: Text('abcd efgh')));
      expect(_linesOf(tester, 'abcd efgh'), 2);
      expect(tester.getRect(find.text('abcd efgh')).height, 40);
    });

    testWidgets('a tab label is always one line', (tester) async {
      await _inBox(
        tester,
        100,
        const WholeWords(oneLine: 0, child: Text('abcd efgh')),
      );
      expect(_linesOf(tester, 'abcd efgh'), 1);
      expect(
        tester.getRect(find.text('abcd efgh')).width,
        lessThanOrEqualTo(100.5),
      );
    });

    testWidgets('each label of the bottom bar is one line within its fifth '
        'of the bar, at large text (#2458)', (tester) async {
      usePhone(tester, textScale: 1.4);
      tester.view.physicalSize = const Size(360 * 3, 800 * 3);
      for (final code in <String>['en', 'ta']) {
        final state = AppState.test();
        state.settings.appLocale = Locale(code);
        await pumpApp(tester, state: state);
        final l10n = lookupAppLocalizations(Locale(code));
        for (final label in <String>[
          l10n.navToday,
          l10n.navDecks,
          l10n.navWords,
          l10n.navProgress,
          l10n.navSettings,
        ]) {
          final text = find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          );
          expect(text, findsOneWidget, reason: label);
          expect(tester.getSize(text).width, lessThanOrEqualTo(360 / 5));
          // Not wrapped: the box is as wide as the whole text.
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: text, matching: find.byType(RichText)),
          );
          expect(
            paragraph.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(paragraph.size.width + 0.5),
            reason: label,
          );
        }
        expect(tester.takeException(), isNull, reason: code);
      }
    });

    testWidgets('a word in a list has a line of its own where it does not '
        'fit beside its meaning', (tester) async {
      for (final (width, beside) in <(double, bool)>[
        (300, true),
        (160, false),
      ]) {
        await _inBox(
          tester,
          width,
          WordAndMeaning(
            word: const Text('abcdef'),
            meaning: const Text('ghi'),
          ),
        );
        final word = tester.getRect(find.text('abcdef'));
        final meaning = tester.getRect(find.text('ghi'));
        expect(_linesOf(tester, 'abcdef'), 1);
        expect(meaning.left >= word.right, beside, reason: '$width');
        expect(meaning.top >= word.bottom, !beside, reason: '$width');
      }
    });

    test(
      'a phrase is set smaller than a word, and a sentence smaller still',
      () {
        final word = TargetSizes.forLength('casa', 52);
        final phrase = TargetSizes.forLength('muchas gracias a todos', 52);
        final sentence = TargetSizes.forLength(
          'la casa de mi abuela tiene un jardin muy grande',
          52,
        );
        expect(word, 52);
        expect(phrase, lessThan(word));
        expect(sentence, lessThanOrEqualTo(phrase));
        final text = AppTheme.light().textTheme;
        expect(
          text.promptOf('I would like to pay the bill now').fontSize,
          lessThan(text.promptOf('house').fontSize!),
        );
      },
    );
  });

  group('what is written can be read', () {
    test('a skill\'s name keeps 4.5:1 on its card, in every theme', () {
      for (final theme in <ThemeData>[
        AppTheme.light(),
        AppTheme.dark(),
        AppTheme.light(highContrast: true),
        AppTheme.dark(highContrast: true),
      ]) {
        final card = theme.colorScheme.surfaceContainerLow;
        for (final skill in MasterySkill.values) {
          expect(
            contrastOf(skillTextInk(skill, on: card), card),
            greaterThanOrEqualTo(4.5),
            reason: '$skill, ${theme.brightness}',
          );
        }
      }
    });

    testWidgets('a chosen chip\'s label keeps 4.5:1 on its fill, in high '
        'contrast too (#2468)', (tester) async {
      for (final theme in <ThemeData>[
        AppTheme.light(),
        AppTheme.dark(),
        AppTheme.light(highContrast: true),
        AppTheme.dark(highContrast: true),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: FilterChip(
                label: const Text('Chosen'),
                selected: true,
                onSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final ink = tester
            .renderObject<RenderParagraph>(find.text('Chosen'))
            .text
            .style!
            .color!;
        expect(
          contrastOf(ink, theme.colorScheme.secondaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    testWidgets('Switch, off until profiles come, is not dimmed twice '
        '(#2469)', (tester) async {
      usePhone(tester);
      await pumpScreen(tester, const SettingsPage(), themeMode: ThemeMode.dark);
      final label = find.text(_l10n.settingsSwitchProfile);
      expect(label, findsOneWidget);
      for (final faded in tester.widgetList<Opacity>(
        find.ancestor(of: label, matching: find.byType(Opacity)),
      )) {
        expect(faded.opacity, 1);
      }
      final ink = tester
          .renderObject<RenderParagraph>(label)
          .text
          .style!
          .color!;
      expect(ink.a, 1);
    });

    test('the labels under a chart leave out what would be written over '
        'another, and keep the last (#2471)', () {
      expect(
        labelsWithRoom(<(double, double)>[(0, 30), (40, 70), (80, 110)]),
        <int>[0, 1, 2],
      );
      expect(
        labelsWithRoom(<(double, double)>[(0, 30), (60, 90), (80, 110)]),
        <int>[0, 2],
      );
      expect(labelsWithRoom(<(double, double)>[(0, 30), (10, 40)]), <int>[1]);
      expect(labelsWithRoom(const <(double, double)>[]), isEmpty);
    });
  });

  group('other meanings', () {
    test('one already in the meaning is left out (#2481)', () {
      expect(otherMeanings('excuse me; sorry', <String>['sorry']), isEmpty);
      expect(
        otherMeanings("I don't understand.", <String>[
          'I do not understand',
          'I don\u2019t understand',
        ]),
        isEmpty,
      );
      expect(otherMeanings('house', <String>['home', 'Home']), <String>[
        'home',
      ]);
    });

    test('part of a word is not the word', () {
      expect(otherMeanings('housework', <String>['house']), <String>['house']);
    });

    test('its last stop or question mark is dropped, as it is listed in a '
        'sentence', () {
      expect(otherMeanings('is that so', <String>['English?']), <String>[
        'English',
      ]);
    });
  });

  group('a letter is taught as a letter', () {
    testWidgets('it is the large line, and has no dictionary to open', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _japanese();
      final entry = state.deckById('ja-en-hiragana')!;
      final card = entry.cards.first;
      expect(newCardLabel(_l10n, state, card), _l10n.teachNewLetter);
      await pumpScreen(
        tester,
        Scaffold(
          body: TeachCard(
            card: card,
            language: entry.language,
            reading: TaughtReading.first,
          ),
        ),
        state: state,
      );
      expect(find.byType(ReadingFirst), findsNothing);
      expect(find.byIcon(Icons.menu_book_outlined), findsNothing);
      final sign = tester.getSize(find.text(card.target)).height;
      for (final latin in find.text(card.native).evaluate()) {
        expect(sign, greaterThan(latin.size!.height));
      }
    });

    testWidgets('a kanji is a character, whose meanings can be opened; a '
        'word is a word, its reading first', (tester) async {
      usePhone(tester);
      final state = await _japanese();
      final kanji = state.deckById('ja-en-kanji-1')!;
      final words = state.deckById('ja-en-words')!;
      final word = words.cards.last;
      expect(
        newCardLabel(_l10n, state, kanji.cards.first),
        _l10n.teachNewCharacter,
      );
      expect(newCardLabel(_l10n, state, word), _l10n.teachNewWord);
      for (final (entry, card, readingFirst) in <(DeckEntry, Card, bool)>[
        (kanji, kanji.cards.first, false),
        (words, word, true),
      ]) {
        await pumpScreen(
          tester,
          Scaffold(
            body: TeachCard(
              card: card,
              language: entry.language,
              reading: TaughtReading.first,
            ),
          ),
          state: state,
        );
        expect(
          find.byType(ReadingFirst),
          readingFirst ? findsOneWidget : findsNothing,
        );
        expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
      }
    });

    testWidgets('Today counts letters apart from words', (tester) async {
      usePhone(tester);
      Future<void> shown({required int fresh, required int letters}) =>
          pumpScreen(
            tester,
            Scaffold(
              body: StreakCard(
                numbers: TodayNumbers(
                  hasDecks: true,
                  due: 0,
                  bySkill: const <Skill, int>{},
                  noVoice: false,
                  streak: 1,
                  newWords: fresh,
                  newLetters: letters,
                  week: const <WeekDay>[],
                ),
              ),
            ),
          );
      await shown(fresh: 5, letters: 5);
      expect(find.text(_l10n.todayNewLetters(5)), findsOneWidget);
      expect(find.textContaining('new words'), findsNothing);
      await shown(fresh: 5, letters: 2);
      expect(find.textContaining(_l10n.todayNewWords(3)), findsOneWidget);
      expect(find.textContaining(_l10n.todayNewLetters(2)), findsOneWidget);
      await shown(fresh: 0, letters: 0);
      expect(find.text(_l10n.todayNewWords(0)), findsOneWidget);
    });

    test('another way to write its sound is a spelling, not a meaning', () {
      final state = AppState.test();
      addTearDown(state.dispose);
      const card = Card(
        id: 'ja-0001',
        deckId: 'ja-en-hiragana',
        target: 'し',
        native: 'shi',
        altNative: <String>['si'],
        pos: 'letter',
      );
      final said = similarOf(state, card).single;
      expect(said.kind, SimilarKind.spellings);
      expect(said.meanings, <String>['si']);
    });
  });

  test('a word of one letter in a script deck is a word', () async {
    final state = AppState.test(
      decks: MemoryDeckSource(const <String, String>{
        'decks/hi/hi-en-script-reading.yaml': '''
schema: 1
id: hi-en-script-reading
name: "Script reading"
language: { code: hi, iso639_3: hin, name: Hindi, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: hi-9001, target: "सा", native: "she", reading: "sā" }
  - { id: hi-9002, target: "क", native: "ka", reading: "ka" }
''',
      }),
    );
    addTearDown(state.dispose);
    await state.load();
    final cards = state.deckById('hi-en-script-reading')!.cards;
    expect(isLetterCard(state, cards.first), isFalse);
    expect(isLetterCard(state, cards.last), isTrue);
  });

  test('a letter whose meaning describes its sound is a letter', () async {
    final state = AppState.test(
      decks: MemoryDeckSource(const <String, String>{
        'decks/ko/ko-en-hangul-consonants.yaml': '''
schema: 1
id: ko-en-hangul-consonants
name: "Hangul consonants"
language: { code: ko, iso639_3: kor, name: Korean, script: hangul }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: ko-9001, target: "가", native: "ga, between the 'g' of 'go' and the 'k' of 'sky'", reading: "ga" }
''',
        'decks/vsn/vsn-en-script-reading.yaml': '''
schema: 1
id: vsn-en-script-reading
name: "Script reading"
language: { code: vsn, iso639_3: vsn, name: Vedic Sanskrit, script: devanagari }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [script]
cards:
  - { id: vsn-9001, target: "ते", native: "té, the acute, which has no sign", reading: "te" }
  - { id: vsn-9002, target: "सः", native: "he, that", reading: "saḥ" }
''',
      }),
    );
    addTearDown(state.dispose);
    await state.load();
    final hangul = state.deckById('ko-en-hangul-consonants')!.cards.single;
    final vedic = state.deckById('vsn-en-script-reading')!.cards;
    expect(isLetterCard(state, hangul), isTrue);
    expect(newCardLabel(_l10n, state, hangul), _l10n.teachNewLetter);
    expect(isLetterCard(state, vedic.first), isTrue);
    expect(isLetterCard(state, vedic.last), isFalse);
  });

  testWidgets('a typed answer\'s field keeps its focus and text as the '
      'keyboard opens and closes', (tester) async {
    usePhone(tester);
    await pumpScreen(
      tester,
      DrillPage(
        request: DrillRequest.untaught(
          'te-en-first-words',
          skill: Skill.production,
        ),
        preset: const DrillPreset(target: 'నమస్కారం'),
      ),
    );
    // The choice above the field is what comes and goes.
    expect(find.byType(InputModeChoice), findsOneWidget);
    await tester.showKeyboard(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'nama');
    final field = tester.state<EditableTextState>(find.byType(EditableText));
    for (final (inset, choice) in <(double, Matcher)>[
      (300, findsNothing),
      (0, findsOneWidget),
    ]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset * 3);
      await tester.pumpAndSettle();
      expect(find.byType(InputModeChoice), choice);
      expect(
        tester.state<EditableTextState>(find.byType(EditableText)),
        same(field),
      );
      expect(field.widget.focusNode.hasFocus, isTrue);
      expect(field.textEditingValue.text, 'nama');
    }
  });

  testWidgets('an example keeps its reading after the answer while the word '
      'has one (#2479)', (tester) async {
    usePhone(tester);
    final state = await _japanese();
    final entry = state.deckById('ja-en-words')!;
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: TaughtDetails(
            card: entry.cards.first,
            language: entry.language,
            reading: TaughtReading.always,
          ),
        ),
      ),
      state: state,
    );
    expect(find.text('watashi wa tabemasu.'), findsOneWidget);
  });

  group('the kana chart', () {
    test('has the five vowels as columns, with gaps', () {
      expect(kanaChart('あいうえおやゆよわをん'.split('')), <List<int?>>[
        <int?>[0, 1, 2, 3, 4],
        <int?>[5, null, 6, null, 7],
        <int?>[8, null, null, null, 9],
        <int?>[10, null, null, null, null],
      ]);
      expect(kanaChart('カキクケコ'.split('')), <List<int?>>[
        <int?>[0, 1, 2, 3, 4],
      ]);
      expect(kanaReading('し'), 'shi');
      expect(kanaReading('シ'), 'shi');
      expect(kanaChart(<String>['あ', '日']), isNull);
    });

    testWidgets('is what a kana topic draws, with the readings (#2477)', (
      tester,
    ) async {
      usePhone(tester, textScale: 1.4);
      final files = kindsWorld();
      const topics = 'decks/zz/zz-topics.yaml';
      files[topics] = files[topics]!.replaceFirst(
        'chars: ["ab", "cd", "ef"]',
        'chars: ["あ", "い", "う", "え", "お", "や", "ゆ", "よ"]',
      );
      final state = await kindsWorldApp(files: files);
      await pumpScreen(
        tester,
        const TopicPage(
          request: TopicRequest(language: 'zz', topicId: 'zz-letters'),
        ),
        state: state,
      );
      await tester.scrollUntilVisible(
        find.text('よ'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      double across(String sign) => tester.getCenter(find.text(sign)).dx;
      expect(across('や'), moreOrLessEquals(across('あ'), epsilon: 1));
      expect(across('ゆ'), moreOrLessEquals(across('う'), epsilon: 1));
      expect(across('よ'), moreOrLessEquals(across('お'), epsilon: 1));
      expect(across('yu'), moreOrLessEquals(across('ゆ'), epsilon: 1));
      expect(tester.takeException(), isNull);
    });
  });
}
