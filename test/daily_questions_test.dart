// The daily questions (#519): written from card data, the weakest first, the
// same for every reviewer; answered Yes, No or flagged; counted per day with
// what is left waiting for tomorrow; sent by mail like a review, one file per
// language, marked sent only once a mail app takes them.
//
// The words are made up (AGENTS.md: tests check behaviour).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluenough/app/app_info.dart';
import 'package:fluenough/app/app_state.dart';
import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/deck_downloads.dart';
import 'package:fluenough/app/downloaded_decks.dart';
import 'package:fluenough/core/decks/deck_fetch.dart';
import 'package:fluenough/app/links.dart';
import 'package:fluenough/app/mail_share.dart';
import 'package:fluenough/app/reviewing.dart';
import 'package:fluenough/app/settings.dart';
import 'package:fluenough/core/data/deck_parser.dart';
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/models/deck.dart';
import 'package:fluenough/core/review/question_generator.dart';
import 'package:fluenough/core/review/question_log.dart';
import 'package:fluenough/core/review/questions_file.dart';
import 'package:fluenough/core/review/review_file.dart';
import 'package:fluenough/core/review/deck_review.dart' show DeckReview;
import 'package:fluenough/core/review/rater_code.dart';
import 'package:fluenough/core/review/review_question.dart';
import 'package:fluenough/core/review/review_queue.dart';
import 'package:fluenough/core/review/facets.dart';
import 'package:fluenough/features/review/facet_labels.dart';
import 'package:fluenough/features/review/daily_questions.dart';
import 'package:fluenough/features/review/daily_questions_page.dart';
import 'package:fluenough/features/review/reviews_to_send_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'support/deck_remote.dart';
import 'support/harness.dart';
import 'support/review_fixture.dart';

const LanguageInfo _xx = LanguageInfo(
  code: 'xx',
  iso639_3: 'xxx',
  name: 'Xish',
);
const LanguageInfo _yy = LanguageInfo(
  code: 'yy',
  iso639_3: 'yyy',
  name: 'Yish',
);
const LanguageInfo _en = LanguageInfo(
  code: 'en',
  iso639_3: 'eng',
  name: 'English',
);

Deck _deck(
  String id,
  List<Card> cards, {
  LanguageInfo language = _xx,
  List<String> tags = const <String>[],
  Map<String, List<String>> checkedBy = const <String, List<String>>{},
  Map<String, List<String>> verified = const <String, List<String>>{},
}) => Deck(
  id: id,
  name: id,
  kind: DeckKind.vocab,
  language: language,
  native: _en,
  license: 'CC0-1.0',
  cards: cards,
  tags: tags,
  checkedBy: checkedBy,
  verified: verified,
);

Card _card(
  String id,
  String target, {
  String native = 'a thing',
  String? reading,
  List<CardExample> examples = const <CardExample>[],
  List<CardItem> confusables = const <CardItem>[],
  String? audio,
  MediaCredit? audioCredit,
  bool practiceOnly = false,
  String? ipa,
  String? register,
  List<CardNote> notes = const <CardNote>[],
}) => Card(
  id: id,
  deckId: 'xx-en-deck',
  target: target,
  native: native,
  reading: reading,
  ipa: ipa,
  register: register,
  notes: notes,
  examples: examples,
  confusables: confusables,
  audio: audio,
  audioCredit: audioCredit,
  practiceOnly: practiceOnly,
);

List<String> _ids(List<ReviewQuestion> questions) => <String>[
  for (final q in questions) q.id,
];

void main() {
  group('the questions are written from card data, weakest first', () {
    test(
      'unverified data comes before Wiktionary data, then in deck order',
      () {
        final questions = generateQuestions(<Deck>[
          _deck('xx-en-deck', <Card>[
            _card(
              'xx-0001',
              'blorp',
              examples: const <CardExample>[
                CardExample(
                  target: 'blorp zan',
                  native: 'a zan of blorp',
                  source: 'https://en.wiktionary.org/wiki/blorp',
                ),
                CardExample(target: 'zan blorp', native: 'blorp of zan'),
              ],
            ),
            _card('xx-0002', 'quint'),
          ]),
        ]);
        expect(_ids(questions), <String>[
          'xx-0001|meaning',
          'xx-0001|example:${pointHash('zan blorp')}',
          'xx-0002|meaning',
          'xx-0001|example:${pointHash('blorp zan')}',
        ]);
        expect(questions.map((q) => q.weakness), <int>[0, 0, 0, 1]);
      },
    );

    test('a Tatoeba example is semi-verified too', () {
      final questions = generateQuestions(<Deck>[
        _deck('xx-en-deck', <Card>[
          _card(
            'xx-0001',
            'blorp',
            examples: const <CardExample>[
              CardExample(
                target: 'blorp zan',
                native: 'a zan of blorp',
                source: 'https://tatoeba.org/en/sentences/show/1',
              ),
            ],
          ),
        ]),
      ]);
      expect(questions.last.kind, QuestionKind.example);
      expect(questions.last.weakness, 1);
    });

    test('a card asks about two examples at most, and names each by its text '
        'so that reordering does not change the question', () {
      const a = CardExample(target: 'aa aa', native: 'one');
      const b = CardExample(target: 'bb bb', native: 'two');
      const c = CardExample(target: 'cc cc', native: 'three');
      List<String> examplePoints(List<CardExample> examples) => <String>[
        for (final q in generateQuestions(<Deck>[
          _deck('xx-en-deck', <Card>[
            _card('xx-0001', 'blorp', examples: examples),
          ]),
        ]))
          if (q.kind == QuestionKind.example) q.point,
      ];
      final first = examplePoints(<CardExample>[a, b, c]);
      expect(first, hasLength(maxExamplesAsked));
      expect(examplePoints(<CardExample>[b, a, c]).toSet(), first.toSet());
    });

    test('a point the card lists as verified is not asked again; the rest '
        'of the card still is', () {
      final questions = generateQuestions(<Deck>[
        _deck(
          'xx-en-deck',
          <Card>[
            _card(
              'xx-0001',
              'blorp',
              examples: const <CardExample>[
                CardExample(target: 'blorp zan', native: 'a zan of blorp'),
                CardExample(target: 'zan blorp', native: 'blorp of zan'),
              ],
              confusables: const <CardItem>[CardItem(id: 'c1', word: 'blorb')],
              audio: 'decks/xx/audio/xx-0001.opus',
            ),
            _card('xx-0002', 'quint'),
          ],
          verified: <String, List<String>>{
            'xx-0001': <String>[
              'meaning',
              'example:${pointHash('blorp zan')}',
              'confusable:c1',
            ],
          },
        ),
      ]);
      expect(
        _ids(questions),
        containsAll(<String>[
          'xx-0001|example:${pointHash('zan blorp')}',
          'xx-0001|sound',
          'xx-0002|meaning',
        ]),
      );
      expect(_ids(questions), isNot(contains('xx-0001|meaning')));
      expect(
        _ids(questions),
        isNot(contains('xx-0001|example:${pointHash('blorp zan')}')),
      );
      expect(_ids(questions), isNot(contains('xx-0001|confusable:c1')));
    });

    test('the parser reads verified from a single file, and a core and its '
        'layer give the union', () {
      final single = DeckParser.parse('''
schema: 1
id: es-en-probe
name: Probe
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
cards:
  - id: es-0001
    target: "perro"
    native: "dog"
    verified: ["meaning", "sound"]
  - id: es-0002
    target: "gato"
    native: "cat"
''', source: 'es-en-probe.yaml');
      expect(single.verified, <String, List<String>>{
        'es-0001': <String>['meaning', 'sound'],
      });
      const fixtures = 'test/fixtures/b1/appendix-a/zz';
      final core = File('$fixtures/zz-home.yaml').readAsStringSync();
      final layer = File('$fixtures/en/zz-en-home.yaml').readAsStringSync();
      final merged = mergeLayer(
        DeckParser.parseCore(
          core.replaceFirst(
            '    pos: "noun"\n',
            '    pos: "noun"\n    verified: ["sound", "meaning"]\n',
          ),
          source: 'zz-home.yaml',
        ),
        DeckParser.parseLayer(
          layer.replaceFirst(
            '    wiktionary: true\n',
            '    wiktionary: true\n    verified: ["meaning"]\n',
          ),
          source: 'zz-en-home.yaml',
        ),
        source: 'zz-en-home.yaml',
      );
      expect(merged.verified['zz-9001'], <String>['sound', 'meaning']);
    });

    test('a card two reviewers signed off is not asked about; one sign-off '
        'makes its data semi-verified', () {
      final questions = generateQuestions(<Deck>[
        _deck(
          'xx-en-deck',
          <Card>[
            _card('xx-0001', 'blorp'),
            _card('xx-0002', 'quint'),
            _card('xx-0003', 'wend'),
          ],
          checkedBy: const <String, List<String>>{
            'xx-0001': <String>['FL-7K3M-Q9TD-6', 'FL-0000-0000-0'],
            'xx-0002': <String>['FL-7K3M-Q9TD-6'],
          },
        ),
      ]);
      expect(_ids(questions), <String>['xx-0003|meaning', 'xx-0002|meaning']);
    });

    test(
      'offensive decks, generated cards and repeated cards are left out',
      () {
        final questions = generateQuestions(<Deck>[
          _deck(
            'xx-en-rude',
            <Card>[_card('xx-0090', 'snarf')],
            tags: const <String>['offensive'],
          ),
          _deck('xx-en-deck', <Card>[
            _card('xx-0001', 'blorp'),
            _card('xx-0002', 'quint', practiceOnly: true),
          ]),
          _deck('xx-en-again', <Card>[_card('xx-0001', 'blorp')]),
        ]);
        expect(_ids(questions), <String>['xx-0001|meaning']);
      },
    );

    test('a confusable that names a card is asked about by that card\'s '
        'word, and each is a question of its own', () {
      final questions = generateQuestions(<Deck>[
        _deck('xx-en-deck', <Card>[
          _card(
            'xx-0001',
            'blorp',
            confusables: const <CardItem>[
              CardItem(id: 'c1', ref: 'xx-0002'),
              CardItem(id: 'c2', word: 'blorb', reading: 'blorb', text: 'x'),
            ],
          ),
          _card('xx-0002', 'quint', reading: 'kwint', native: 'a quint'),
        ]),
      ]);
      final confusables = questions
          .where((q) => q.kind == QuestionKind.confusable)
          .toList();
      expect(_ids(confusables), <String>[
        'xx-0001|confusable:c1',
        'xx-0001|confusable:c2',
      ]);
      expect(confusables.first.shown, 'quint');
      expect(confusables.first.shownReading, 'kwint');
      expect(confusables.first.shownMeaning, 'a quint');
    });

    test('a recording can only be confirmed or flagged: there is no No, and '
        'only a card with a recording is asked', () {
      final questions = generateQuestions(<Deck>[
        _deck('xx-en-deck', <Card>[
          _card('xx-0001', 'blorp', audio: 'audio/xx-0001.opus'),
          _card('xx-0002', 'quint'),
        ]),
      ]);
      final sounds = questions.where((q) => q.kind == QuestionKind.sound);
      expect(_ids(sounds.toList()), <String>['xx-0001|sound']);
      expect(QuestionKind.sound.answers, <QuestionAnswer>[
        QuestionAnswer.yes,
        QuestionAnswer.flag,
      ]);
      expect(QuestionKind.meaning.answers, <QuestionAnswer>[
        QuestionAnswer.yes,
        QuestionAnswer.no,
      ]);
    });

    test('what was answered or put off is not asked again', () {
      final decks = <Deck>[
        _deck('xx-en-deck', <Card>[
          _card('xx-0001', 'blorp'),
          _card('xx-0002', 'quint'),
        ]),
      ];
      expect(
        _ids(generateQuestions(decks, skip: <String>{'xx-0001|meaning'})),
        <String>['xx-0002|meaning'],
      );
    });

    test('a picture proposal is a question that pins its file', () {
      final questions = generateQuestions(
        <Deck>[
          _deck('xx-en-deck', <Card>[_card('xx-0001', 'blorp')]),
        ],
        images: const <ImageProposal>[
          ImageProposal(
            language: 'xx',
            card: 'xx-0001',
            file: 'Blorp.jpg',
            credit: 'A. Maker',
            license: 'CC-BY-SA-4.0',
          ),
          ImageProposal(language: 'xx', card: 'xx-0404', file: 'Lost.jpg'),
        ],
      );
      final image = questions.singleWhere((q) => q.kind == QuestionKind.image);
      expect(image.id, 'xx-0001|image:Blorp.jpg');
      expect(image.shownMeaning, 'A. Maker · CC-BY-SA-4.0');
    });

    test('every reviewer is asked the same questions in the same order', () {
      List<String> ask() => _ids(
        generateQuestions(<Deck>[
          _deck('xx-en-deck', <Card>[
            _card('xx-0001', 'blorp'),
            _card('xx-0002', 'quint'),
          ]),
          _deck('yy-en-deck', <Card>[_card('yy-0001', 'zorb')], language: _yy),
        ]),
      );
      expect(ask(), ask());
    });

    test('an example is named by a hash that is the standard FNV-1a', () {
      expect(pointHash('a'), 'e40c292c');
      expect(pointHash('foobar'), 'bf9cf968');
      expect(pointHash('  a '), pointHash('a'));
    });
  });

  group('the answers kept on the phone', () {
    const question = ReviewQuestion(
      language: 'xx',
      card: 'xx-0001',
      kind: QuestionKind.meaning,
      point: 'meaning',
      word: 'blorp',
      weakness: 0,
    );
    const example = ReviewQuestion(
      language: 'xx',
      card: 'xx-0001',
      kind: QuestionKind.example,
      point: 'example:0000abcd',
      word: 'blorp',
      weakness: 0,
    );

    test('answering twice keeps the last answer, and a reason must be one '
        'the question knows', () {
      final log = const QuestionLog()
          .answer(question, QuestionAnswer.no, '2026-10-30', reason: 'bogus')
          .answer(
            question,
            QuestionAnswer.no,
            '2026-10-30',
            reason: 'awkward',
            why: ' sounds stiff ',
          );
      final given = log.answers[question.id]!;
      expect(log.answers, hasLength(1));
      expect(given.reason, 'awkward');
      expect(given.why, 'sounds stiff');
    });

    test('a Yes carries no reason and no text', () {
      final log = const QuestionLog().answer(
        question,
        QuestionAnswer.yes,
        '2026-10-30',
        reason: 'wrong',
        why: 'x',
      );
      expect(log.answers[question.id]!.reason, isNull);
      expect(log.answers[question.id]!.why, '');
    });

    test('the day\'s count is what was answered that day, and what is left '
        'never adds up', () {
      var log = const QuestionLog()
          .answer(question, QuestionAnswer.yes, '2026-10-29')
          .answer(example, QuestionAnswer.yes, '2026-10-30');
      expect(log.answeredOn('2026-10-30'), 1);
      expect(log.leftOn('2026-10-30', 10), 9);
      expect(log.leftOn('2026-10-31', 10), 10);
      log = log.answer(question, QuestionAnswer.yes, '2026-10-30');
      expect(log.leftOn('2026-10-30', 2), 0);
      expect(log.leftOn('2026-10-30', 1), 0);
    });

    test('a skip hides a question for that day only', () {
      final log = const QuestionLog().skip(question, '2026-10-30');
      expect(log.hiddenOn('2026-10-30'), contains(question.id));
      expect(log.hiddenOn('2026-10-31'), isNot(contains(question.id)));
      expect(log.since('2026-10-31').skipped, isEmpty);
    });

    test('an answer is taken back before it is sent, never after', () {
      var log = const QuestionLog().answer(
        question,
        QuestionAnswer.yes,
        '2026-10-30',
      );
      expect(log.undo(question).answers, isEmpty);
      log = log.sentAt(<String>[question.id], DateTime.utc(2026, 10, 30));
      expect(log.unsent, isEmpty);
      expect(log.undo(question).answers, hasLength(1));
    });

    test('it survives being written and read, and unreadable text is an '
        'empty log', () {
      final log = const QuestionLog()
          .answer(
            question,
            QuestionAnswer.no,
            '2026-10-30',
            reason: 'wrong',
            why: 'it is a different thing',
          )
          .skip(example, '2026-10-30');
      final again = QuestionLog.fromJson(log.toJson());
      expect(again.answers[question.id]!.reason, 'wrong');
      expect(again.answers[question.id]!.why, 'it is a different thing');
      expect(again.skipped, log.skipped);
      expect(QuestionLog.fromJson('not json').isEmpty, isTrue);
      expect(QuestionLog.fromJson('[1]').isEmpty, isTrue);
    });
  });

  group('the questions file', () {
    final code = RaterCode.tryParse('FL-7K3M-Q9TD-6')!;
    LoggedAnswer answer(String language, String card, QuestionAnswer a) =>
        LoggedAnswer(
          language: language,
          card: card,
          point: 'meaning',
          kind: QuestionKind.meaning,
          answer: a,
          on: '2026-10-30',
          reason: a == QuestionAnswer.no ? 'wrong' : null,
          why: a == QuestionAnswer.no ? 'for the owner' : '',
        );

    test('carries the code, language, version and answers, and stands on its '
        'own', () {
      final text = QuestionsFile.encode(
        <LoggedAnswer>[
          answer('xx', 'xx-0001', QuestionAnswer.yes),
          answer('yy', 'yy-0001', QuestionAnswer.yes),
          answer('xx', 'xx-0002', QuestionAnswer.no),
        ],
        language: 'xx',
        code: code,
        appVersion: '9.9.9',
        made: DateTime.utc(2026, 10, 30, 8),
      );
      final file = jsonDecode(text) as Map<String, Object?>;
      expect(file['format'], 'fluenough-questions');
      expect(file['rater_code'], 'FL-7K3M-Q9TD-6');
      expect(file['language'], 'xx');
      expect(file['app_version'], '9.9.9');
      expect(file['made'], '2026-10-30T08:00:00.000Z');
      final answers = (file['answers']! as List).cast<Map<String, Object?>>();
      expect(answers.map((a) => a['card']), <String>['xx-0001', 'xx-0002']);
      expect(answers.last, <String, Object?>{
        'card': 'xx-0002',
        'point': 'meaning',
        'kind': 'meaning',
        'answer': 'no',
        'reason': 'wrong',
        'why': 'for the owner',
      });
      expect(answers.first.containsKey('reason'), isFalse);
    });

    test('the answers\' languages join the review mail\'s subject, in '
        'English, each once', () {
      expect(
        ReviewMail.subject(
          code,
          const <DeckReview>[],
          alsoLanguages: <String>['xx', 'yy', 'xx'],
        ),
        '[Fluenough review] FL-7K3M-Q9TD-6 (xx, yy)',
      );
      expect(QuestionsFile.name('xx'), 'fluenough-questions-xx.json');
    });
  });

  group('the reviewer\'s day', () {
    Future<SettingsNotifier> reviewerSettings() async =>
        SettingsNotifier(
            spokenLanguages: const <String>['en', 'te'],
            learningLanguages: const <String>['te'],
            learningChosen: true,
          )
          ..reviewLanguages = const <String>{'te'}
          ..scriptsRead = const <String, bool>{'en': true, 'te': true};

    test(
      'ten a day until the reviewer chooses, and the choice is kept',
      () async {
        final settings = await reviewerSettings();
        expect(settings.reviewQuestionsPerDay, 10);
        settings.reviewQuestionsPerDay = 5;
        final stored = settings.toStored();
        expect(stored['review_questions_per_day'], '5');
        final again = SettingsNotifier()..restore(stored);
        expect(again.reviewQuestionsPerDay, 5);
      },
    );

    test('answers go in one mail, a file a language, and are marked sent '
        'only when a mail app takes them', () async {
      final share = FixedMailShare(shares: false);
      final state = await reviewState(
        share: share,
        reviewing: true,
        settings: await reviewerSettings(),
      );
      addTearDown(state.dispose);
      final reviewing = state.reviewing;
      final questions = generateQuestions(<Deck>[
        for (final entry in state.decks) entry.deck,
      ]);
      expect(questions, isNotEmpty);
      reviewing.answerQuestion(questions.first, QuestionAnswer.yes);
      reviewing.answerQuestion(
        questions[1],
        QuestionAnswer.no,
        reason: questions[1].kind.reasons.first,
        why: 'a note',
      );
      expect(reviewing.unsentAnswers, hasLength(2));

      expect(
        await reviewing.sendQuestions(body: 'For you'),
        ReviewSendOutcome.noMailApp,
      );
      expect(reviewing.unsentAnswers, hasLength(2));

      share.shares = true;
      expect(
        await reviewing.sendQuestions(body: 'For you'),
        ReviewSendOutcome.inMailApp,
      );
      final mail = share.shared.last;
      expect(mail.to, <String>[AppLinks.feedbackEmail]);
      expect(mail.subject, '[Fluenough review] ${reviewing.code} (te)');
      expect(mail.files.map((f) => f.name), <String>[
        'fluenough-questions-te.json',
      ]);
      final file = jsonDecode(mail.files.single.text) as Map<String, Object?>;
      expect(file['rater_code'], '${reviewing.code}');
      expect(file['app_version'], AppInfo.version);
      expect((file['answers']! as List), hasLength(2));
      expect(reviewing.unsentAnswers, isEmpty);
      expect(
        await reviewing.sendQuestions(body: ''),
        ReviewSendOutcome.nothingToSend,
      );
    });

    test('reviews and answers waiting go in the same mail, and both are '
        'marked sent', () async {
      final share = FixedMailShare(shares: true);
      final state = await reviewState(
        share: share,
        reviewing: true,
        settings: await reviewerSettings(),
      );
      addTearDown(state.dispose);
      final reviewing = state.reviewing;
      final deck = state.decks.first;
      reviewing.markRight(deck, deck.deck.cards.first);
      final questions = generateQuestions(<Deck>[
        for (final entry in state.decks) entry.deck,
      ]);
      reviewing.answerQuestion(questions.first, QuestionAnswer.yes);
      expect(reviewing.unsent, hasLength(1));
      expect(reviewing.unsentAnswers, hasLength(1));

      // Sending the answers sends the review with them, in one mail.
      expect(
        await reviewing.sendQuestions(body: 'For you'),
        ReviewSendOutcome.inMailApp,
      );
      expect(share.shared, hasLength(1));
      final mail = share.shared.single;
      expect(mail.subject, '[Fluenough review] ${reviewing.code} (te)');
      expect(mail.files.map((f) => jsonDecode(f.text)['format']), <Object?>[
        'fluenough-review',
        'fluenough-questions',
      ]);
      expect(reviewing.unsent, isEmpty);
      expect(reviewing.unsentAnswers, isEmpty);
    });

    test(
      'with no review waiting, sending the reviews sends the answers',
      () async {
        final share = FixedMailShare(shares: true);
        final state = await reviewState(
          share: share,
          reviewing: true,
          settings: await reviewerSettings(),
        );
        addTearDown(state.dispose);
        final reviewing = state.reviewing;
        final questions = generateQuestions(<Deck>[
          for (final entry in state.decks) entry.deck,
        ]);
        reviewing.answerQuestion(questions.first, QuestionAnswer.yes);
        expect(
          await reviewing.send(reviewing.unsent, body: ''),
          ReviewSendOutcome.inMailApp,
        );
        expect(share.shared.single.files.single.name, endsWith('te.json'));
        expect(reviewing.unsentAnswers, isEmpty);
      },
    );

    test(
      'what is not answered today waits, and the count is the day\'s',
      () async {
        final state = await reviewState(
          reviewing: true,
          settings: await reviewerSettings(),
        );
        addTearDown(state.dispose);
        final reviewing = state.reviewing;
        reviewing.questionsPerDay = 1;
        expect(reviewing.questionsLeftToday, 1);
        final questions = generateQuestions(<Deck>[
          for (final entry in state.decks) entry.deck,
        ]);
        reviewing.answerQuestion(questions.first, QuestionAnswer.yes);
        expect(reviewing.questionsLeftToday, 0);
        reviewing.questionsPerDay = 3;
        expect(reviewing.questionsLeftToday, 2);
      },
    );
  });

  group('the questions screen', () {
    Future<AppState> open(WidgetTester tester, {FixedMailShare? share}) async {
      usePhone(tester);
      final state = await reviewState(
        reviewing: true,
        share: share ?? FixedMailShare(),
        settings:
            SettingsNotifier(
                spokenLanguages: const <String>['en', 'te'],
                learningLanguages: const <String>['te'],
                learningChosen: true,
              )
              ..reviewLanguages = const <String>{'te'}
              ..scriptsRead = const <String, bool>{'en': true, 'te': true},
      );
      await pumpScreen(tester, const DailyQuestionsPage(), state: state);
      return state;
    }

    testWidgets('asks one question at a time and moves on after a Yes', (
      tester,
    ) async {
      final state = await open(tester);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewQuestionsProgress(1, 2)), findsOneWidget);
      expect(
        find.text(l10n.reviewQuestionMeaning('విధవ (vidhava)')),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.reviewQuestionYes));
      await tester.pumpAndSettle();
      expect(
        state.reviewing.questions.answers['$alikeCard|meaning']!.answer,
        QuestionAnswer.yes,
      );
      expect(find.text(l10n.reviewQuestionsProgress(2, 2)), findsOneWidget);
      expect(
        find.text(l10n.reviewQuestionMeaning('అమ్మ (amma)')),
        findsOneWidget,
      );
    });

    testWidgets('a card already marked, right or wrong, is not asked about '
        'again', (tester) async {
      final state = await open(tester);
      final deck = state.deckById(wordsDeck)!;
      final card = deck.cards.firstWhere((c) => c.id == plainCard);
      List<String> asked() => <String>[
        for (final q in dailyQuestionsOf(state)) q.card,
      ];
      expect(asked(), contains(plainCard));

      state.reviewing.markRight(deck, card);
      expect(asked(), isNot(contains(plainCard)));
      expect(asked(), isNotEmpty, reason: 'the other card is still asked');
      state.reviewing.markRight(deck, card, right: false);
      expect(asked(), contains(plainCard));

      state.reviewing.answerFacet(
        deck,
        card,
        Facet.meaning,
        FacetAnswer.flagged(<PointerTag>{PointerTag.meaningWrong}),
      );
      expect(asked(), isNot(contains(plainCard)));
    });

    testWidgets('with no language to review, it says to choose one', (
      tester,
    ) async {
      usePhone(tester);
      final state = await reviewState(
        reviewing: true,
        settings: SettingsNotifier(
          spokenLanguages: const <String>['en', 'te'],
          learningLanguages: const <String>['te'],
          learningChosen: true,
        )..scriptsRead = const <String, bool>{'en': true, 'te': true},
      );
      await pumpScreen(tester, const DailyQuestionsPage(), state: state);
      final l10n = l10nOf(tester);
      expect(find.text(l10n.reviewWaitingNoLanguages), findsOneWidget);
      expect(find.text(l10n.reviewWaitingChoose), findsOneWidget);

      // Chosen, its questions come without the page being opened again.
      state.settings.reviewLanguages = const <String>{'te'};
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewWaitingNoLanguages), findsNothing);
      expect(find.text(l10n.reviewQuestionYes), findsOneWidget);
    });

    testWidgets('a No waits for a reason or a line of why', (tester) async {
      final state = await open(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.reviewQuestionNo));
      await tester.pumpAndSettle();
      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, l10n.reviewQuestionSave),
      );
      expect(save().onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'nobody says this');
      await tester.pumpAndSettle();
      expect(save().onPressed, isNotNull);
      await tester.tap(find.text(l10n.reviewQuestionSave));
      await tester.pumpAndSettle();
      expect(
        state.reviewing.questions.answers['$alikeCard|meaning']!.why,
        'nobody says this',
      );
    });

    testWidgets('a No asks why, and the reason and the line are kept, then '
        'the day ends with Send answers', (tester) async {
      final share = FixedMailShare();
      final state = await open(tester, share: share);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.reviewQuestionYes));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.reviewQuestionNo));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewQuestionWhyNo), findsOneWidget);
      await tester.tap(find.text(l10n.reviewReasonAwkward));
      await tester.enterText(find.byType(TextField), 'too stiff');
      await tester.tap(find.text(l10n.reviewQuestionSave));
      await tester.pumpAndSettle();
      final given = state.reviewing.questions.answers['$plainCard|meaning']!;
      expect(given.answer, QuestionAnswer.no);
      expect(given.reason, 'awkward');
      expect(given.why, 'too stiff');

      expect(find.text(l10n.reviewQuestionsDoneTitle), findsOneWidget);
      // Send answers only opens Reviews to send, which sends them.
      await tester.tap(find.text(l10n.reviewQuestionsSend(2)));
      await tester.pumpAndSettle();
      expect(find.byType(ReviewsToSendPage), findsOneWidget);
      expect(share.shared, isEmpty);
      await tester.tap(find.text(l10n.reviewQuestionsSend(2)));
      await tester.pumpAndSettle();
      expect(share.shared, hasLength(1));
      expect(state.reviewing.unsentAnswers, isEmpty);
    });

    testWidgets('Skip puts a question off to tomorrow, without counting it', (
      tester,
    ) async {
      final state = await open(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.text(l10n.reviewQuestionSkip));
      await tester.pumpAndSettle();
      expect(state.reviewing.questions.answers, isEmpty);
      expect(
        state.reviewing.questions.hiddenOn(state.reviewing.today),
        contains('$alikeCard|meaning'),
      );
      expect(
        find.text(l10n.reviewQuestionMeaning('అమ్మ (amma)')),
        findsOneWidget,
      );
    });
  });

  group('the deck builders\' doubts (builder questions v2, 2026-11-22)', () {
    String file(
      Map<String, Object?> languages, {
      Object? version = 1,
      Object? asksVersion = 2,
    }) => jsonEncode(<String, Object?>{
      'format': 'fluenough-review-queue',
      'version': version,
      'asks_version': ?asksVersion,
      'languages': languages,
      'a_key_from_the_future': true,
    });
    Map<String, Object?> ask(String facet, {String? ref, String? concern}) =>
        <String, Object?>{
          'facet': facet,
          'ref': ?ref,
          'concern': ?concern,
          'by': 'Haiku builder',
          'date': '2026-11-22',
        };
    Map<String, Object?> asks(Map<String, List<Map<String, Object?>>> byCard) =>
        <String, Object?>{
          'cards': <String, Object?>{},
          'unit_level': <Object?>[],
          'asks': byCard,
        };
    Map<String, Object?> one(String card, List<Map<String, Object?>> rows) =>
        asks(<String, List<Map<String, Object?>>>{card: rows});

    test('the file is read, and what is not this format is nothing', () {
      final queue = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': one('xx-0002', <Map<String, Object?>>[
            ask('ipa', concern: 'the vowel length is a guess'),
          ]),
        }),
      );
      final got = queue.asksFor('xx', 'xx-0002').single;
      expect(got.facet, Facet.ipa);
      expect(got.concern, 'the vowel length is a guess');
      expect(queue.has('xx', 'xx-0001'), isFalse);
      expect(queue.has('yy', 'xx-0002'), isFalse);
      expect(ReviewQueue.parse('not json').isEmpty, isTrue);
      expect(ReviewQueue.parse('[]').isEmpty, isTrue);
      expect(
        ReviewQueue.parse(
          file(<String, Object?>{
            'xx': one('xx-0002', <Map<String, Object?>>[ask('ipa')]),
          }, version: 2),
        ).isEmpty,
        isTrue,
      );
      expect(
        ReviewQueue.parse('{"format":"other","version":1,"languages":{}}')
            .isEmpty,
        isTrue,
      );
    });

    test('the old free-text rows are never read', () {
      final old = <String, Object?>{
        'cards': <String, Object?>{
          'xx-0002': <Object?>[
            <String, Object?>{'question': 'Is it m?', 'by': 'Haiku builder'},
          ],
        },
        'unit_level': <Object?>[
          <String, Object?>{'question': 'Is the unit too long?'},
        ],
      };
      expect(
        ReviewQueue.parse(file(<String, Object?>{'xx': old})).isEmpty,
        isTrue,
      );
      // Asks without an asks_version are not read either.
      expect(
        ReviewQueue.parse(
          file(<String, Object?>{
            'xx': one('xx-0002', <Map<String, Object?>>[ask('ipa')]),
          }, asksVersion: null),
        ).isEmpty,
        isTrue,
      );
    });

    group('reading the file from GitHub', () {
      final feed = file(<String, Object?>{
        'xx': one('xx-0002', <Map<String, Object?>>[ask('meaning')]),
      });
      var now = DateTime(2026, 11, 6, 9);
      late FakeDeckRemote remote;
      late MemoryDownloadedDecks phone;

      Future<DeckDownloads> open({
        Duration timeout = const Duration(seconds: 5),
      }) async {
        final downloads = DeckDownloads(
          fetcher: remote,
          files: phone,
          clock: () => now,
          reviewQueueTimeout: timeout,
        );
        await downloads.open();
        addTearDown(downloads.dispose);
        return downloads;
      }

      setUp(() {
        now = DateTime(2026, 11, 6, 9);
        remote = FakeDeckRemote(<String, String>{
          'decks/review-queue.json': feed,
        });
        phone = MemoryDownloadedDecks();
      });

      test('it is read, kept, and used again with no network', () async {
        final first = await open();
        expect(await first.refreshReviewQueue(), isTrue);
        expect(
          first.reviewQueue.asksFor('xx', 'xx-0002').single.facet,
          Facet.meaning,
        );
        remote.failAll = FetchFailure.offline;
        final later = await open();
        expect(
          later.reviewQueue.asksFor('xx', 'xx-0002').single.facet,
          Facet.meaning,
        );
      });

      test('with automatic checks off nothing is asked, until a manual '
          'one', () async {
        final downloads = await open();
        await downloads.setChecksAutomatically(false);
        expect(await downloads.refreshReviewQueue(), isFalse);
        expect(remote.asked, isEmpty);
        expect(downloads.reviewQueue.isEmpty, isTrue);
        expect(await downloads.refreshReviewQueue(manual: true), isTrue);
        expect(remote.asked, <String>['decks/review-queue.json']);
      });

      test('it is asked at most once a day', () async {
        final downloads = await open();
        expect(await downloads.refreshReviewQueue(), isTrue);
        now = now.add(const Duration(hours: 23));
        expect(await downloads.refreshReviewQueue(), isFalse);
        expect(remote.asked, hasLength(1));
        // The time of the last read is kept with the file.
        expect(await (await open()).refreshReviewQueue(), isFalse);
        expect(remote.asked, hasLength(1));
        now = now.add(const Duration(hours: 2));
        expect(await downloads.refreshReviewQueue(), isTrue);
        expect(remote.asked, hasLength(2));
      });

      test(
        'offline it tries once, waits an hour, and keeps the copy',
        () async {
          final downloads = await open();
          expect(await downloads.refreshReviewQueue(), isTrue);
          now = now.add(const Duration(days: 2));
          remote.failAll = FetchFailure.offline;
          expect(await downloads.refreshReviewQueue(), isFalse);
          expect(remote.asked, hasLength(2));
          expect(await downloads.refreshReviewQueue(), isFalse);
          expect(remote.asked, hasLength(2));
          expect(downloads.reviewQueue.has('xx', 'xx-0002'), isTrue);
          now = now.add(const Duration(minutes: 61));
          remote.failAll = null;
          expect(await downloads.refreshReviewQueue(), isTrue);
        },
      );

      test(
        'a fetch that hangs, as through retry waits, is given up on',
        () async {
          remote.gate = Completer<void>();
          final downloads = await open(
            timeout: const Duration(milliseconds: 20),
          );
          expect(await downloads.refreshReviewQueue(), isFalse);
          remote.gate!.complete();
        },
      );

      testWidgets('a card on screen does not change when the file arrives; '
          'the next open asks the builder question first, on its own', (
        tester,
      ) async {
        usePhone(tester);
        remote.gate = Completer<void>();
        remote.files['decks/review-queue.json'] = file(<String, Object?>{
          'te': one(plainCard, <Map<String, Object?>>[ask('meaning')]),
        });
        final downloads = DeckDownloads(
          fetcher: remote,
          files: phone,
          clock: () => now,
        );
        await downloads.open();
        final state = AppState.test(
          decks: MemoryDeckSource(reviewCourse()),
          deckDownloads: downloads,
          settings:
              SettingsNotifier(
                  spokenLanguages: const <String>['en', 'te'],
                  learningLanguages: const <String>['te'],
                  learningChosen: true,
                )
                ..reviewLanguages = const <String>{'te'}
                ..scriptsRead = const <String, bool>{'en': true, 'te': true},
        );
        await state.load();
        state.reviewing.turnOn();
        await pumpScreen(tester, const DailyQuestionsPage(), state: state);
        final l10n = l10nOf(tester);
        final first = find.text(l10n.reviewQuestionMeaning('విధవ (vidhava)'));
        expect(first, findsOneWidget);
        remote.gate!.complete();
        await tester.pumpAndSettle();
        expect(first, findsOneWidget);
        expect(find.text(l10n.reviewBuilderQuestion), findsNothing);
        expect(downloads.reviewQueue.has('te', plainCard), isTrue);

        await tester.pumpWidget(const SizedBox());
        await pumpScreen(tester, const DailyQuestionsPage(), state: state);
        expect(find.text(l10n.builderAskMeaning), findsOneWidget);
        expect(find.text(l10n.reviewBuilderQuestion), findsOneWidget);
        expect(
          find.text(l10n.reviewQuestionMeaning('అమ్మ (amma)')),
          findsNothing,
        );
      });
    });

    final decks = <Deck>[
      _deck('xx-en-deck', <Card>[
        _card('xx-0001', 'blorp'),
        _card('xx-0002', 'quint'),
        _card(
          'xx-0003',
          'zan',
          examples: const <CardExample>[
            CardExample(target: 'zan zan', native: 'a zan of zan'),
          ],
        ),
      ]),
    ];

    test('a doubt is one question about a facet, a step of its own, listed '
        'cards first', () {
      final queue = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': one('xx-0002', <Map<String, Object?>>[
            ask('meaning', concern: 'the gloss is broad'),
          ]),
        }),
      );
      final asked = generateQuestions(decks, queue: queue);
      expect(_ids(asked), <String>[
        'xx-0002|builder:meaning',
        'xx-0001|meaning',
        'xx-0002|meaning',
        'xx-0003|meaning',
        'xx-0003|example:${pointHash('zan zan')}',
      ]);
      expect(asked.first.kind, QuestionKind.builder);
      expect(asked.first.facet, Facet.meaning);
      expect(asked.first.point, 'builder:meaning');
      expect(asked.first.concern, 'the gloss is broad');
      // The other questions of the card carry nothing of the builder's: its
      // doubt is never tacked on to a question about something else.
      expect(
        asked
            .skip(1)
            .every(
              (q) =>
                  q.kind != QuestionKind.builder &&
                  q.facet == null &&
                  q.concern == null &&
                  q.ipa == null &&
                  q.notes.isEmpty &&
                  q.examples.isEmpty,
            ),
        isTrue,
      );
      // Without the queue the order is the weakest first, as before.
      expect(_ids(generateQuestions(decks)).first, 'xx-0001|meaning');
    });

    test('a card with several doubts has one question each, in the order '
        'written, and none for a facet it does not have', () {
      final queue = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': one('xx-0002', <Map<String, Object?>>[
            ask('word'),
            ask('meaning'),
            ask('ipa'),
            ask('audio'),
            ask('offence'),
            ask('note'),
            ask('example'),
            ask('unit'),
          ]),
        }),
      );
      final ids = _ids(generateQuestions(decks, queue: queue));
      expect(ids.take(3), <String>[
        'xx-0002|builder:word',
        'xx-0002|builder:meaning',
        'xx-0002|builder:unit',
      ]);
      expect(ids.where((id) => id.contains('builder:')), hasLength(3));
    });

    test('listed cards keep the card order among themselves', () {
      final queue = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': asks(<String, List<Map<String, Object?>>>{
            'xx-0003': <Map<String, Object?>>[ask('word')],
            'xx-0001': <Map<String, Object?>>[ask('meaning')],
          }),
        }),
      );
      expect(_ids(generateQuestions(decks, queue: queue)), <String>[
        'xx-0001|builder:meaning',
        'xx-0003|builder:word',
        'xx-0001|meaning',
        'xx-0002|meaning',
        'xx-0003|meaning',
        'xx-0003|example:${pointHash('zan zan')}',
      ]);
    });

    test('a doubt carries the whole card, and the example it points at', () {
      final two = <Deck>[
        _deck('xx-en-deck', <Card>[
          _card(
            'xx-0003',
            'zan',
            reading: 'zahn',
            native: 'respect',
            ipa: 'zɑn',
            register: 'offensive',
            audio: 'zan.mp3',
            notes: const <CardNote>[
              CardNote(id: '1', kind: NoteKind.usage, text: 'Said to elders.'),
            ],
            examples: const <CardExample>[
              CardExample(target: 'zan one', reading: 'r1', native: 'first'),
              CardExample(target: 'zan two', native: 'second'),
            ],
          ),
        ]),
      ];
      final ref = pointHash('zan two');
      final queue = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': one('xx-0003', <Map<String, Object?>>[
            ask('example', ref: ref),
            ask('offence'),
            ask('audio'),
          ]),
        }),
      );
      final builder = generateQuestions(
        two,
        queue: queue,
      ).where((q) => q.kind == QuestionKind.builder).toList();
      expect(builder.map((q) => q.facet), <Facet>[
        Facet.example,
        Facet.offenceRating,
        Facet.audio,
      ]);
      final first = builder.first;
      expect(first.word, 'zan');
      expect(first.reading, 'zahn');
      expect(first.meaning, 'respect');
      expect(first.ipa, 'zɑn');
      expect(first.notes, <String>['Said to elders.']);
      expect(first.ref, ref);
      expect(
        <String>[for (final e in first.examples) e.target],
        <String>['zan one', 'zan two'],
      );
      expect(first.examples.first.reading, 'r1');
      expect(first.examples.last.native, 'second');
      expect(builder.every((q) => q.offensive && q.hasAudio), isTrue);
      expect(builder.map((q) => q.ref), <String?>[ref, null, null]);
      // A ref to an example the card no longer has points at nothing.
      final stale = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': one('xx-0003', <Map<String, Object?>>[
            ask('example', ref: 'deadbeef'),
          ]),
        }),
      );
      final staleAsked = generateQuestions(two, queue: stale);
      expect(
        staleAsked.firstWhere((q) => q.kind == QuestionKind.builder).ref,
        isNull,
      );
    });

    test('no question is made from any text of the card or the queue', () {
      const prose = 'Should the note go? Is xx-0406 right?';
      final prosy = <Deck>[
        _deck('xx-en-deck', <Card>[
          _card(
            'xx-0002',
            'quint',
            native: prose,
            reading: prose,
            notes: const <CardNote>[
              CardNote(id: '1', kind: NoteKind.usage, text: prose),
            ],
            examples: const <CardExample>[
              CardExample(target: prose, native: prose),
            ],
          ),
        ]),
      ];
      final queue = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': one('xx-0002', <Map<String, Object?>>[
            ask('note', concern: prose),
            ask('example'),
          ]),
        }),
      );
      final builder = generateQuestions(
        prosy,
        queue: queue,
      ).where((q) => q.kind == QuestionKind.builder).toList();
      expect(_ids(builder), <String>[
        'xx-0002|builder:note',
        'xx-0002|builder:example',
      ]);
      // The id and the point are the card and the facet, nothing else.
      for (final q in builder) {
        expect(q.point, 'builder:${q.facet!.wire}');
        expect(q.id, 'xx-0002|builder:${q.facet!.wire}');
      }
      // The old rows, which are prose, ask nothing.
      final old = ReviewQueue.parse(
        file(<String, Object?>{
          'xx': <String, Object?>{
            'cards': <String, Object?>{
              'xx-0002': <Object?>[
                <String, Object?>{'question': prose},
              ],
            },
          },
        }),
      );
      expect(
        _ids(generateQuestions(prosy, queue: old)),
        _ids(generateQuestions(prosy)),
      );
    });

    test('the options of a builder question are its facet\'s pointer tags, '
        'then something else', () {
      const table = <String, List<String>>{
        'word': <String>[
          'spelling_wrong',
          'unnatural_or_rare',
          'wrong_register',
          'offensive',
          'something_else',
        ],
        'reading': <String>['reading_wrong', 'something_else'],
        'ipa': <String>['ipa_wrong', 'something_else'],
        'meaning': <String>[
          'meaning_wrong',
          'unnatural_or_rare',
          'wrong_register',
          'offensive',
          'something_else',
        ],
        'example': <String>[
          'spelling_wrong',
          'unnatural_or_rare',
          'wrong_register',
          'offensive',
          'example_wrong',
          'something_else',
        ],
        'note': <String>['note_wrong', 'something_else'],
        'unit': <String>['wrong_unit', 'something_else'],
        'offence': <String>['offensive', 'something_else'],
        'audio': <String>['audio_wrong', 'something_else'],
      };
      expect(table.keys.toSet(), <String>{
        for (final f in Facet.values) f.wire,
      });
      for (final MapEntry(:key, :value) in table.entries) {
        expect(builderOptions(Facet.fromWire(key)!), value, reason: key);
        expect(
          QuestionKind.builder.reasonsFor('builder:$key'),
          value,
          reason: key,
        );
      }
      // An old point that names no facet has none; other kinds are as before.
      expect(QuestionKind.builder.reasonsFor('builder:3f2a9c1d'), isEmpty);
      expect(builderFacetOf('builder:ipa'), Facet.ipa);
      expect(builderFacetOf('builder:3f2a9c1d'), isNull);
      expect(builderFacetOf('meaning'), isNull);
      expect(
        QuestionKind.meaning.reasonsFor('meaning'),
        QuestionKind.meaning.reasons,
      );
      expect(QuestionKind.builder.answers, <QuestionAnswer>[
        QuestionAnswer.yes,
        QuestionAnswer.no,
      ]);
      expect(QuestionKind.parse('builder'), QuestionKind.builder);
    });

    test('an answer records yes, or no with an option of the facet only', () {
      const q = ReviewQuestion(
        language: 'xx',
        card: 'xx-0002',
        kind: QuestionKind.builder,
        point: 'builder:ipa',
        word: 'quint',
        weakness: 0,
        facet: Facet.ipa,
      );
      const day = '2026-11-22';
      final no = const QuestionLog().answer(
        q,
        QuestionAnswer.no,
        day,
        reason: 'ipa_wrong',
        why: '  the vowel is long ',
      );
      expect(no.answers[q.id]!.answer, QuestionAnswer.no);
      expect(no.answers[q.id]!.reason, 'ipa_wrong');
      expect(no.answers[q.id]!.why, 'the vowel is long');
      // The mail's record: kind builder, point builder:<facet>.
      final text = QuestionsFile.encode(
        no.answers.values,
        language: 'xx',
        code: RaterCode.tryParse('FL-7K3M-Q9TD-6')!,
        appVersion: '9.9.9',
        made: DateTime.utc(2026, 11, 22, 8),
      );
      final sent =
          (jsonDecode(text) as Map<String, Object?>)['answers']! as List;
      expect(sent.single, <String, Object?>{
        'card': 'xx-0002',
        'point': 'builder:ipa',
        'kind': 'builder',
        'answer': 'no',
        'reason': 'ipa_wrong',
        'why': 'the vowel is long',
      });
      // An option of another facet is dropped, the answer kept.
      final other = const QuestionLog().answer(
        q,
        QuestionAnswer.no,
        day,
        reason: 'note_wrong',
      );
      expect(other.answers[q.id]!.answer, QuestionAnswer.no);
      expect(other.answers[q.id]!.reason, isNull);
      final yes = const QuestionLog().answer(
        q,
        QuestionAnswer.yes,
        day,
        reason: 'ipa_wrong',
        why: 'x',
      );
      expect(yes.answers[q.id]!.answer, QuestionAnswer.yes);
      expect(yes.answers[q.id]!.reason, isNull);
      expect(yes.answers[q.id]!.why, isEmpty);
    });

    test(
      'a listed card two reviewers signed off, or answered, is not asked',
      () {
        final queue = ReviewQueue.parse(
          file(<String, Object?>{
            'xx': one('xx-0002', <Map<String, Object?>>[ask('meaning')]),
          }),
        );
        final signed = <Deck>[
          _deck(
            'xx-en-deck',
            decks.first.cards,
            checkedBy: const <String, List<String>>{
              'xx-0002': <String>['A', 'B'],
            },
          ),
        ];
        expect(
          _ids(generateQuestions(signed, queue: queue))
              .where((id) => id.startsWith('xx-0002|')),
          isEmpty,
        );
        const builderId = 'xx-0002|builder:meaning';
        expect(
          _ids(
            generateQuestions(decks, queue: queue, skip: <String>{builderId}),
          ),
          isNot(contains(builderId)),
        );
      },
    );

    group('the builder question on screen', () {
      const sentence = 'అమ్మ ఇక్కడ ఉంది';
      const reading = 'amma ikkaḍa undi';
      const translation = 'Meet your brother-in-law.';
      const ipa = 'amːa';
      const concern = 'the vowel length is a guess';

      /// A one-card course for [code]: a word with its reading, IPA, a note
      /// and two examples, in a unit of its own.
      Map<String, String> course(
        String code,
        String iso,
        String name,
        String script, {
        required String target,
        required String reading,
        required String native,
        required String ipa,
        required String note,
        required List<(String, String, String)> examples,
      }) {
        final written = <String>[
          for (final (t, r, n) in examples)
            '{ target: "$t", reading: "$r", native: "$n" }',
        ].join(', ');
        return <String, String>{
          'decks/$code/$code-en-review-words.yaml':
              '''
schema: 1
id: $code-en-review-words
name: "Family words"
language: { code: $code, iso639_3: $iso, name: $name, script: $script }
native: { code: en, iso639_3: eng, name: English }
license: CC0-1.0
tags: [unreviewed]

cards:
  - { id: $code-9902, target: "$target", native: "$native", reading: "$reading", ipa: "$ipa", notes: "$note", examples: [$written] }
''',
          'decks/$code/$code-path.yaml':
              '''
schema: 1
kind: path
id: $code-path
language: $code
units:
  - [$code-review-words]
''',
        };
      }

      Future<AppState> openWith(
        WidgetTester tester, {
        required List<Map<String, Object?>> rows,
        String code = 'te',
        String card = plainCard,
        Map<String, String>? files,
        ThemeMode themeMode = ThemeMode.light,
        String? queueFile,
      }) async {
        usePhone(tester, textScale: 1.4);
        final deckFiles = files ?? reviewCourse();
        if (files == null) {
          const words = 'decks/te/$wordsDeck.yaml';
          deckFiles[words] = deckFiles[words]!.replaceFirst(
            'notes: "Also అమ్మా (ammā) when calling her."',
            'ipa: "$ipa", notes: "Also అమ్మా (ammā) when calling her.", '
                'examples: [{ target: "$sentence", reading: "$reading", '
                'native: "$translation" }]',
          );
        }
        final remote = FakeDeckRemote(<String, String>{
          'decks/review-queue.json':
              queueFile ?? file(<String, Object?>{code: one(card, rows)}),
        });
        final downloads = DeckDownloads(
          fetcher: remote,
          files: MemoryDownloadedDecks(),
          clock: () => DateTime(2026, 11, 22, 9),
        );
        await downloads.open();
        addTearDown(downloads.dispose);
        await downloads.refreshReviewQueue();
        final state = AppState.test(
          decks: MemoryDeckSource(deckFiles),
          deckDownloads: downloads,
          settings:
              SettingsNotifier(
                  spokenLanguages: <String>['en', code],
                  learningLanguages: <String>[code],
                  learningChosen: true,
                )
                ..reviewLanguages = <String>{code}
                ..scriptsRead = <String, bool>{'en': true, code: true},
        );
        await state.load();
        state.reviewing.turnOn();
        await pumpScreen(
          tester,
          const DailyQuestionsPage(),
          state: state,
          themeMode: themeMode,
        );
        return state;
      }

      // At 1.4x the card is taller than the screen: the answers are below it.
      Future<void> scrollToAnswers(WidgetTester tester) async {
        final skip = find.text(l10nOf(tester).reviewQuestionSkip);
        await tester.scrollUntilVisible(
          skip,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        // Skip is the last control: bring it fully on screen, which brings
        // the answers above it on screen too.
        await tester.ensureVisible(skip);
        await tester.pumpAndSettle();
      }

      Future<void> tapVisible(WidgetTester tester, Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      /// The bar that marks a part of the card as the one asked about.
      Finder markOf(Finder text) => find.ancestor(
        of: text,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border is BorderDirectional,
        ),
      );

      for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
        testWidgets('it asks the fixed question, shows the whole card with '
            'the IPA marked, and the concern as context, in $mode at 1.4x', (
          tester,
        ) async {
          await openWith(
            tester,
            rows: <Map<String, Object?>>[ask('ipa', concern: concern)],
            themeMode: mode,
          );
          final l10n = l10nOf(tester);
          expect(find.text(l10n.reviewBuilderQuestion), findsOneWidget);
          expect(find.text(l10n.builderAskIpa), findsOneWidget);
          expect(find.text('Is the IPA on this card correct?'), findsOneWidget);
          // The card, in full: word, reading, IPA, meaning, note, and the
          // example's sentence, its reading and its translation.
          expect(find.text('అమ్మ'), findsOneWidget);
          expect(find.text('amma'), findsOneWidget);
          expect(find.text(ipa), findsOneWidget);
          expect(find.text('mother'), findsOneWidget);
          expect(
            find.text('Also అమ్మా (ammā) when calling her.'),
            findsOneWidget,
          );
          expect(find.text(l10n.reviewBuilderExamples), findsOneWidget);
          expect(find.text(sentence), findsOneWidget);
          expect(find.text(reading), findsOneWidget);
          expect(find.text(translation), findsOneWidget);
          // Only the IPA is marked.
          expect(markOf(find.text(ipa)), findsOneWidget);
          expect(markOf(find.text('amma')), findsNothing);
          expect(markOf(find.text('mother')), findsNothing);
          expect(markOf(find.text(sentence)), findsNothing);
          // The concern is one labelled line of context.
          expect(find.text(l10n.builderAskConcern(concern)), findsOneWidget);
          await scrollToAnswers(tester);
          expect(find.text(l10n.builderAskYes), findsOneWidget);
          expect(find.text(l10n.builderAskNeedsChange), findsOneWidget);
          expect(find.text(l10n.reviewQuestionYes), findsNothing);
          expect(find.text(l10n.reviewQuestionNo), findsNothing);
          expect(
            find.text(l10n.reviewQuestionMeaning('అమ్మ (amma)')),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('a concern is context only: shown as given under its '
          'label, never as the question', (tester) async {
        await openWith(
          tester,
          rows: <Map<String, Object?>>[
            ask('meaning', concern: 'Is it m, or either?'),
          ],
        );
        final l10n = l10nOf(tester);
        expect(find.text('Is it m, or either?'), findsNothing);
        expect(
          find.text(l10n.builderAskConcern('Is it m, or either?')),
          findsOneWidget,
        );
        expect(find.text(l10n.builderAskMeaning), findsOneWidget);
        // The marked part is the meaning, whatever the concern says.
        expect(markOf(find.text('mother')), findsOneWidget);
      });

      testWidgets('with no concern there is no context line', (tester) async {
        await openWith(tester, rows: <Map<String, Object?>>[ask('meaning')]);
        final l10n = l10nOf(tester);
        expect(
          find.textContaining('The deck builder was unsure'),
          findsNothing,
        );
        expect(find.text(l10n.builderAskMeaning), findsOneWidget);
      });

      testWidgets('Yes records yes for the facet alone: the card\'s own '
          'questions come after it and are not answered by it', (tester) async {
        final state = await openWith(
          tester,
          rows: <Map<String, Object?>>[ask('meaning')],
        );
        final l10n = l10nOf(tester);
        await scrollToAnswers(tester);
        await tester.tap(find.text(l10n.builderAskYes));
        await tester.pumpAndSettle();
        final answers = state.reviewing.questions.answers;
        final given = answers['$plainCard|builder:meaning']!;
        expect(given.answer, QuestionAnswer.yes);
        expect(given.kind, QuestionKind.builder);
        expect(given.point, 'builder:meaning');
        expect(given.reason, isNull);
        expect(answers.containsKey('$plainCard|meaning'), isFalse);
        expect(find.text(l10n.builderAskMeaning), findsNothing);
        expect(
          find.text(l10n.reviewQuestionMeaning('విధవ (vidhava)')),
          findsOneWidget,
        );
      });

      testWidgets('Needs a change opens the facet\'s options, which must be '
          'picked, and records no with that option', (tester) async {
        final state = await openWith(
          tester,
          rows: <Map<String, Object?>>[ask('meaning')],
        );
        final l10n = l10nOf(tester);
        await scrollToAnswers(tester);
        await tester.tap(find.text(l10n.builderAskNeedsChange));
        await tester.pumpAndSettle();
        expect(find.text(l10n.reviewQuestionWhyNo), findsOneWidget);
        // The meaning facet's pointer tags, then Something else; no other.
        for (final label in <String>[
          l10n.reviewTagMeaningWrong,
          l10n.reviewTagUnnaturalOrRare,
          l10n.reviewTagWrongRegister,
          l10n.reviewTagOffensive,
          l10n.builderAskSomethingElse,
        ]) {
          expect(find.text(label), findsOneWidget, reason: label);
        }
        expect(find.text(l10n.reviewTagIpaWrong), findsNothing);
        expect(find.text(l10n.reviewTagExampleWrong), findsNothing);
        // Nothing is recorded, and Save waits for an option.
        final save = find.widgetWithText(FilledButton, l10n.reviewQuestionSave);
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        expect(state.reviewing.questions.answers, isEmpty);
        await tapVisible(tester, find.text(l10n.reviewTagMeaningWrong));
        expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
        await tapVisible(tester, save);
        final given =
            state.reviewing.questions.answers['$plainCard|builder:meaning']!;
        expect(given.answer, QuestionAnswer.no);
        expect(given.reason, 'meaning_wrong');
        expect(given.why, isEmpty);
        expect(given.kind, QuestionKind.builder);
        // The mail's record is the plan's.
        final text = QuestionsFile.encode(
          state.reviewing.unsentAnswers,
          language: 'te',
          code: RaterCode.tryParse(reviewerCode)!,
          appVersion: '9.9.9',
          made: DateTime.utc(2026, 11, 22, 8),
        );
        final sent =
            (jsonDecode(text) as Map<String, Object?>)['answers']! as List;
        expect(sent.single, <String, Object?>{
          'card': plainCard,
          'point': 'builder:meaning',
          'kind': 'builder',
          'answer': 'no',
          'reason': 'meaning_wrong',
        });
        expect(find.text(l10n.builderAskMeaning), findsNothing);
      });

      testWidgets('Something else, with a line of why, records both', (
        tester,
      ) async {
        final state = await openWith(
          tester,
          rows: <Map<String, Object?>>[ask('word')],
        );
        final l10n = l10nOf(tester);
        await scrollToAnswers(tester);
        await tester.tap(find.text(l10n.builderAskNeedsChange));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text(l10n.builderAskSomethingElse));
        await tester.enterText(find.byType(TextField), 'It is the plural');
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text(l10n.reviewQuestionSave));
        final given =
            state.reviewing.questions.answers['$plainCard|builder:word']!;
        expect(given.answer, QuestionAnswer.no);
        expect(given.reason, 'something_else');
        expect(given.why, 'It is the plural');
      });

      testWidgets('closing the sheet records nothing, and Skip puts the '
          'question off', (tester) async {
        final state = await openWith(
          tester,
          rows: <Map<String, Object?>>[ask('meaning')],
        );
        final l10n = l10nOf(tester);
        await scrollToAnswers(tester);
        await tester.tap(find.text(l10n.builderAskNeedsChange));
        await tester.pumpAndSettle();
        Navigator.of(tester.element(find.text(l10n.reviewQuestionWhyNo))).pop();
        await tester.pumpAndSettle();
        expect(find.text(l10n.reviewQuestionWhyNo), findsNothing);
        expect(state.reviewing.questions.answers, isEmpty);
        expect(find.text(l10n.builderAskMeaning), findsOneWidget);
        await scrollToAnswers(tester);
        await tester.tap(find.text(l10n.reviewQuestionSkip));
        await tester.pumpAndSettle();
        expect(find.text(l10n.builderAskMeaning), findsNothing);
        expect(state.reviewing.questions.answers, isEmpty);
      });

      testWidgets('the offence facet shows its option as the rating not '
          'fitting, and the key stays offensive', (tester) async {
        await openWith(tester, rows: <Map<String, Object?>>[ask('meaning')]);
        final l10n = l10nOf(tester);
        expect(
          builderOptionLabel(l10n, Facet.offenceRating, 'offensive'),
          l10n.builderAskOffenceOption,
        );
        expect(l10n.builderAskOffenceOption, 'The rating does not fit');
        expect(
          builderOptionLabel(l10n, Facet.word, 'offensive'),
          l10n.reviewTagOffensive,
        );
        expect(
          builderOptionLabel(l10n, Facet.offenceRating, 'something_else'),
          l10n.builderAskSomethingElse,
        );
        expect(builderOptions(Facet.offenceRating), <String>[
          'offensive',
          'something_else',
        ]);
      });

      for (final (code, iso, name, script, mode)
          in <(String, String, String, String, ThemeMode)>[
            ('hi', 'hin', 'Hindustani', 'devanagari', ThemeMode.light),
            ('bn', 'ben', 'Bengali', 'bengali', ThemeMode.dark),
          ]) {
        testWidgets('a $name card: the reading, then one example alone, '
            'are marked in $mode at 1.4x', (tester) async {
          final hindi = code == 'hi';
          final target = hindi ? 'माँ' : 'মা';
          final cardReading = hindi ? 'mā̃' : 'mā';
          final first = hindi ? 'माँ घर पर है' : 'মা বাড়িতে আছেন';
          final second = hindi ? 'मेरी माँ डॉक्टर है' : 'আমার মা ডাক্তার';
          final files = course(
            code,
            iso,
            name,
            script,
            target: target,
            reading: cardReading,
            native: 'mother',
            ipa: hindi ? 'mɑ̃ː' : 'ma',
            note: 'Also used for a respected woman.',
            examples: <(String, String, String)>[
              (first, 'first reading', 'Mother is at home.'),
              (second, 'second reading', 'My mother is a doctor.'),
            ],
          );
          final state = await openWith(
            tester,
            code: code,
            card: '$code-9902',
            files: files,
            themeMode: mode,
            rows: <Map<String, Object?>>[
              ask('reading', concern: 'the nasal mark is a guess'),
              ask('example', ref: pointHash(second)),
            ],
          );
          final l10n = l10nOf(tester);
          expect(find.text(l10n.builderAskReading), findsOneWidget);
          expect(find.text(target), findsOneWidget);
          expect(find.text(cardReading), findsOneWidget);
          expect(find.text('mother'), findsOneWidget);
          expect(find.text(first), findsOneWidget);
          expect(find.text(second), findsOneWidget);
          expect(markOf(find.text(cardReading)), findsOneWidget);
          expect(markOf(find.text(target)), findsNothing);
          expect(markOf(find.text(first)), findsNothing);
          expect(
            find.text(l10n.builderAskConcern('the nasal mark is a guess')),
            findsOneWidget,
          );
          await scrollToAnswers(tester);
          await tester.tap(find.text(l10n.builderAskYes));
          await tester.pumpAndSettle();
          expect(
            state
                .reviewing
                .questions
                .answers['$code-9902|builder:reading']!
                .answer,
            QuestionAnswer.yes,
          );
          // The next doubt: the one example the ref names is marked, not
          // the other.
          expect(find.text(l10n.builderAskExample), findsOneWidget);
          expect(markOf(find.text(second)), findsOneWidget);
          expect(markOf(find.text(first)), findsNothing);
          expect(markOf(find.text(cardReading)), findsNothing);
          expect(
            find.textContaining('The deck builder was unsure'),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('the old free-text rows ask nothing', (tester) async {
        await openWith(
          tester,
          rows: const <Map<String, Object?>>[],
          queueFile: file(<String, Object?>{
            'te': <String, Object?>{
              'cards': <String, Object?>{
                plainCard: <Object?>[
                  <String, Object?>{'question': 'Is the gender right?'},
                ],
              },
            },
          }),
        );
        final l10n = l10nOf(tester);
        expect(find.text(l10n.reviewBuilderQuestion), findsNothing);
        expect(find.text('Is the gender right?'), findsNothing);
        expect(
          find.text(l10n.reviewQuestionMeaning('విధవ (vidhava)')),
          findsOneWidget,
        );
      });

      testWidgets('no count, quorum or other reviewers\' answers are shown '
          'on a builder question or in its strings', (tester) async {
        await openWith(
          tester,
          rows: <Map<String, Object?>>[ask('meaning', concern: 'a gloss')],
        );
        final l10n = l10nOf(tester);
        final hidden = RegExp(
          r'quorum|agree|other reviewers|answered by|\bvotes?\b|'
          r'\bchecked by\b',
          caseSensitive: false,
        );
        final shown = <String>[
          for (final w in tester.widgetList<Text>(find.byType(Text)))
            if (w.data != null) w.data!,
        ];
        expect(shown, isNotEmpty);
        for (final text in shown) {
          expect(hidden.hasMatch(text), isFalse, reason: text);
        }
        await scrollToAnswers(tester);
        await tester.tap(find.text(l10n.builderAskNeedsChange));
        await tester.pumpAndSettle();
        for (final w in tester.widgetList<Text>(find.byType(Text))) {
          expect(hidden.hasMatch(w.data ?? ''), isFalse, reason: w.data);
        }
        final arb = jsonDecode(
          File('lib/l10n/app_en.arb').readAsStringSync(),
        ) as Map<String, Object?>;
        for (final MapEntry(:key, :value) in arb.entries) {
          if (key.startsWith('builderAsk')) {
            expect(hidden.hasMatch('$value'), isFalse, reason: key);
          }
        }
      });
    });
  });
}
