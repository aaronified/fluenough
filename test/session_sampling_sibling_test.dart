// A deck whose only reviewed pair is a word's forms (a grammar question, which
// a word is asked only beside its sibling forms) still has its known cards
// sampled: Today builds, and the due known card is shown (APP-CORE-006).
import 'package:fluenough/core/models/card.dart';
import 'package:fluenough/core/models/drill_mode.dart';
import 'package:fluenough/core/scheduling/fsrs.dart';
import 'package:fluenough/core/scheduling/session_queue.dart';
import 'package:flutter_test/flutter_test.dart';

Card _word(String id, String target, String native) => Card(
  id: id,
  deckId: 'te-en-words',
  target: target,
  native: native,
  pos: 'noun',
);

void main() {
  test('a known pair in a forms question is sampled, with no other state in '
      'its deck', () {
    final now = DateTime(2026, 12, 1, 9);
    final amma = _word('te-1', 'ammaki', 'to mother');
    final loc = _word('te-2', 'ammalō', 'in mother');
    final known = FsrsState(
      stability: 20,
      difficulty: 5,
      repetitions: 3,
      intervalDays: 20,
      dueAt: now.subtract(const Duration(days: 1)),
      lastReviewAt: now.subtract(const Duration(days: 30)),
      recallAtReview: 0.92,
    );

    final queue = SessionQueue.build(
      cards: <Card>[amma],
      stateOf: (card, mode) =>
          card.id == 'te-1' && mode == DrillMode.grammar ? known : null,
      hasVoice: (_) => false,
      now: now,
      newCardLimit: 0,
      siblingsOf: (card) => card.id == 'te-1' ? <Card>[loc] : const <Card>[],
      sampleKnown: true,
    );

    expect(queue.due.map((i) => (i.card.id, i.mode)), <(String, DrillMode)>[
      ('te-1', DrillMode.grammar),
    ]);
  });
}
