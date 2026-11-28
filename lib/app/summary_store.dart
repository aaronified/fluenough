import 'dart:convert';

import '../core/decks/language_summary.dart';
import 'deck_catalog.dart';

/// The language summaries (ADR-0062, 3.4) kept in one file between launches,
/// and in memory while the app runs. A cache: it can be deleted at any time.
class SummaryBook {
  SummaryBook(this.store);

  /// Where the file is kept; the same shape as the catalog snapshot's store.
  final SnapshotStore store;

  final Map<String, LanguageSummary> _byCode = <String, LanguageSummary>{};

  /// Each summary as the JSON text it is written as, made once. A write after
  /// one summary changed encodes that one only, so that a start that makes
  /// every language again does not encode the whole book once per language on
  /// the UI isolate, where the learner's first taps are waiting.
  final Map<String, String> _encoded = <String, String>{};
  Future<void> _tail = Future<void>.value();
  Future<void>? _opening;

  /// The summaries' file text as last read or written, for a verify job.
  String? text;

  /// Changes whenever a summary is read, kept or forgotten, so that what is
  /// worked out from the summaries can tell when to be worked out again.
  int epoch = 0;

  /// Reads the file, once. A file that cannot be read is no summaries.
  Future<void> open() => _opening ??= _read();

  Future<void> _read() async {
    try {
      text = await store.read();
    } on Object {
      text = null;
    }
    _byCode
      ..clear()
      ..addAll(decodeSummaries(text));
    _encoded.clear();
    epoch++;
  }

  /// The summary of [code], or null.
  LanguageSummary? operator [](String code) => _byCode[code];

  Iterable<LanguageSummary> get all => _byCode.values;

  /// Keeps [summary] and writes the file.
  Future<void> put(LanguageSummary summary) {
    _byCode[summary.code] = summary;
    _encoded.remove(summary.code);
    epoch++;
    return _write();
  }

  /// Forgets the summary of [code] and writes the file.
  Future<void> remove(String code) {
    if (_byCode.remove(code) == null) return Future<void>.value();
    _encoded.remove(code);
    epoch++;
    return _write();
  }

  Future<void> _write() {
    // The same text `encodeSummaries` gives, joined from the pieces kept.
    final pieces = <String>[
      for (final s in _byCode.values)
        '${jsonEncode(s.code)}:'
            '${_encoded[s.code] ??= jsonEncode(s.toJson())}',
    ];
    final next =
        '{"format":${jsonEncode(LanguageSummary.format)},'
        '"summaries":{${pieces.join(',')}}}';
    text = next;
    final done = _tail.then((_) => store.write(next));
    _tail = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}
