// A learner who chose only a course's second script is taught and quizzed in
// it (#2418): the new-word card whose reading leads, the options, the answer
// banner and the base words, not only the word of a review card.

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/scheduling/session_queue.dart';
import 'package:fluenough/features/decks/card_bases.dart';
import 'package:fluenough/features/drill/choice_drill.dart';
import 'package:fluenough/features/drill/drill_session.dart';
import 'package:fluenough/features/drill/taught_details.dart'
    show TaughtReading;
import 'package:fluenough/features/drill/teach_card.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

const Map<String, String> _course = <String, String>{
  'decks/hi/hi-en-words.yaml': '''
schema: 1
id: hi-en-words
name: "Words"
language: { code: hi, iso639_3: hin, name: Hindustani, script: devanagari, scripts: [devanagari, perso_arabic] }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - { id: hi-en-words-0001, target: "धान", target_scripts: { perso_arabic: "دھان" }, native: "rice plant", reading: "dhān" }
  - { id: hi-en-words-0002, target: "पल", target_scripts: { perso_arabic: "پل" }, native: "moment", reading: "pal" }
  - { id: hi-en-words-0003, target: "किताब", target_scripts: { perso_arabic: "کتاب" }, native: "book", reading: "kitāb" }
  - { id: hi-en-words-0004, target: "पानी", target_scripts: { perso_arabic: "پانی" }, native: "water", reading: "pānī" }
  - { id: hi-en-words-0005, target: "फल", native: "fruit", reading: "phal" }
  - { id: hi-en-words-0006, target: "घर", native: "house", reading: "ghar" }
  - id: hi-en-words-0007
    target: "किताबें"
    target_scripts: { perso_arabic: "کتابیں" }
    native: "books"
    reading: "kitābēṁ"
    bases:
      - { word: "किताबें", ref: hi-en-words-0003 }
  - id: hi-en-words-0008
    target: "मेरी"
    target_scripts: { perso_arabic: "میری" }
    native: "my"
    reading: "mērī"
    bases:
      - { word: "मेरी", base: "मेरा", reading: "mērā", meaning: "my" }
''',
};

Future<AppState> _learner(Set<String> scripts) async {
  final state = AppState.test(
    decks: MemoryDeckSource(_course),
    settings: SettingsNotifier(
      spokenLanguages: const <String>['en'],
      learningLanguages: const <String>['hi'],
      learningChosen: true,
      scriptsLearned: <String, Set<String>>{'hi': scripts},
    ),
  );
  addTearDown(state.dispose);
  await state.load();
  return state;
}

void main() {
  testWidgets('a new-word card that leads with the reading writes the word '
      'in the script chosen', (tester) async {
    usePhone(tester);
    final state = await _learner(<String>{'perso_arabic'});
    final deck = state.deckById('hi-en-words')!;
    await pumpScreen(
      tester,
      Scaffold(
        body: TeachCard(
          card: deck.cards.first,
          language: deck.language,
          reading: TaughtReading.first,
        ),
      ),
      state: state,
    );
    expect(find.text('دھان'), findsOneWidget);
    expect(find.text('धान'), findsNothing);
  });

  testWidgets('a wrong pick is answered in the script chosen', (tester) async {
    usePhone(tester);
    final state = await _learner(<String>{'perso_arabic'});
    final deck = state.deckById('hi-en-words')!;
    final session = DrillSession(
      state: state,
      items: <SessionItem>[
        SessionItem(
          card: deck.cards.first,
          mode: DrillMode.production,
          state: null,
          ask: Ask.chooseWord,
        ),
      ],
    );
    addTearDown(session.dispose);
    session.pick(session.options.firstWhere((o) => !session.isRight(o)));
    await pumpScreen(
      tester,
      ChoiceDrill(session: session, onClose: () {}),
      state: state,
    );
    expect(find.textContaining('دھان', findRichText: true), findsWidgets);
    expect(find.textContaining('धान', findRichText: true), findsNothing);
  });

  test('the options of a word are words in the script chosen', () async {
    final state = await _learner(<String>{'perso_arabic'});
    final card = state.deckById('hi-en-words')!.cards.first;
    final pool = state.choicePool(card, Ask.chooseWord).map((c) => c.target);
    expect(pool, containsAll(<String>['पल', 'किताब', 'पानी']));
    expect(pool, isNot(contains('फल')));
    expect(pool, isNot(contains('घर')));

    // A Devanagari reader is offered every word.
    final other = await _learner(<String>{'devanagari'});
    expect(
      other.choicePool(card, Ask.chooseWord).map((c) => c.target),
      containsAll(<String>['फल', 'घर']),
    );
  });

  test('a base word is written in the script chosen, or by its reading where '
      'the course has no spelling', () async {
    final state = await _learner(<String>{'perso_arabic'});
    final deck = state.deckById('hi-en-words')!;
    final book = basesOf(state, deck.cards[6], deck.language).single;
    expect((book.base, book.reading), ('کتاب', 'kitāb'));
    final my = basesOf(state, deck.cards[7], deck.language).single;
    expect((my.base, my.reading), ('mērā', null));

    final other = await _learner(<String>{'devanagari'});
    expect(basesOf(other, deck.cards[7], deck.language).single.base, 'मेरा');
  });
}
