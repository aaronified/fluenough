// Catalog.byId answers from a map (wiki/Plan-Refactor.md, batch 1). The map
// must answer exactly as the walk it replaced did: the decks first, then the
// hidden decks, and of two entries with one id the first.

import 'package:fluenough/app/deck_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/kinds_course.dart';

/// The walk [Catalog.byId] was before the map.
DeckEntry? _walk(Catalog catalog, String id) {
  for (final entry in catalog.decks) {
    if (entry.id == id) return entry;
  }
  for (final entry in catalog.hidden) {
    if (entry.id == id) return entry;
  }
  return null;
}

/// [entry]'s deck once more, as another entry from another file.
DeckEntry _again(DeckEntry entry) =>
    DeckEntry(path: '${entry.path}.again', deck: entry.deck);

void main() {
  final parsed = DeckCatalog.parseAll(kindsCourse());

  test('the course has decks and a hidden deck to ask for', () {
    expect(parsed.decks.length, greaterThan(3));
    expect(parsed.hidden, hasLength(1));
  });

  test('every id, and an unknown one, finds what the walk found', () {
    final ids = <String>[
      for (final entry in parsed.decks) entry.id,
      for (final entry in parsed.hidden) entry.id,
      'zz-en-nada',
      '',
    ];
    for (final id in ids) {
      expect(parsed.byId(id), same(_walk(parsed, id)), reason: id);
    }
    expect(parsed.byId('zz-en-nada'), isNull);
  });

  test('of two decks with one id the first wins, and a deck wins over a '
      'hidden deck', () {
    final first = parsed.decks.first;
    final second = parsed.decks[1];
    final hidden = parsed.hidden.single;
    final catalog = Catalog(
      decks: <DeckEntry>[
        ...parsed.decks,
        // The first deck's id a second time, later in the list.
        _again(first),
      ],
      hidden: <DeckEntry>[
        // A shown deck's id among the hidden decks, and the hidden deck's id
        // twice.
        _again(second),
        hidden,
        _again(hidden),
      ],
      broken: const <BrokenDeck>[],
    );
    final ids = <String>{
      for (final entry in catalog.decks) entry.id,
      for (final entry in catalog.hidden) entry.id,
      'zz-en-nada',
    };
    for (final id in ids) {
      expect(catalog.byId(id), same(_walk(catalog, id)), reason: id);
    }
    expect(catalog.byId(first.id), same(first));
    expect(catalog.byId(second.id), same(second));
    expect(catalog.byId(hidden.id), same(hidden));
    // Asked again, the same answers.
    expect(catalog.byId(first.id), same(first));
    expect(catalog.byId('zz-en-nada'), isNull);
  });

  test('a catalog with no decks finds none', () {
    expect(Catalog.empty.byId('zz-en-words'), isNull);
  });
}
