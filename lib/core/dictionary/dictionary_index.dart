import 'dart:convert';

import '../decks/app_version.dart';
import 'dictionary_entry.dart';
import 'pack_manifest.dart';

/// A file of a pack as `dictionaries/index.json` lists it, so that a
/// downloader can verify each.
class PackFileListing {
  const PackFileListing({
    required this.path,
    required this.bytes,
    required this.sha256,
  });

  /// The path under `dictionaries/`, such as `es/e0000.jsonl.gz`.
  final String path;
  final int bytes;
  final String sha256;

  /// The file's name in the pack folder: `e0000.jsonl.gz`.
  String get name => path.substring(path.lastIndexOf('/') + 1);
}

/// One language's pack as the index offers it.
class PackListing {
  const PackListing({
    required this.language,
    required this.name,
    required this.version,
    required this.complete,
    required this.reviewed,
    required this.words,
    required this.forms,
    required this.bytes,
    required this.files,
    required this.sources,
    this.licence,
    this.licenceUrl,
    this.minApp,
  });

  factory PackListing.fromJson(String language, Map<String, Object?> json) {
    final version = json['version'];
    if (version is! String) {
      throw DictionaryFormatException('$language has no version');
    }
    final files = <PackFileListing>[];
    final listed = json['files'];
    for (final f in listed is List<Object?> ? listed : const <Object?>[]) {
      if (f is Map<String, Object?> &&
          f['path'] is String &&
          f['bytes'] is int &&
          f['sha256'] is String) {
        files.add(
          PackFileListing(
            path: f['path']! as String,
            bytes: f['bytes']! as int,
            sha256: f['sha256']! as String,
          ),
        );
      }
    }
    // A pack without its manifest or a shard cannot be opened: the listing
    // is refused whole, never installed in part.
    if (!files.any((f) => f.name == 'manifest.json')) {
      throw DictionaryFormatException('$language lists no manifest');
    }
    final sources = json['sources'];
    return PackListing(
      language: language,
      name: json['name'] is String ? json['name']! as String : language,
      version: version,
      complete: json['state'] != 'partial',
      reviewed: json['reviewed'] == true,
      words: json['words'] is int ? json['words']! as int : 0,
      forms: json['forms'] is int ? json['forms']! as int : 0,
      bytes: json['bytes'] is int
          ? json['bytes']! as int
          : files.fold(0, (sum, f) => sum + f.bytes),
      files: files,
      sources: <String, PackSource>{
        if (sources is Map<String, Object?>)
          for (final e in sources.entries)
            if (e.value case final Map<String, Object?> source)
              e.key: PackSource.fromJson(source),
      },
      licence: json['licence'] is String ? json['licence']! as String : null,
      licenceUrl: json['licence_url'] is String
          ? json['licence_url']! as String
          : null,
      minApp: cleanMinApp(json['min_app']),
    );
  }

  final String language;
  final String name;

  /// The source dump's date: what an update is told by.
  final String version;

  /// False for a pack marked `partial`: still growing.
  final bool complete;
  final bool reviewed;
  final int words;
  final int forms;

  /// The download size: every file of the pack.
  final int bytes;
  final List<PackFileListing> files;
  final Map<String, PackSource> sources;
  final String? licence;
  final String? licenceUrl;

  /// The oldest app that reads the pack, or null.
  final String? minApp;

  /// Whether [appVersion] is too old to read this pack.
  bool needsNewerApp(String appVersion) => appIsOlderThan(appVersion, minApp);
}

/// `dictionaries/index.json`: the packs on offer, by language code.
class DictionaryIndex {
  const DictionaryIndex(this.packs);

  /// Reads the index's text. Throws a [DictionaryFormatException] when it is
  /// not JSON or is of a format this app does not know; a language whose
  /// listing is damaged is left out, so that one bad entry never hides the
  /// others.
  factory DictionaryIndex.parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (e) {
      throw DictionaryFormatException('the index is not JSON: ${e.message}');
    }
    if (json is! Map<String, Object?> || json['format'] != dictionaryFormat) {
      throw const DictionaryFormatException('the index is of another format');
    }
    final languages = json['languages'];
    final packs = <String, PackListing>{};
    if (languages is Map<String, Object?>) {
      for (final e in languages.entries) {
        final value = e.value;
        if (value is! Map<String, Object?>) continue;
        try {
          packs[e.key] = PackListing.fromJson(e.key, value);
        } on DictionaryFormatException {
          // Left out: the others are still offered.
        }
      }
    }
    return DictionaryIndex(packs);
  }

  final Map<String, PackListing> packs;

  /// The pack of [language], or null when none is offered.
  PackListing? of(String language) => packs[language];
}
