import 'dart:convert';
import 'dart:typed_data';

import '../core/dictionary/dictionary_store.dart';
import 'blob_store.dart';

/// The downloaded dictionaries, in a [BlobStore]: a folder of files on the
/// phone (`FileBlobStore`), IndexedDB on the web.
///
/// A file's key is `dict.<language>.<version>.<name>`, and a language's
/// installed pack is the one its pointer, `dict.<language>.installed`, names:
/// a JSON object of the version and the bytes. The pointer is written last,
/// in the step that deletes the other versions' files, so a download that
/// stops half way leaves the installed pack as it was. Language codes and
/// versions hold no dot, so one language's keys never start another's.
class BlobDictionaryStore implements DictionaryStore {
  BlobDictionaryStore(this._blobs);

  final BlobStore _blobs;

  static const String _prefix = 'dict.';
  static const String _pointer = '.installed';

  static String _pointerKey(String language) => '$_prefix$language$_pointer';

  static String _fileKey(String language, String version, String file) =>
      '$_prefix$language.$version.$file';

  @override
  Future<Map<String, InstalledPack>> installed() async {
    final packs = <String, InstalledPack>{};
    for (final key in await _blobs.keys()) {
      if (!key.startsWith(_prefix) || !key.endsWith(_pointer)) continue;
      final language = key.substring(
        _prefix.length,
        key.length - _pointer.length,
      );
      final pack = await _readPointer(key);
      if (pack != null) packs[language] = pack;
    }
    return packs;
  }

  Future<InstalledPack?> _readPointer(String key) async {
    final bytes = await _blobs.read(key);
    if (bytes == null) return null;
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json is Map<String, Object?> &&
          json['version'] is String &&
          json['bytes'] is int) {
        return (
          version: json['version']! as String,
          bytes: json['bytes']! as int,
        );
      }
    } on FormatException {
      // A pointer that cannot be read is no installed pack.
    }
    return null;
  }

  @override
  Future<Uint8List?> read(String language, String version, String file) =>
      _blobs.read(_fileKey(language, version, file));

  @override
  Future<void> write(
    String language,
    String version,
    String file,
    Uint8List bytes,
  ) => _blobs.write(<String, Uint8List>{
    _fileKey(language, version, file): bytes,
  });

  @override
  Future<void> commit(String language, InstalledPack pack) async {
    final keep = '$_prefix$language.${pack.version}.';
    final pointer = _pointerKey(language);
    final stale = <String>[
      for (final key in await _blobs.keys())
        if (key.startsWith('$_prefix$language.') &&
            key != pointer &&
            !key.startsWith(keep))
          key,
    ];
    await _blobs.write(<String, Uint8List>{
      pointer: Uint8List.fromList(
        utf8.encode(
          jsonEncode(<String, Object>{
            'version': pack.version,
            'bytes': pack.bytes,
          }),
        ),
      ),
    }, deletes: stale);
  }

  @override
  Future<void> remove(String language) async {
    final mine = <String>[
      for (final key in await _blobs.keys())
        if (key.startsWith('$_prefix$language.')) key,
    ];
    await _blobs.write(const <String, Uint8List>{}, deletes: mine);
  }
}
