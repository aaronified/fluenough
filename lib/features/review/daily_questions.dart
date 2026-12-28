import '../../app/app_state.dart';
import '../../core/models/deck.dart';
import '../../core/review/facets.dart';
import '../../core/review/question_generator.dart';
import '../../core/review/review_pairs.dart';
import '../../core/review/review_question.dart';
import '../../core/review/review_queue.dart';
import 'review_waiting.dart';

/// The daily questions the reviewer could be asked now, the weakest data
/// first (#519): written from the decks of the courses they review, or of
/// [only] that course, less what they answered, and what they put off today.
/// Empty with reviewing off or no course ticked. The cards the deck builders asked about come
/// first, with their question (2026-11-06).
///
/// A card the reviewer has already marked, right or wrong, is not asked
/// about again: their answer on it stands. A builder's doubt about one part
/// is still asked until that part has an answer of its own.
///
/// The Wiktionary import lists picture proposals (#523) in its report and
/// nothing keeps them in the decks yet, so there are none to ask about:
/// whatever persists them hands them to [generateQuestions] as `images`.
List<ReviewQuestion> dailyQuestionsOf(AppState state, {ReviewPair? only}) {
  final reviewing = state.reviewing;
  if (!reviewing.on) return const <ReviewQuestion>[];
  final pairs = only == null ? reviewPairsOf(state) : <ReviewPair>{only};
  final marked = <String>{};
  final answered = <(String, Facet)>{};
  for (final deck in reviewing.reviews.decks.values) {
    for (final MapEntry(key: card, value: review) in deck.cards.entries) {
      if (review.marked) marked.add(card);
      for (final facet in review.facets.keys) {
        answered.add((card, facet));
      }
    }
  }
  bool settled(ReviewQuestion q) => switch (q.kind) {
    QuestionKind.builder => answered.contains((q.card, q.facet)),
    QuestionKind.meaning =>
      marked.contains(q.card) || answered.contains((q.card, Facet.meaning)),
    QuestionKind.example =>
      marked.contains(q.card) || answered.contains((q.card, Facet.example)),
    QuestionKind.sound =>
      marked.contains(q.card) || answered.contains((q.card, Facet.audio)),
    QuestionKind.confusable || QuestionKind.image => marked.contains(q.card),
  };
  final questions = generateQuestions(
    <Deck>[
      for (final entry in state.decks)
        if (pairs.contains(pairOf(entry))) entry.deck,
    ],
    skip: reviewing.questions.hiddenOn(reviewing.today),
    queue: state.deckDownloads?.reviewQueue ?? ReviewQueue.empty,
  );
  return <ReviewQuestion>[
    for (final q in questions)
      if (!settled(q)) q,
  ];
}
