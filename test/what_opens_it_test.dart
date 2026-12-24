// A button that cannot be used says what opens it (#2490): a reading deck is
// learned through its passages, and a topic whose sentences wait for words
// names those words and leads to their unit.

import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/session.dart';
import 'package:fluenough/core/models/reading.dart';
import 'package:fluenough/core/tts/fixed_tts_engine.dart';
import 'package:fluenough/features/decks/deck_detail_page.dart';
import 'package:fluenough/features/decks/unit_page.dart';
import 'package:fluenough/features/drill/drill_page.dart';
import 'package:fluenough/features/drill/reading_drill.dart';
import 'package:fluenough/features/drill/reading_fixture.dart';
import 'package:fluenough/features/topics/topic_page.dart';
import 'package:fluenough/l10n/app_localizations_en.dart';
import 'package:fluenough/ui/widgets/learn_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/accessibility_shared.dart';
import 'support/harness.dart';
import 'support/kinds_course.dart';
import 'support/kinds_world.dart';

final AppLocalizationsEn _l10n = AppLocalizationsEn();

AppState _reading() => AppState.test(
  decks: readingFixtureDecks(),
  tts: FixedTtsEngine(const <String>{'bn'}),
);

const Widget _readingDeck = DeckDetailPage(deckId: readingFixtureDeckId);

/// The kinds course with a deck of two sentences, each of a word of unit 1,
/// and a topic over it.
Future<AppState> _sentences() {
  final deck = kindsDeck('zz', 'phrases', <KindsCard>[
    kindsCard(
      'zz-0701',
      'La casa.',
      'The house.',
      extra: 'bases: [{ word: "casa", ref: "zz-0001" }]',
    ),
    kindsCard(
      'zz-0702',
      'El agua.',
      'The water.',
      extra: 'bases: [{ word: "agua", ref: "zz-0002" }]',
    ),
  ]);
  return kindsWorldApp(
    files: <String, String>{
      ...kindsWorld(),
      for (final e in deck.entries)
        e.key: e.value.replaceAll('pos: "noun"', 'pos: "phrase"'),
      'decks/zz/zz-topics.yaml':
          '''
$kindsTopicsFile
  - id: "zz-sentences"
    name: { en: "House sentences" }
    kind: "other"
    level: "A1"
    decks: ["zz-phrases"]
''',
    },
  );
}

const Widget _sentencesTopic = TopicPage(
  request: TopicRequest(language: 'zz', topicId: 'zz-sentences'),
);

void main() {
  group('a reading deck', () {
    testWidgets('Learn starts its next passage, and a line says why Practice '
        'waits', (tester) async {
      usePhone(tester);
      await pumpScreen(tester, _readingDeck, state: _reading());
      expect(find.text(_l10n.deckLearnPassageFirst), findsOneWidget);
      await tester.tap(find.byType(LearnButton));
      await tester.pumpAndSettle();
      expect(find.byType(DrillPage), findsOneWidget);
      expect(find.byType(ReadingDrill), findsOneWidget);
      expect(find.text('At the shop'), findsOneWidget);
    });

    testWidgets('a passage tapped opens at its own questions', (tester) async {
      usePhone(tester);
      await pumpScreen(tester, _readingDeck, state: _reading());
      await tester.ensureVisible(find.text('Going home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Going home'));
      await tester.pumpAndSettle();
      expect(find.byType(ReadingDrill), findsOneWidget);
      expect(find.text('Going home'), findsOneWidget);
      expect(find.text('At the shop'), findsNothing);
    });

    test('a lesson on one passage asks that passage alone', () async {
      final state = _reading();
      await state.load();
      final items = state.lessonFor(
        DrillRequest.lesson(
          language: 'bn',
          deckId: readingFixtureDeckId,
          passage: 'bn-en-fixture-reading-home',
        ),
      );
      expect(items, isNotEmpty);
      expect(
        <String>{for (final i in items) (i.card as QuestionCard).passage.id},
        <String>{'bn-en-fixture-reading-home'},
      );
    });
  });

  group('a topic with nothing to drill yet', () {
    testWidgets('names the words to learn first and opens their unit', (
      tester,
    ) async {
      usePhone(tester);
      await pumpScreen(tester, _sentencesTopic, state: await _sentences());
      expect(find.text(_l10n.learnTheseFirst('casa, agua')), findsOneWidget);
      expect(find.text(_l10n.topicNothingToDrill), findsNothing);
      await tester.tap(find.text(_l10n.learnFirstOpenUnit(1)));
      await tester.pumpAndSettle();
      expect(find.byType(UnitPage), findsOneWidget);
    });
  });

  group('at 1.4x text, light and dark', () {
    screen('a reading deck', (tester, mode) async {
      await pumpScreen(
        tester,
        _readingDeck,
        state: _reading(),
        themeMode: mode,
      );
    });
    screen('a topic waiting for words', (tester, mode) async {
      await pumpScreen(
        tester,
        _sentencesTopic,
        state: await _sentences(),
        themeMode: mode,
      );
    });
  });
}
