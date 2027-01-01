import 'assurance_model.dart';

// The vocabulary of a "Find my level" run (wiki/Plan-Placement-V2.md,
// sections 2 and 3): skills, mastery topics, the questions of the expert
// track and the split questions that check a composite miss.

/// The skills a run tests: Script is the learner's script where the language
/// has one (a language with two, such as Hindustani, has a second).
enum PlacementSkill { read, hear, say, write, script, secondScript }

/// The mastery topics of section 2.1, plus the questions a run asks outside
/// them.
enum PlacementTopic {
  /// Topic 1: long-sentence recognition.
  longRecognition,

  /// Topic 2: long-sentence reproduction.
  longReproduction,

  /// Topic 3: late-stage grammar.
  lateGrammar,

  /// Topic 4: minimal pairs.
  minimalPairs,

  /// Topic 5: complex words.
  complexWords,

  /// Topic 6: Say, by the meaning of a word.
  sayByMeaning,

  /// Topic 7: script read and write.
  scriptReadWrite,

  /// An extra question for a skill still short of the target.
  topUp,

  /// A vocabulary question of positioning (section 5.3).
  positioning,

  /// The grammar bisection that ends positioning (section 5.3, point 6).
  grammarLevel,
}

/// Why a question is asked.
enum PlacementQuestionRole {
  /// A question of a mastery topic.
  base,

  /// One more of the same kind after a miss.
  recheck,

  /// One of the two single-part questions after a composite miss.
  split,

  /// The question after a closed case that tells hearing from spelling or
  /// pronunciation from vocabulary.
  isolating,

  /// An extra question for a skill short of the target.
  topUp,

  /// A positioning probe at a deck.
  probe,

  /// A grammar bisection probe.
  grammar,
}

/// The name of a question in the plan (section 2.1 and 3.1).
enum PlacementVariant {
  k1('K1'),
  k1b('K1b'),
  k2('K2'),
  k2b('K2b'),
  w1('W1'),
  w1b('W1b'),
  w2('W2'),
  w2b('W2b'),
  g1('G1'),
  g1b('G1b'),
  g2('G2'),
  g2b('G2b'),
  g3('G3'),
  g3b('G3b'),
  r1('R1'),
  r2('R2'),
  r2b('R2b'),
  p1('P1'),
  p2('P2'),
  y1('Y1'),
  y2('Y2'),
  y3('Y3'),
  sr('SR'),
  srb('SRb'),
  sw('SW'),
  sx('SX'),
  sr2('SR2'),
  srb2('SRb2'),
  sw2('SW2'),
  sx2('SX2'),
  s1('S1'),
  s2('S2'),
  isolating('I1'),

  /// A top-up question for a skill short of the target.
  topUp('T'),

  /// A positioning probe.
  probe('V'),

  /// A grammar bisection probe.
  grammar('GR');

  const PlacementVariant(this.label);

  /// The plan's name for it: `K1`, `SR2`, `T`, `V`, `GR`.
  final String label;
}

/// One question the run asks, as the next step of the controller.
///
/// The caller draws an item from the deck [deck] (a hard one of the last
/// deck for the expert track, see section 2.2), asks it, and says whether it
/// was answered right. [shortlistPick] (0 to 4) is a seeded choice among the
/// five hardest candidates, so two runs do not ask the same five.
class PlacementQuestionRequest {
  const PlacementQuestionRequest({
    required this.number,
    required this.role,
    required this.topic,
    required this.variant,
    required this.kind,
    required this.skills,
    required this.deck,
    required this.percentile,
    required this.shortlistPick,
    this.originVariant,
  });

  /// 1 for the first question of the run.
  final int number;

  final PlacementQuestionRole role;

  final PlacementTopic topic;

  /// The question's name in the plan: `K1`, `K2`, `R1`, `R2`, `G1`, `G2`,
  /// `W1`, `W2`, `P1`, `P2`, `Y1` to `Y3`, `SR`, `SW`, `SX` (a second script
  /// adds a `2`), `S1` and `S2` for a split, `I1` for an isolating question,
  /// `T` for a top-up, `V` for a positioning probe, `GR` for grammar. A
  /// recheck keeps the name of the question it checks. Letters ending in `b`
  /// are the second question of a topic whose two kinds are not both
  /// available (a language with no script has no `K1`).
  final PlacementVariant variant;

  /// What the model takes the answer to be (its slip and guess rates).
  final PlacementQuestionKind kind;

  /// The skills a right answer is evidence for.
  final List<PlacementSkill> skills;

  /// The deck index to draw from.
  final int deck;

  /// [deck] as a percentile of the path, 0 to 100.
  final double percentile;

  final int shortlistPick;

  /// For a split or an isolating question, the name of the base question
  /// whose miss it checks (`K1`, `W2`, ...); null for any other question.
  /// The caller hands that question back to the question builder as
  /// `failed`.
  final PlacementVariant? originVariant;

  @override
  String toString() =>
      'Q$number ${variant.label} ${role.name} ${kind.name} '
      '${skills.map((s) => s.name).join('+')} deck $deck';
}
