import 'dart:math';

import '../core/data/sentence_bank.dart';
import '../core/logs/log_entry.dart' show describeError;
import '../core/models/card.dart';
import '../core/models/deck.dart' show DeckKind;
import '../core/models/review_event.dart';
import '../core/models/rule.dart';
import '../core/progress/recent_answers.dart'
    show MasteryLevel, ParametersOfReview, RecentAnswers;
import '../core/progress/cloze.dart';
import '../core/progress/unlocks.dart';
import 'app_state.dart';
import 'deck_catalog.dart';
import 'session.dart';
import '../core/private/private_ids.dart';

/// What was last made of a language's two bank texts, kept while they stay
/// the same.
typedef BankSourcesMemo = ({
  String answers,
  String? bankPath,
  String? bank,
  List<ClozeSource> sources,
});

/// The memo of each state, by language.
final Expando<Map<String, BankSourcesMemo>> _bankMemos =
    Expando<Map<String, BankSourcesMemo>>('bankSources');

/// The cloze sentences of [language]'s answers in [texts] (the downloaded
/// shared files, by path): none when [texts], the answers or the bank is
/// missing, or a file cannot be read, which [log] is told once. [memo] keeps
/// the result while the two texts stay the same.
List<ClozeSource> bankClozeSourcesFor(
  String language,
  Map<String, String>? texts, {
  required Map<String, BankSourcesMemo> memo,
  required void Function(String message) log,
}) {
  final answersText = texts?['decks/$language/$language-sentence-answers.yaml'];
  if (texts == null || answersText == null) return const <ClozeSource>[];
  final kept = memo[language];
  if (kept != null && kept.answers == answersText) {
    final path = kept.bankPath;
    if (kept.bank == (path == null ? null : texts[path])) return kept.sources;
  }
  String? bankPath;
  String? bankText;
  try {
    final answers = parseSentenceAnswers(answersText);
    bankPath = 'decks/sentence-bank-${answers.bank}.yaml';
    bankText = texts[bankPath];
    var sources = const <ClozeSource>[];
    if (bankText != null) {
      final bank = parseSentenceBank(bankText);
      final forBank = answers.forBank(bank);
      for (final problem in <String>[...bank.problems, ...forBank.problems]) {
        log('Sentence bank: $problem');
      }
      sources = bankClozeSources(bank, forBank);
    }
    memo[language] = (
      answers: answersText,
      bankPath: bankPath,
      bank: bankText,
      sources: sources,
    );
    return sources;
  } on Object catch (e, stack) {
    log(describeError('The sentence bank of $language', e, stack));
    // Remembered, so a file that cannot be read is told once.
    memo[language] = (
      answers: answersText,
      bankPath: bankPath,
      bank: bankText,
      sources: const <ClozeSource>[],
    );
    return const <ClozeSource>[];
  }
}

/// A rule of a rules deck, and the deck that gives it.
typedef RuleEntry = ({Rule rule, DeckEntry deck});

/// The unlock gate and the counts of words, rules and sentences
/// (docs/plans/words-rules-sentences.md), worked out from the learner's
/// log once, and again only after progress, settings or the decks change
/// ([AppState.derived]).
extension UnlockState on AppState {
  /// The parameters that schedule a review's pair, so that known here is
  /// known on Progress.
  ParametersOfReview get _parametersOf {
    final byDeck = <String, String>{
      for (final entry in decks) entry.id: entry.language.code,
    };
    return (event) => progress.parameters.of(
      byDeck[event.deckId] ?? languageOfId(event.deckId),
      event.mode,
    );
  }

  /// How well each card is known: the log's last review in each skill, as
  /// Progress counts known.
  RecentAnswers get recentAnswers => derived<RecentAnswers>(
    #recentAnswers,
    () => RecentAnswers(progress.log, parametersOf: _parametersOf),
  );

  /// The gate over every card of [language]'s decks, and over that language's
  /// answers alone: it reads the language's unit and the log, and is kept
  /// until that language's progress, the settings or its unit change, so
  /// that another language loading leaves it as it was (ADR-0062).
  Unlocks unlocksFor(String language) => keptFor<Unlocks>(
    language,
    #unlocks,
    () => _unlocksOf(language, progress.log),
  );

  /// The gate for [language] over [log], whole or as it stood at some time.
  Unlocks _unlocksOf(String language, Iterable<ReviewEvent> log) {
    final cards = <Card>[for (final entry in decksOf(language)) ...entry.cards];
    // Only the answers to the language's own cards can matter to its gate.
    final ids = <String>{for (final card in cards) card.id};
    return Unlocks(
      log: <ReviewEvent>[
        for (final event in log)
          if (ids.contains(event.cardId)) event,
      ],
      cards: cards,
      parametersOf: (event) => progress.parameters.of(language, event.mode),
    );
  }

  /// What a cloze of [language] is made from (#321): its vocab cards, and the
  /// words of them that are known by the gate's one rule. Kept like the gate,
  /// and made again when the learner's answers change.
  ClozeBank clozeBankFor(String language) {
    // Read before the kept value is asked for: a kept value is not worked out
    // from inside another.
    final gate = unlocksFor(language);
    return keptFor<ClozeBank>(
      language,
      #clozeBank,
      () => ClozeBank(
        cards: <Card>[
          for (final entry in decksOf(language))
            if (entry.deck.kind == DeckKind.vocab) ...entry.cards,
        ],
        isKnown: gate.isWordKnown,
        bankSources: _bankClozeSourcesOf(language),
      ),
    );
  }

  /// The sentences of [language]'s answers to the sentence bank, from the
  /// deck-owned files downloaded with the decks (Plan-Sentence-Building): none
  /// where the language has no answers, the app has not downloaded them, or
  /// the learner's course is not taught from English (the bank's meanings are
  /// English). Never throws: what cannot be read costs the bank sentences, not
  /// the cloze. Read again only when the two texts change, and what could not
  /// be read is logged then, not on every rebuild of the bank.
  List<ClozeSource> _bankClozeSourcesOf(String language) {
    try {
      if (courseNative(language) != 'en') return const <ClozeSource>[];
      return bankClozeSourcesFor(
        language,
        deckDownloads?.sharedTexts,
        memo: (_bankMemos[this] ??= <String, BankSourcesMemo>{}),
        log: this.log.warning,
      );
    } on Object catch (e, stack) {
      this.log.warning(
        describeError('The sentence bank of $language', e, stack),
      );
      return const <ClozeSource>[];
    }
  }

  /// Whether [card] can be asked as a cloze now.
  bool canCloze(Card card) {
    final language = deckOf(card)?.language.code;
    return language != null && clozeBankFor(language).canAsk(card);
  }

  /// The cloze of one of [card]'s sentences, drawn with [random], or null.
  Cloze? clozeFor(Card card, {required Random random}) {
    final language = deckOf(card)?.language.code;
    return language == null
        ? null
        : clozeBankFor(language).make(card, random: random);
  }

  List<KindedCard> _kindedCards(String language) => <KindedCard>[
    for (final entry in decksOf(language))
      for (final card in entry.cards) (card: card, kind: entry.deck.kind),
  ];

  /// [language]'s words known, rules known and sentences open, out of what
  /// is taught so far.
  UnlockCounts unlockCountsFor(String language) {
    // Read before the kept value is asked for: a kept value is not worked out
    // from inside another.
    final gate = unlocksFor(language);
    return keptFor<UnlockCounts>(
      language,
      #unlockCounts,
      () => gate.counts(_kindedCards(language)),
    );
  }

  /// [unlockCountsFor] as they stood before [at]: what a lesson started at
  /// [at] unlocked is what changed since.
  UnlockCounts unlockCountsBefore(String language, DateTime at) => _unlocksOf(
    language,
    progress.log.where((event) => event.at.isBefore(at)),
  ).counts(_kindedCards(language));

  /// What the lesson that began at [since] unlocked in [language]: the words
  /// and rules that became known and the sentences that opened, or null when
  /// it unlocked none (#418).
  ({int words, int rules, int sentences})? unlockedSince(
    String language,
    DateTime since,
  ) {
    final before = unlockCountsBefore(language, since);
    final after = unlockCountsFor(language);
    final unlocked = (
      words: max(0, after.wordsKnown - before.wordsKnown),
      rules: max(0, after.rulesKnown - before.rulesKnown),
      sentences: max(0, after.sentencesOpen - before.sentencesOpen),
    );
    return unlocked.words + unlocked.rules + unlocked.sentences == 0
        ? null
        : unlocked;
  }

  /// The counts of every language the learner can choose, added up.
  UnlockCounts get unlockCountsAll => sumUnlockCounts(<UnlockCounts>[
    for (final choice in languageChoices) unlockCountsFor(choice.code),
  ]);

  /// How many words and rules of [language] are taught and not known yet:
  /// what a lesson's size waits on ([lessonRoom]).
  int inProgressIn(String language) {
    final gate = unlocksFor(language);
    return keptFor<int>(
      language,
      #inProgress,
      () => gate.inProgress(_kindedCards(language)),
    );
  }

  /// The rule [id], with the deck that gives it, from the course taught from
  /// the learner's language where it can; null if no deck has it.
  RuleEntry? ruleOf(String id) {
    final code = languageOfId(id);
    final native = courseNative(code);
    RuleEntry? found;
    for (final entry in decksHolding(id)) {
      for (final rule in entry.deck.rules) {
        if (rule.id != id) continue;
        if (entry.deck.native.code == native) return (rule: rule, deck: entry);
        found ??= (rule: rule, deck: entry);
      }
    }
    return found;
  }

  /// The card [id] from the decks, or null if none has it. Read one language
  /// at a time, only the decks of its language, which an id starts with.
  Card? cardById(String id) {
    // One language at a time, only the id's language can be loaded; read
    // whole, every deck is searched as it always was.
    final language = readsPerLanguage ? languageOfId(id) : '*';
    return keptFor<Map<String, Card>>(language, #cardsById, () {
      final byId = <String, Card>{};
      // Hidden decks a learner added are drilled too (D3), so a card of one
      // is found as any is.
      for (final entry in drillDecks) {
        if (language != '*' && entry.language.code != language) continue;
        for (final card in entry.cards) {
          byId.putIfAbsent(card.id, () => card);
        }
      }
      return byId;
    })[id];
  }

  /// What [need] is called: a word as its card writes it, with its reading,
  /// a rule by its name. The id where no deck has it.
  String needName(Need need) {
    if (need.kind == NeedKind.rule) {
      return ruleOf(need.id)?.rule.name ?? need.id;
    }
    final card = cardById(need.id);
    if (card == null) return need.id;
    return card.reading == null
        ? card.target
        : '${card.target} (${card.reading})';
  }

  /// What the learner has to know before any of [cards] not taught yet can be
  /// taught: the words of rules tables' cells and what sentences wait for
  /// ([Unlocks.isOpen]), each once, the words before the rules. Only what the
  /// course's decks have, so that each has a name ([needName]).
  List<Need> firstToLearn(String language, Iterable<Card> cards) {
    final gate = unlocksFor(language);
    final seen = <String>{};
    final words = <Need>[];
    final rules = <Need>[];
    for (final card in cards) {
      if (isTaught(card) || gate.isOpen(card)) continue;
      final word = card.rule?.word;
      final needs = <Need>[
        if (word != null && !gate.isWordKnown(word))
          (
            kind: NeedKind.word,
            id: word,
            level: gate.answers.of(word).level,
            known: gate.answers.countOf(word).known,
            total: gate.answers.countOf(word).total,
          ),
        if (gate.isClosed(card)) ...gate.waitingFor(card),
      ];
      for (final need in needs) {
        if (!seen.add(need.id)) continue;
        if (need.kind == NeedKind.word) {
          if (cardById(need.id) != null) words.add(need);
        } else if (ruleOf(need.id) != null) {
          rules.add(need);
        }
      }
    }
    return <Need>[...words, ...rules];
  }

  /// The session that practises the rule [id]: its cells taught so far
  /// revised, or, before any was taught, a lesson on its deck; null where
  /// there is nothing to practise or no deck gives the rule.
  DrillRequest? practiseRule(String id) {
    final found = ruleOf(id);
    if (found == null) return null;
    final deck = found.deck;
    final gate = unlocksFor(deck.language.code);
    if (gate.ruleStanding(id).level != MasteryLevel.fresh) {
      return DrillRequest.practice(deck.id);
    }
    final lesson = DrillRequest.lesson(
      language: deck.language.code,
      deckId: deck.id,
    );
    return lessonFor(lesson).isEmpty ? null : lesson;
  }

  /// Up to [count] forms of the rule [cell] belongs to, in its slot, on
  /// words the learner knows, [cell] first: what the rule card shows the
  /// rule making (#417).
  List<Card> ruleExamples(Card cell, {int count = 3}) {
    final rule = cell.rule;
    final entry = deckOf(cell);
    if (rule == null || entry == null) return <Card>[cell];
    final gate = unlocksFor(entry.language.code);
    final words = <String>{rule.word};
    final forms = <Card>[cell];
    for (final other in entry.cards) {
      if (forms.length >= count) break;
      final made = other.rule;
      if (made != null &&
          made.ruleId == rule.ruleId &&
          made.slot == rule.slot &&
          gate.isWordKnown(made.word) &&
          words.add(made.word)) {
        forms.add(other);
      }
    }
    return forms;
  }

  /// Every form of [cell]'s word in its rules table, in the table's order:
  /// the cells its answer shows beside the one asked. A rule is often one
  /// column, so the forms are the word's whole row.
  List<Card> ruleFormsOf(Card cell) {
    final rule = cell.rule;
    final entry = deckOf(cell);
    if (rule == null || entry == null) return <Card>[cell];
    return <Card>[
      for (final other in entry.cards)
        if (other.rule?.word == rule.word) other,
    ];
  }
}
