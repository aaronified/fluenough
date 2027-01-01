import 'card.dart';

/// The words [card] sounds almost like, by card id, each once and in order:
/// its `pair`, then the partner of each of its pair notes, with that note's
/// text where it has one (the care note).
List<({String id, String? care})> pairsOf(Card card) {
  final seen = <String>{};
  final out = <({String id, String? care})>[];
  String? careFor(String id) {
    for (final note in card.notes) {
      if (note.kind == NoteKind.pair &&
          note.ref == id &&
          note.text.trim().isNotEmpty) {
        return note.text;
      }
    }
    return null;
  }

  void add(String? id) {
    if (id == null || !seen.add(id)) return;
    out.add((id: id, care: careFor(id)));
  }

  add(card.pair);
  for (final note in card.notes) {
    if (note.kind == NoteKind.pair) add(note.ref);
  }
  return out;
}
