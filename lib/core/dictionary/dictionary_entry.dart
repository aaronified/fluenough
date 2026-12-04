/// One word of a dictionary pack, as the pack's entry shards write it (wiki
/// Dictionary-Pack-Format, "Entry object"). Pure Dart.
library;

/// A pack that cannot be read: a file missing, damaged, or of a format this
/// app does not know.
class DictionaryFormatException implements Exception {
  const DictionaryFormatException(this.message);

  final String message;

  @override
  String toString() => 'DictionaryFormatException: $message';
}

/// An example sentence with its English translation.
class DictionaryExample {
  const DictionaryExample({
    required this.text,
    required this.translation,
    required this.source,
    this.id,
    this.by,
    this.translationId,
    this.translationBy,
  });

  factory DictionaryExample.fromJson(Map<String, Object?> json) =>
      DictionaryExample(
        text: _text(json['t']) ?? '',
        translation: _text(json['tr']) ?? '',
        source: _text(json['s']) ?? '',
        id: _int(json['id']),
        by: _text(json['by']),
        translationId: _int(json['tid']),
        translationBy: _text(json['tby']),
      );

  /// The sentence, in the language learned.
  final String text;

  /// Its English translation.
  final String translation;

  /// The pack's source code: `w` Wiktionary, `t` Tatoeba.
  final String source;

  /// A Tatoeba sentence's id and contributor, and its translation's: the
  /// credit its licence needs. Null for Wiktionary's.
  final int? id;
  final String? by;
  final int? translationId;
  final String? translationBy;
}

/// One numbered meaning of an entry.
class DictionarySense {
  const DictionarySense({
    required this.gloss,
    this.tags = const <String>[],
    this.examples = const <DictionaryExample>[],
    this.synonyms = const <String>[],
  });

  factory DictionarySense.fromJson(Map<String, Object?> json) =>
      DictionarySense(
        gloss: _text(json['g']) ?? '',
        tags: _texts(json['t']),
        examples: _examples(json['ex']),
        synonyms: _texts(json['syn']),
      );

  /// The English gloss; a gloss with a parent reads `parent: child`.
  final String gloss;

  /// Register, region or topic tags, as the source writes them.
  final List<String> tags;

  /// Wiktionary's examples of this sense.
  final List<DictionaryExample> examples;

  /// Synonyms, as headwords of the same pack.
  final List<String> synonyms;
}

/// A row of an entry's forms table: an inflected form and its grammar tags.
class DictionaryForm {
  const DictionaryForm({required this.form, required this.tags});

  final String form;

  /// The grammar tags (`plural`, `first-person`, ...), sorted.
  final List<String> tags;
}

/// A base word of one part of speech.
class DictionaryEntry {
  const DictionaryEntry({
    required this.number,
    required this.headword,
    required this.pos,
    required this.senses,
    this.gender,
    this.ipa,
    this.narrowIpa,
    this.reading,
    this.otherForms = const <String>[],
    this.forms = const <DictionaryForm>[],
    this.examples = const <DictionaryExample>[],
    this.etymology,
    this.related = const <String>[],
    this.derived = const <String>[],
    this.antonyms = const <String>[],
  });

  /// Reads one line of an entry shard. [number] is the entry's place in the
  /// pack; [tagsets] is the manifest's table the forms rows refer to.
  factory DictionaryEntry.fromJson(
    Map<String, Object?> json, {
    required int number,
    required List<List<String>> tagsets,
  }) {
    final headword = _text(json['h']);
    final pos = _text(json['p']);
    if (headword == null || pos == null) {
      throw DictionaryFormatException('entry $number has no headword');
    }
    final rel = json['rel'];
    final relations = rel is Map<String, Object?> ? rel : null;
    return DictionaryEntry(
      number: number,
      headword: headword,
      pos: pos,
      gender: _text(json['g']),
      ipa: _text(json['ipa']),
      narrowIpa: _text(json['ph']),
      reading: _text(json['rd']),
      otherForms: _texts(json['hf']),
      senses: <DictionarySense>[
        for (final s in _list(json['s']))
          if (s is Map<String, Object?>) DictionarySense.fromJson(s),
      ],
      forms: <DictionaryForm>[
        for (final row in _list(json['fm']))
          if (row is List<Object?> && row.length == 2 && row[0] is String)
            DictionaryForm(
              form: row[0]! as String,
              tags: switch (row[1]) {
                final int t when t >= 0 && t < tagsets.length => tagsets[t],
                _ => const <String>[],
              },
            ),
      ],
      examples: _examples(json['ex']),
      etymology: _text(json['ety']),
      related: _texts(relations?['rel']),
      derived: _texts(relations?['der']),
      antonyms: _texts(relations?['ant']),
    );
  }

  /// The entry's place in its pack: stable inside one pack version only.
  final int number;

  /// The headword, NFC.
  final String headword;

  /// The part of speech code: `noun`, `verb`, `adj`, ...
  final String pos;

  /// Gender letters of `m f n`, in that order (`m`, `f`, `mf`).
  final String? gender;

  /// Broad IPA, no slashes, and narrow IPA in square brackets: both from the
  /// app's own engines, shown only when the pack has them.
  final String? ipa;
  final String? narrowIpa;

  /// The reading in Latin letters, where the pack has one.
  final String? reading;

  /// The headword in its other script (Hindustani's second script).
  final List<String> otherForms;

  /// At least one numbered meaning.
  final List<DictionarySense> senses;

  /// The inflected forms: rows of this base word, never entries.
  final List<DictionaryForm> forms;

  /// Examples not tied to one sense (Tatoeba's).
  final List<DictionaryExample> examples;

  /// Where the word comes from, cut to a sentence end.
  final String? etymology;

  /// Headwords of this pack: related, derived and opposite words.
  final List<String> related;
  final List<String> derived;
  final List<String> antonyms;

  /// What names the entry beyond its pack version: `headword#pos`, as a
  /// content report or a link needs it.
  String get id => '$headword#$pos';
}

String? _text(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

int? _int(Object? value) => value is int ? value : null;

List<Object?> _list(Object? value) =>
    value is List<Object?> ? value : const <Object?>[];

List<String> _texts(Object? value) => <String>[
  for (final v in _list(value))
    if (v is String) v,
];

List<DictionaryExample> _examples(Object? value) => <DictionaryExample>[
  for (final v in _list(value))
    if (v is Map<String, Object?>) DictionaryExample.fromJson(v),
];
