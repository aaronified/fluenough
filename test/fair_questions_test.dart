// A question never shows its own answer, never has two right answers of which
// one is marked wrong, and says what a right answer left out (#2389, #2391 to
// #2397).

import 'dart:math';

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/core/grading/answer_grader.dart';
import 'package:fluenough/core/grading/romanised.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/models/romanisation.dart';
import 'package:fluenough/core/scheduling/session_queue.dart';
import 'package:fluenough/features/drill/choice_drill.dart';
import 'package:fluenough/features/drill/drill_session.dart';
import 'package:fluenough/features/drill/grammar_drill.dart';
import 'package:fluenough/features/drill/match_drill.dart';
import 'package:fluenough/features/drill/rearrange_drill.dart';
import 'package:fluenough/features/drill/typed_drill.dart';
import 'package:fluenough/ui/script_name.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

String _deck(String id, String language, String cards) =>
    '''
schema: 1
id: $id
name: "$id"
kind: vocab
language: $language
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
$cards''';

const String _spanish =
    '{ code: es, iso639_3: spa, name: Spanish, script: latin, tts: es-ES }';
const String _telugu =
    '{ code: te, iso639_3: tel, name: Telugu, script: telugu, tts: te-IN }';
const String _japanese =
    '{ code: ja, iso639_3: jpn, name: Japanese, script: japanese, tts: ja-JP }';
const String _mandarin =
    '{ code: zh, iso639_3: cmn, name: Mandarin Chinese, '
    'script: han_simplified, tts: zh-CN }';

const String _milk = '''
  - { id: te-ID-1, target: "పలు", native: "many", reading: "palu" }
  - { id: te-ID-2, target: "పాలు", native: "milk", reading: "pālu" }
  - { id: te-ID-3, target: "నీరు", native: "water", reading: "nīru" }
''';

const String _teluguVerb =
    '''
schema: 1
id: te-en-grammar-fixture
name: "Fixture verb"
kind: grammar
language: $_telugu
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
pattern:
  name: "Present"
  slot_name: "person"
  slots: ["నేను", "మేము"]
  prompt: "{lemma} ({gloss}), {slot}"
  entries:
    - lemma: "తినడం"
      key: "tinadam"
      gloss: "to eat"
      forms: { "నేను": "తింటాను", "మేము": "తింటాము" }
''';

Future<AppState> _state() async {
  final state = AppState.test(
    decks: MemoryDeckSource(<String, String>{
      'decks/es/es-fixture-questions.yaml': _deck(
        'es-fixture-questions',
        _spanish,
        '''
  - { id: es-fixture-0001, target: "quién", native: "who" }
  - { id: es-fixture-0002, target: "quiénes", native: "who" }
  - { id: es-fixture-0003, target: "dónde", native: "where" }
  - { id: es-fixture-0004, target: "cómo", native: "how" }
  - { id: es-fixture-0005, target: "cuándo", native: "when" }
  - { id: es-fixture-0006, target: "irse", native: "to go, to leave" }
  - { id: es-fixture-0007, target: "marcharse", native: "to leave" }
''',
      ),
      'decks/te/te-fixture-words.yaml': _deck(
        'te-fixture-words',
        _telugu,
        _milk.replaceAll('ID', 'fixture-1'),
      ),
      'decks/te/te-fixture-sound-differences.yaml': _deck(
        'te-fixture-sound-differences',
        _telugu,
        _milk.replaceAll('ID', 'fixture-2'),
      ),
      'decks/te/te-fixture-sound-differences-sentences.yaml': _deck(
        'te-fixture-sound-differences-sentences',
        _telugu,
        _milk.replaceAll('ID', 'fixture-3'),
      ),
      'decks/te/te-en-grammar-fixture.yaml': _teluguVerb,
      'decks/ja/ja-fixture-letters.yaml': _deck(
        'ja-fixture-letters',
        _japanese,
        '''
  - { id: ja-fixture-0001, target: "き", native: "the sound ki", reading: "ki", pos: letter }
  - { id: ja-fixture-0002, target: "ち", native: "the sound chi", reading: "chi", pos: letter }
  - { id: ja-fixture-0003, target: "し", native: "the sound shi", reading: "shi", pos: letter }
  - { id: ja-fixture-0004, target: "あ", native: "the sound a", reading: "a", pos: letter }
''',
      ),
      'decks/zh/zh-fixture-phrases.yaml': _deck(
        'zh-fixture-phrases',
        _mandarin,
        '''
  - { id: zh-fixture-0001, target: "我听不懂。", native: "I don't understand.", reading: "wǒ tīng bu dǒng.", pos: phrase, words: ["我", "听不懂"] }
  - { id: zh-fixture-0002, target: "请说", native: "please speak", reading: "qǐngshuō", pos: phrase, words: ["请", "说"] }
''',
      ),
    }),
  );
  await state.load();
  addTearDown(state.dispose);
  return state;
}

Card _card(AppState state, String deck, String target) =>
    state.deckById(deck)!.cards.firstWhere((c) => c.target == target);

DrillSession _ask(
  AppState state,
  Card card,
  DrillMode mode, {
  Ask ask = Ask.own,
  InputMode? inputMode,
  List<SessionItem> group = const <SessionItem>[],
  int seed = 1,
}) {
  final item = SessionItem(card: card, mode: mode, state: null);
  final session = DrillSession(
    state: state,
    items: <SessionItem>[item.askedAs(ask, group: group)],
    inputMode: inputMode,
    random: Random(seed),
  );
  addTearDown(session.dispose);
  return session;
}

void main() {
  group('the prompt is never the answer', () {
    test('a question that chooses the word shows its meaning, whichever skill '
        'it counts for', () async {
      final card = _card(await _state(), 'es-fixture-questions', 'dónde');
      for (final mode in <DrillMode>[
        DrillMode.recognition,
        DrillMode.production,
      ]) {
        expect(Ask.chooseWord.promptOf(card, mode), 'where');
      }
      expect(Ask.chooseMeaning.promptOf(card, DrillMode.recognition), 'dónde');
    });

    testWidgets('the meaning a word is chosen by is sized by its own length, '
        'not the word\'s (#2453)', (tester) async {
      usePhone(tester);
      final state = await _state();
      final session = _ask(
        state,
        _card(state, 'zh-fixture-phrases', '我听不懂。'),
        DrillMode.recognition,
        ask: Ask.chooseWord,
      );
      await pumpScreen(
        tester,
        ChoiceDrill(session: session, onClose: () {}),
        state: state,
      );
      final prompt = find.text('I don\'t understand.');
      expect(
        tester.widget<Text>(prompt).style!.fontSize,
        lessThan(
          Theme.of(tester.element(prompt)).textTheme.displaySmall!.fontSize!,
        ),
      );
    });

    testWidgets('a letter\'s reading waits for the answer', (tester) async {
      usePhone(tester);
      final state = await _state();
      final card = _card(state, 'ja-fixture-letters', 'き');
      final session = _ask(
        state,
        card,
        DrillMode.recognition,
        ask: Ask.chooseMeaning,
      );
      await pumpScreen(
        tester,
        ListenableBuilder(
          listenable: session,
          builder: (context, _) =>
              ChoiceDrill(session: session, onClose: () {}),
        ),
        state: state,
      );
      expect(find.text('ki'), findsNothing);
      session.pick(session.options.firstWhere(session.isRight));
      await tester.pumpAndSettle();
      expect(find.text('ki'), findsWidgets);
    });

    testWidgets('nor is it beside the letters to choose or to match', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state();
      final cards = state.deckById('ja-fixture-letters')!.cards;
      final choosing = _ask(
        state,
        cards.first,
        DrillMode.production,
        ask: Ask.chooseWord,
      );
      await pumpScreen(
        tester,
        ChoiceDrill(session: choosing, onClose: () {}),
        state: state,
      );
      for (final card in cards) {
        expect(find.text(card.reading!), findsNothing);
      }

      final group = <SessionItem>[
        for (final card in cards)
          SessionItem(card: card, mode: DrillMode.recognition, state: null),
      ];
      final matching = _ask(
        state,
        cards.first,
        DrillMode.recognition,
        ask: Ask.matchPairs,
        group: group,
      );
      await pumpScreen(
        tester,
        MatchDrill(session: matching, onClose: () {}),
        state: state,
      );
      for (final card in cards) {
        expect(find.text(card.reading!), findsNothing);
      }
    });
  });

  group('two words of one meaning', () {
    test('are never offered together', () async {
      final state = await _state();
      for (final (target, other) in <(String, String)>[
        ('quién', 'quiénes'),
        ('irse', 'marcharse'),
        ('marcharse', 'irse'),
      ]) {
        final card = _card(state, 'es-fixture-questions', target);
        for (final ask in <Ask>[Ask.chooseWord, Ask.chooseMeaning]) {
          for (var seed = 0; seed < 8; seed++) {
            final session = _ask(
              state,
              card,
              DrillMode.production,
              ask: ask,
              seed: seed,
            );
            expect(
              session.options.map((c) => c.target),
              isNot(contains(other)),
            );
            expect(session.options, contains(card));
          }
        }
      }
    });

    test('are never matched together, and are asked one by one', () async {
      final state = await _state();
      List<Ask> asks(List<String> targets) => <Ask>[
        for (final item in reviewAsks(<SessionItem>[
          for (final target in targets)
            SessionItem(
              card: _card(state, 'es-fixture-questions', target),
              mode: DrillMode.recognition,
              state: null,
            ),
        ], canChoose: (_) => true))
          item.ask,
      ];
      expect(asks(<String>['irse', 'dónde', 'cómo', 'cuándo']), <Ask>[
        Ask.matchPairs,
      ]);
      // "to leave" is one of the meanings of "to go, to leave".
      for (final pair in <List<String>>[
        <String>['irse', 'marcharse'],
        <String>['marcharse', 'irse'],
      ]) {
        expect(
          asks(<String>[...pair, 'dónde', 'cómo']),
          everyElement(Ask.chooseMeaning),
        );
      }
    });

    test(
      'either is right when typed, and a word of another meaning is not',
      () async {
        final state = await _state();
        final who = _card(state, 'es-fixture-questions', 'quién');
        final session = _ask(state, who, DrillMode.production)
          ..check('quiénes');
        expect(session.answer!.graded!.outcome, AnswerOutcome.exact);
        expect(session.answer!.graded!.matched, 'quién');
        expect(session.answer!.grade, 5);

        final wrong = _ask(state, who, DrillMode.production)..check('dónde');
        expect(wrong.answer!.graded!.outcome, AnswerOutcome.wrong);

        // "to leave" says less than "to go, to leave", which irse means.
        final leave = _card(state, 'es-fixture-questions', 'marcharse');
        final wider = _ask(state, leave, DrillMode.production)..check('irse');
        expect(wider.answer!.graded!.outcome, AnswerOutcome.exact);
        final go = _card(state, 'es-fixture-questions', 'irse');
        final narrower = _ask(state, go, DrillMode.production)
          ..check('marcharse');
        expect(narrower.answer!.graded!.outcome, AnswerOutcome.wrong);
      },
    );
  });

  group('Latin letters', () {
    test('a vowel length left out is right with a word about it, and wrong in '
        'the unit that teaches it', () async {
      final state = await _state();
      DrillSession milk(String deck) => _ask(
        state,
        _card(state, deck, 'పాలు'),
        DrillMode.production,
        inputMode: InputMode.translit,
      );
      final plain = milk('te-fixture-words')..check('palu');
      expect(plain.answer!.graded!.outcome, AnswerOutcome.exact);
      expect(plain.answer!.marksOff, MarksOff.length);

      final taught = milk('te-fixture-sound-differences')..check('palu');
      expect(taught.answer!.graded!.outcome, AnswerOutcome.wrong);
      expect(taught.answer!.marksOff, MarksOff.length);

      final sentence = milk('te-fixture-sound-differences-sentences')
        ..check('palu');
      expect(sentence.answer!.graded!.outcome, AnswerOutcome.wrong);

      for (final typed in <String>['pālu', 'paalu']) {
        final right = milk('te-fixture-sound-differences')..check(typed);
        expect(right.answer!.graded!.outcome, AnswerOutcome.exact);
        expect(right.answer!.marksOff, isNull);
      }
    });

    test('a pinyin tone is typed as its mark or its number', () {
      final pinyin = RomanisedSpelling(null, language: 'zh');
      const readings = <String>['nǐ hǎo'];
      for (final typed in <String>['nǐ hǎo', 'ni3 hao3', 'ni3hao3']) {
        expect(pinyin.grade(typed, readings).outcome, AnswerOutcome.exact);
        expect(pinyin.marksOff(typed, readings), isNull);
      }
      for (final typed in <String>['ni hao', 'ni2 hao3', 'ní hǎo']) {
        expect(pinyin.grade(typed, readings).outcome, AnswerOutcome.exact);
        expect(pinyin.marksOff(typed, readings), MarksOff.tone);
      }
    });

    test('a macron and a doubled vowel are one long vowel', () {
      final hepburn = RomanisedSpelling(
        const Romanisation(
          language: 'ja',
          scheme: 'Hepburn, unmarked',
          equivalents: <List<String>>[
            <String>['shi', 'si'],
          ],
        ),
      );
      for (final (typed, reading) in <(String, String)>[
        ('ojīsan', 'ojiisan'),
        ('ojiisan', 'ojiisan'),
        ('arigatō', 'arigatou'),
        ('obāsan', 'obaasan'),
        ('sensē', 'sensei'),
      ]) {
        final graded = hepburn.grade(typed, <String>[reading]);
        expect(graded.outcome, AnswerOutcome.exact, reason: typed);
        expect(hepburn.marksOff(typed, <String>[reading]), isNull);
      }
      expect(
        hepburn.grade('obasan', <String>['obaasan']).outcome,
        isNot(AnswerOutcome.exact),
      );
    });

    testWidgets('typed where the script is wanted, they are not a mistake', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state();
      final card = _card(state, 'te-fixture-words', 'పాలు');
      final session = _ask(
        state,
        card,
        DrillMode.production,
        inputMode: InputMode.script,
      );
      await pumpScreen(
        tester,
        ListenableBuilder(
          listenable: session,
          builder: (context, _) => TypedDrill(session: session, onClose: () {}),
        ),
        state: state,
      );
      session.check('pālu');
      await tester.pumpAndSettle();
      final l10n = l10nOf(tester);
      expect(session.phase, DrillPhase.prompt);
      expect(session.answer, isNull);
      expect(state.progress.log, isEmpty);
      expect(
        find.text(l10n.drillWrongLetters(l10n.scriptNameOr('telugu', ''))),
        findsOneWidget,
      );

      session.check('పాలు');
      expect(session.answer!.graded!.outcome, AnswerOutcome.exact);
    });

    testWidgets('nor in a grammar question, which says so', (tester) async {
      usePhone(tester);
      final state = await _state();
      final card = _card(state, 'te-en-grammar-fixture', 'తింటాను');
      final session = _ask(
        state,
        card,
        DrillMode.grammar,
        inputMode: InputMode.script,
      );
      await pumpScreen(
        tester,
        ListenableBuilder(
          listenable: session,
          builder: (context, _) =>
              GrammarDrill.live(session: session, onClose: () {}),
        ),
        state: state,
      );
      final l10n = l10nOf(tester);
      final wrongLetters = find.text(
        l10n.drillWrongLetters(l10n.scriptNameOr('telugu', '')),
      );
      await tester.enterText(find.byType(TextField), 'tintanu');
      await tester.pump();
      expect(wrongLetters, findsNothing);
      await tester.tap(find.text(l10n.drillCheck));
      await tester.pumpAndSettle();
      expect(session.answer, isNull);
      expect(state.progress.log, isEmpty);
      expect(wrongLetters, findsOneWidget);

      await tester.enterText(find.byType(TextField), 'తింటాను');
      await tester.pump();
      await tester.tap(find.text(l10n.drillCheck));
      await tester.pumpAndSettle();
      expect(session.answer!.graded!.outcome, AnswerOutcome.exact);
      expect(wrongLetters, findsNothing);
    });

    test(
      'the example of how to type is never the answer, nor nearly',
      () async {
        final state = await _state();
        final session = _ask(
          state,
          _card(state, 'te-fixture-words', 'పాలు'),
          DrillMode.production,
          inputMode: InputMode.translit,
        );
        // పలు, the deck's first word, is typed palu, as milk may be.
        expect(session.exampleReading, 'niru');
      },
    );
  });

  group('words put in order in Latin letters', () {
    testWidgets('are the reading\'s own words, however many the script has', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state();
      final session = _ask(
        state,
        _card(state, 'zh-fixture-phrases', '我听不懂。'),
        DrillMode.production,
        ask: Ask.rearrange,
        inputMode: InputMode.translit,
      );
      expect(session.answerWords, <String>['wǒ', 'tīng', 'bu', 'dǒng', '.']);
      for (final word in session.answerWords) {
        session.place(session.tiles.indexOf(word));
      }
      session.checkOrder();
      expect(session.answer!.graded!.outcome, AnswerOutcome.exact);
    });

    testWidgets('Latin letters are not offered where the reading is one word', (
      tester,
    ) async {
      usePhone(tester);
      final state = await _state();
      final session = _ask(
        state,
        _card(state, 'zh-fixture-phrases', '请说'),
        DrillMode.production,
        ask: Ask.rearrange,
        inputMode: InputMode.translit,
      );
      await pumpScreen(
        tester,
        RearrangeDrill(session: session, onClose: () {}),
        state: state,
      );
      expect(session.rearrangesReading, isFalse);
      expect(find.text(l10nOf(tester).drillInputTranslit), findsNothing);
    });
  });
}
