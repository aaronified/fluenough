import 'dart:convert';

import 'dictionary_entry.dart';

/// The pack format this app reads (wiki Dictionary-Pack-Format, "Manifest":
/// a reader refuses a major number it does not know).
const int dictionaryFormat = 1;

/// A file of a pack that the manifest lists: its name in the pack folder,
/// its size and its SHA-256.
class PackShard {
  const PackShard({
    required this.file,
    required this.bytes,
    required this.sha256,
    required this.first,
    required this.start,
    required this.count,
  });

  /// [json] is one of the manifest's `entries`, `index` or `gloss` rows.
  /// An index or gloss shard has no `n` and counts its keys as `keys`.
  factory PackShard.fromJson(Map<String, Object?> json) {
    final file = json['f'];
    final first = json['first'];
    if (file is! String || first is! String) {
      throw const DictionaryFormatException('a shard has no file or first');
    }
    return PackShard(
      file: file,
      bytes: _int(json['bytes']) ?? 0,
      sha256: json['sha256'] is String ? json['sha256']! as String : '',
      first: first,
      start: _int(json['n']) ?? 0,
      count: _int(json['count']) ?? _int(json['keys']) ?? 0,
    );
  }

  final String file;
  final int bytes;
  final String sha256;

  /// The first headword (entry shard) or key (index and gloss shards).
  final String first;

  /// An entry shard's first entry number; 0 for the others.
  final int start;

  /// How many entries (entry shard) or keys (the others) it holds.
  final int count;
}

/// A source the pack credits: Wiktionary, Tatoeba, the app's engines.
class PackSource {
  const PackSource({
    required this.name,
    this.licence,
    this.licenceUrl,
    this.via,
    this.pageUrl,
    this.dump,
    this.adapted = false,
  });

  factory PackSource.fromJson(Map<String, Object?> json) => PackSource(
    name: _text(json['name']) ?? '',
    licence: _text(json['licence']),
    licenceUrl: _text(json['licence_url']),
    via: _text(json['via']),
    pageUrl: _text(json['page_url']),
    dump: _text(json['dump']),
    adapted: json['adapted'] == true,
  );

  final String name;
  final String? licence;
  final String? licenceUrl;
  final String? via;

  /// A template for the original's page: `{title}` or `{id}` stands for the
  /// headword or the sentence's id.
  final String? pageUrl;

  /// The date of the dump the data was taken from.
  final String? dump;

  /// Whether the tools shortened, filtered or re-arranged the source.
  final bool adapted;

  /// [pageUrl] for the headword [title], or null when the source has none.
  Uri? pageFor(String title) {
    final template = pageUrl;
    if (template == null || !template.contains('{title}')) return null;
    return Uri.tryParse(
      template.replaceAll('{title}', Uri.encodeComponent(title)),
    );
  }

  /// [pageUrl] for the sentence [id], or null when the source has none.
  Uri? sentenceFor(int id) {
    final template = pageUrl;
    if (template == null || !template.contains('{id}')) return null;
    return Uri.tryParse(template.replaceAll('{id}', '$id'));
  }
}

/// A letter of the language's alphabet and the first entry under it.
typedef JumpLetter = ({String letter, int entry});

/// The small file a reader opens first: everything it needs but the data.
class PackManifest {
  const PackManifest({
    required this.language,
    required this.name,
    required this.version,
    required this.complete,
    required this.reviewed,
    required this.licence,
    required this.licenceUrl,
    required this.minApp,
    required this.sources,
    required this.fieldSources,
    required this.stripMarks,
    required this.lowercase,
    required this.alphabet,
    required this.jump,
    required this.entryCount,
    required this.formCount,
    required this.tagsets,
    required this.entries,
    required this.index,
    required this.gloss,
  });

  /// Reads the manifest's text. Throws a [DictionaryFormatException] when it
  /// is not JSON, is of another major format, or lacks what a reader needs.
  factory PackManifest.parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (e) {
      throw DictionaryFormatException('the manifest is not JSON: ${e.message}');
    }
    if (json is! Map<String, Object?>) {
      throw const DictionaryFormatException('the manifest is not an object');
    }
    final format = _int(json['format']);
    if (format != dictionaryFormat) {
      throw DictionaryFormatException(
        'format $format is not $dictionaryFormat',
      );
    }
    final language = _text(json['language']);
    final version = _text(json['version']);
    final search = json['search'];
    if (language == null ||
        version == null ||
        search is! Map<String, Object?>) {
      throw const DictionaryFormatException('the manifest is incomplete');
    }
    final counts = json['counts'];
    final entries = _shards(json['entries']);
    if (entries.isEmpty) {
      throw const DictionaryFormatException('the manifest lists no entries');
    }
    return PackManifest(
      language: language,
      name: _text(json['name']) ?? language,
      version: version,
      complete: json['state'] != 'partial',
      reviewed: json['reviewed'] == true,
      licence: _text(json['licence']),
      licenceUrl: _text(json['licence_url']),
      minApp: _text(json['min_app']),
      sources: <String, PackSource>{
        if (json['sources'] case final Map<String, Object?> table)
          for (final e in table.entries)
            if (e.value case final Map<String, Object?> source)
              e.key: PackSource.fromJson(source),
      },
      fieldSources: <String, String>{
        if (json['field_sources'] case final Map<String, Object?> table)
          for (final e in table.entries)
            if (e.value is String) e.key: e.value! as String,
      },
      stripMarks: search['strip_marks'] == true,
      lowercase: search['lowercase'] != false,
      alphabet: <String>[
        for (final a in _list(json['alphabet']))
          if (a is String) a,
      ],
      jump: <JumpLetter>[
        for (final j in _list(json['jump']))
          if (j is Map<String, Object?> && j['l'] is String && j['n'] is int)
            (letter: j['l']! as String, entry: j['n']! as int),
      ],
      entryCount: counts is Map<String, Object?>
          ? _int(counts['entries']) ?? 0
          : 0,
      formCount: counts is Map<String, Object?>
          ? _int(counts['forms']) ?? 0
          : 0,
      tagsets: <List<String>>[
        for (final t in _list(json['tagsets']))
          <String>[
            for (final tag in _list(t))
              if (tag is String) tag,
          ],
      ],
      entries: entries,
      index: _shards(json['index']),
      gloss: _shards(json['gloss']),
    );
  }

  final String language;
  final String name;

  /// The source dump's date, `YYYY-MM-DD`: a pack is versioned by its
  /// sources. `-N` follows when the pack was built again from the same dump,
  /// so that it sorts after the pack it replaces.
  final String version;

  /// False for a pack marked `partial`: still growing.
  final bool complete;

  /// False until a native reviewer has read the spot-check sheet.
  final bool reviewed;

  final String? licence;
  final String? licenceUrl;

  /// The oldest app that reads the pack.
  final String? minApp;

  /// The sources by code: `w` Wiktionary, `t` Tatoeba, `e` the app's engines.
  final Map<String, PackSource> sources;

  /// Entry field to source code (`s.ex` is a sense's examples).
  final Map<String, String> fieldSources;

  /// Whether a key drops combining marks, and whether it is lower-cased.
  final bool stripMarks;
  final bool lowercase;

  /// The language's letters in order, and the first entry of each.
  final List<String> alphabet;
  final List<JumpLetter> jump;

  final int entryCount;
  final int formCount;

  /// The distinct forms tag lists, which forms rows refer to by position.
  final List<List<String>> tagsets;

  /// The entry, index and gloss shards, in order.
  final List<PackShard> entries;
  final List<PackShard> index;
  final List<PackShard> gloss;
}

List<PackShard> _shards(Object? value) => <PackShard>[
  for (final v in _list(value))
    if (v is Map<String, Object?>) PackShard.fromJson(v),
];

String? _text(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

int? _int(Object? value) => value is int ? value : null;

List<Object?> _list(Object? value) =>
    value is List<Object?> ? value : const <Object?>[];
