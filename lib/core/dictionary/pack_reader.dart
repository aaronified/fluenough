import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../review/fix_text.dart' show nfc;
import 'dictionary_entry.dart';
import 'dictionary_key.dart';
import 'headword_group.dart' show sharesCard;
import 'pack_manifest.dart';

/// Reads one file of an installed pack by its name in the pack folder
/// (`manifest.json`, `e0000.jsonl.gz`); null when it is not there.
typedef PackFileRead = Future<Uint8List?> Function(String file);

/// Unzips and splits one shard into its lines. Pure, so that a screen can run
/// it on an isolate ([ShardDecoder]) and the UI thread never pays for it.
List<String> decodeShardLines(Uint8List bytes) {
  final lines = utf8.decode(gzip.decode(bytes)).split('\n');
  if (lines.isNotEmpty && lines.last.isEmpty) lines.removeLast();
  return lines;
}

/// Turns the bytes of a gzip shard into its lines, somewhere: in place (the
/// default, [decodeShardLines]) or on an isolate.
typedef ShardDecoder = Future<List<String>> Function(Uint8List bytes);

/// How a search result was found, best first.
enum DictionaryMatch {
  /// The query is the headword (or its other script, or its reading).
  headword,

  /// The query is an inflected form: the result is the base word.
  form,

  /// The headword starts with the query.
  prefix,

  /// An English gloss holds the query.
  gloss,
}

/// A search result: the entry, and how it was found.
class DictionaryHit {
  const DictionaryHit({required this.entry, required this.match, this.form});

  final DictionaryEntry entry;
  final DictionaryMatch match;

  /// For a [DictionaryMatch.form]: the row of the entry's forms table the
  /// query is, so that the screen can say "pies is a form of pie".
  final DictionaryForm? form;
}

/// Opens a pack and answers lookups and searches without ever loading it
/// whole (wiki Dictionary-Pack-Format): the manifest is read once; a key is
/// found by binary search over the index shards' first keys and then inside
/// the one shard; an entry is read from its own shard. Pure Dart, written
/// against the format page and `tools/dictionary_pack.py`, not the builder.
class DictionaryPackReader {
  DictionaryPackReader._(
    this.manifest,
    this._read,
    this._cacheShards,
    this._decoder,
  );

  /// Reads the manifest and returns a reader over the pack [read] gives.
  /// Throws a [DictionaryFormatException] when the manifest is missing,
  /// damaged or of a format this app does not read.
  static Future<DictionaryPackReader> open(
    PackFileRead read, {
    int cacheShards = 12,
    ShardDecoder? decoder,
  }) async {
    final bytes = await read('manifest.json');
    if (bytes == null) {
      throw const DictionaryFormatException('the pack has no manifest');
    }
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const DictionaryFormatException('the manifest is not UTF-8');
    }
    return DictionaryPackReader._(
      PackManifest.parse(text),
      read,
      cacheShards < 1 ? 1 : cacheShards,
      decoder,
    );
  }

  final PackManifest manifest;
  final PackFileRead _read;

  /// Decoded shards, the last few: a search touches an index shard and a
  /// few entry shards, and typing the next letter touches the same ones.
  final Map<String, Future<List<String>>> _cache =
      <String, Future<List<String>>>{};
  final int _cacheShards;
  final ShardDecoder? _decoder;

  /// [text] as the pack's keys are folded.
  String fold(String text) => foldKey(
    text,
    stripMarks: manifest.stripMarks,
    lowercase: manifest.lowercase,
  );

  /// The pack's NOTICE.md, which the entry screen's credits line shows, or
  /// null when the pack has none.
  Future<String?> notice() async {
    final bytes = await _read('NOTICE.md');
    if (bytes == null) return null;
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return null;
    }
  }

  // --- entries ---

  /// Entry number [n]. Throws a [DictionaryFormatException] when the pack
  /// has none.
  Future<DictionaryEntry> entry(int n) async {
    final shards = manifest.entries;
    var low = 0;
    var high = shards.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (shards[mid].start <= n) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    final shard = shards[low];
    if (n < shard.start || n >= shard.start + shard.count) {
      throw DictionaryFormatException('the pack has no entry $n');
    }
    final lines = await _lines(shard.file);
    final at = n - shard.start;
    if (at >= lines.length) {
      throw DictionaryFormatException('${shard.file} has no line $at');
    }
    final Object? json;
    try {
      json = jsonDecode(lines[at]);
    } on FormatException {
      throw DictionaryFormatException('entry $n is not JSON');
    }
    if (json is! Map<String, Object?>) {
      throw DictionaryFormatException('entry $n is not an object');
    }
    return DictionaryEntry.fromJson(json, number: n, tagsets: manifest.tagsets);
  }

  /// Up to [count] entries from number [start], in the language's order: the
  /// list a screen shows when nothing is searched, from a jump letter.
  Future<List<DictionaryEntry>> range(int start, int count) async {
    final end = start + count < manifest.entryCount
        ? start + count
        : manifest.entryCount;
    return <DictionaryEntry>[
      for (var n = start < 0 ? 0 : start; n < end; n++) await entry(n),
    ];
  }

  /// For each entry, 1 when it opens a card of the list (the first entry of
  /// its headword, [sharesCard]) and 0 when it joins the one before. Reads
  /// every entry shard once, one after the other and not into the shard
  /// cache (the shards near the screen stay in it), and takes only each
  /// line's headword. [yieldNow] is awaited now and then, to hand the thread
  /// back. A shard that cannot be read throws.
  Future<Uint8List> cardStarts({Future<void> Function()? yieldNow}) async {
    final starts = Uint8List(manifest.entryCount);
    String? before;
    for (final shard in manifest.entries) {
      final lines = await _decode(shard.file);
      for (var i = 0; i < shard.count && i < lines.length; i++) {
        if (i % 1000 == 999 && yieldNow != null) await yieldNow();
        final headword = _headwordOf(lines[i]);
        final n = shard.start + i;
        if (n >= starts.length) break;
        if (before == null || !sharesCard(before, headword)) starts[n] = 1;
        before = headword;
      }
    }
    return starts;
  }

  static final RegExp _firstField = RegExp(r'^\{"h":("(?:[^"\\]|\\.)*")');

  /// The headword of a shard line: read from the start of the line when it
  /// opens with it (the pack builder writes it first), else the whole line is
  /// parsed.
  static String _headwordOf(String line) {
    final quick = _firstField.firstMatch(line)?.group(1);
    final Object? value = quick != null
        ? jsonDecode(quick)
        : (jsonDecode(line) as Map<String, Object?>)['h'];
    return value is String ? value : '';
  }

  // --- lookups ---

  /// The numbers of the entries whose headword, other-script headword or
  /// reading folds to the key of [text], in pack order.
  Future<List<int>> headwordNumbers(String text) async {
    final key = fold(text.trim());
    if (key.isEmpty) return const <int>[];
    final numbers = <int>[];
    await _scan(
      manifest.index,
      key,
      prefix: false,
      visit: (row) {
        numbers.addAll(_numbers(row, 1));
        return true;
      },
    );
    return numbers;
  }

  /// The entries whose headword is exactly [headword] (NFC, no folding): a
  /// related-word link to follow. Several when one spelling is two parts of
  /// speech.
  Future<List<DictionaryEntry>> byHeadword(String headword) async {
    final exact = nfc(headword.trim());
    final entries = <DictionaryEntry>[];
    for (final n in await headwordNumbers(exact)) {
      final e = await entry(n);
      if (e.headword == exact) entries.add(e);
    }
    return entries;
  }

  /// Searches for [query] and returns up to [limit] entries, best first:
  /// the exact headword (the spelling as typed before its accent-folded
  /// siblings), then an inflected form (the base word, with the row), then
  /// headwords that start with the query, then entries whose English gloss
  /// holds it. An entry appears once, at its best.
  Future<List<DictionaryHit>> search(String query, {int limit = 30}) async {
    final typed = nfc(query.trim());
    final key = fold(typed);
    if (key.isEmpty || limit <= 0) return const <DictionaryHit>[];
    final found = <int, DictionaryMatch>{};

    final exactHeadwords = <int>[];
    final exactForms = <int>[];
    await _scan(
      manifest.index,
      key,
      prefix: false,
      visit: (row) {
        exactHeadwords.addAll(_numbers(row, 1));
        exactForms.addAll(_numbers(row, 2));
        return true;
      },
    );
    for (final n in exactHeadwords) {
      found.putIfAbsent(n, () => DictionaryMatch.headword);
    }
    for (final n in exactForms) {
      found.putIfAbsent(n, () => DictionaryMatch.form);
    }
    if (found.length < limit) {
      // Prefix hits stop at about half the limit, after the exact ones: a
      // short English query ("cat") starts hundreds of headwords, and would
      // leave no room for the entries whose gloss it is (gato).
      final prefixCap = found.length + (limit + 1) ~/ 2;
      await _scan(
        manifest.index,
        key,
        prefix: true,
        visit: (row) {
          for (final n in _numbers(row, 1)) {
            if (found.length >= prefixCap) break;
            found.putIfAbsent(n, () => DictionaryMatch.prefix);
          }
          return found.length < prefixCap;
        },
      );
    }
    if (found.length < limit) {
      for (final n in await _glossNumbers(key)) {
        found.putIfAbsent(n, () => DictionaryMatch.gloss);
      }
    }

    final hits = <DictionaryHit>[];
    for (final MapEntry(key: n, value: match) in found.entries.take(limit)) {
      final e = await entry(n);
      hits.add(
        DictionaryHit(
          entry: e,
          match: match,
          form: match == DictionaryMatch.form ? _formRow(e, key) : null,
        ),
      );
    }
    // The spelling typed, accent and all, before its folded siblings (nino
    // after niño for "niño"). A stable sort: the rest keeps the pack order.
    final exact = <DictionaryHit>[
      for (final h in hits)
        if (h.match == DictionaryMatch.headword && h.entry.headword == typed) h,
    ];
    if (exact.isEmpty) return hits;
    return <DictionaryHit>[
      ...exact,
      for (final h in hits)
        if (!exact.contains(h)) h,
    ];
  }

  /// The entries whose first senses' English glosses hold every word of
  /// [key] (three letters or more), best first.
  Future<List<int>> _glossNumbers(String key) async {
    List<int>? common;
    for (final word in key.split(RegExp(r'\s+'))) {
      if (word.length < 3) continue;
      final numbers = <int>[];
      await _scan(
        manifest.gloss,
        word,
        prefix: false,
        visit: (row) {
          numbers.addAll(_numbers(row, 1));
          return false;
        },
      );
      final before = common;
      common = before == null
          ? numbers
          : <int>[
              for (final n in before)
                if (numbers.contains(n)) n,
            ];
    }
    return common ?? const <int>[];
  }

  DictionaryForm? _formRow(DictionaryEntry entry, String key) {
    for (final form in entry.forms) {
      if (fold(form.form) == key) return form;
    }
    return null;
  }

  // --- shards ---

  /// Calls [visit] on each row of [shards] whose key is [key], or starts
  /// with it when [prefix], in key order, until [visit] returns false.
  Future<void> _scan(
    List<PackShard> shards,
    String key, {
    required bool prefix,
    required bool Function(List<String> row) visit,
  }) async {
    if (shards.isEmpty) return;
    var low = 0;
    var high = shards.length - 1;
    // The last shard whose first key is not above the key.
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (shards[mid].first.compareTo(key) <= 0) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    var first = true;
    for (var i = low; i < shards.length; i++) {
      final lines = await _lines(shards[i].file);
      var j = first ? _lowerBound(lines, key) : 0;
      first = false;
      for (; j < lines.length; j++) {
        final row = lines[j].split('\t');
        final matches = prefix ? row[0].startsWith(key) : row[0] == key;
        if (!matches) return;
        if (!visit(row)) return;
      }
    }
  }

  /// The first line whose key is not below [key].
  int _lowerBound(List<String> lines, String key) {
    var low = 0;
    var high = lines.length;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      final line = lines[mid];
      final tab = line.indexOf('\t');
      final lineKey = tab < 0 ? line : line.substring(0, tab);
      if (lineKey.compareTo(key) < 0) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  /// The comma-separated entry numbers in column [at] of [row].
  List<int> _numbers(List<String> row, int at) {
    if (at >= row.length || row[at].isEmpty) return const <int>[];
    return <int>[for (final part in row[at].split(',')) ?int.tryParse(part)];
  }

  /// The lines of the gzip shard [file], from the cache or decoded.
  Future<List<String>> _lines(String file) {
    // The future is kept before it is awaited, so that many calls on a cold
    // shard at once share one read and one decode.
    final cached = _cache.remove(file);
    if (cached != null) {
      _cache[file] = cached;
      return cached;
    }
    final decoding = _decode(file);
    _cache[file] = decoding;
    // A failed read is not kept: the next call tries again.
    decoding.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_cache[file], decoding)) _cache.remove(file);
      },
    );
    while (_cache.length > _cacheShards) {
      _cache.remove(_cache.keys.first);
    }
    return decoding;
  }

  Future<List<String>> _decode(String file) async {
    final bytes = await _read(file);
    if (bytes == null) throw DictionaryFormatException('$file is missing');
    try {
      final decoder = _decoder;
      return decoder == null ? decodeShardLines(bytes) : await decoder(bytes);
    } on Object {
      throw DictionaryFormatException('$file cannot be read');
    }
  }
}
