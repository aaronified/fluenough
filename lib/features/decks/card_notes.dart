import '../../core/models/card.dart';

export '../../core/models/card_pairs.dart' show pairsOf;

/// How the screens read a card's notes, which the B1 format made a list of
/// typed notes (`NoteKind`, ADR-0036): a pair note names a word that sounds
/// almost the same, a region note names the regions it is about, and every
/// other note is prose to show.

/// The texts of [card]'s notes a card's face shows, in order: every note
/// but a pair note, whose text goes with its partner's warning instead.
/// Empty when it has none.
List<String> shownNotes(Card card) => <String>[
  for (final note in shownNoteList(card)) note.text,
];

/// [shownNotes] as notes: the pool the answer reveal shows one from at a
/// time ([NoteRotation]). Unlike [proseNoteList] it keeps the homograph and
/// lookalike notes, as the reveal shows no warning box for them.
List<CardNote> shownNoteList(Card card) => <CardNote>[
  for (final note in card.notes)
    if (note.kind != NoteKind.pair && note.text.trim().isNotEmpty) note,
];

/// [shownNotes] as one block of text, a note a line, or null when there is
/// none: what "Suggest a change" shows under Now for the notes.
String? notesText(Card card) {
  final notes = shownNotes(card);
  return notes.isEmpty ? null : notes.join('\n');
}

/// [card]'s region note: its first note that names regions of its
/// language's path, or null.
CardNote? regionNoteOf(Card card) {
  for (final note in card.notes) {
    if (note.regions.isNotEmpty) return note;
  }
  return null;
}

/// The texts of [card]'s notes as prose, for the notes block of its sheet or
/// teach card: every note but one that is a warning of its own, a pair note
/// (a sound-alike), a homograph or a lookalike, whose text goes with its
/// partner ([lookalikesOf], [pairsOf]).
List<String> proseNotes(Card card) => <String>[
  for (final note in proseNoteList(card)) note.text,
];

/// [proseNotes] as notes: the pool the teach card shows one from at a time ([NoteRotation]).
List<CardNote> proseNoteList(Card card) => <CardNote>[
  for (final note in card.notes)
    if (note.kind != NoteKind.pair &&
        note.kind != NoteKind.homograph &&
        note.kind != NoteKind.lookalike &&
        note.text.trim().isNotEmpty)
      note,
];

/// The words [card] looks like but does not sound like, by card id where
/// the note names one: its homograph and lookalike notes, in order, each
/// with the note's text, which says how the spelling differs.
List<({String? id, String? text})> lookalikesOf(
  Card card,
) => <({String? id, String? text})>[
  for (final note in card.notes)
    if (note.kind == NoteKind.homograph || note.kind == NoteKind.lookalike)
      (id: note.ref, text: note.text.trim().isEmpty ? null : note.text.trim()),
];
