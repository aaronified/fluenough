import 'dart:typed_data';

/// What a language's installed pack is: the version it was built from, and
/// the bytes it takes on the phone.
typedef InstalledPack = ({String version, int bytes});

/// Where downloaded packs are kept on the phone. Narrow enough that tests
/// fake it; the app keeps them in a [BlobStore] folder (`lib/app`).
///
/// A pack is written file by file under its version, and only [commit]
/// makes it the installed one, so that a download that stops half way never
/// replaces a pack that works. Any call may throw, as storage does when it
/// is full; the caller decides what that means.
abstract interface class DictionaryStore {
  /// Every language with a pack installed, and which.
  Future<Map<String, InstalledPack>> installed();

  /// The bytes of [file] of [language]'s pack of [version], or null if there
  /// are none: installed, or written by a download not yet committed.
  Future<Uint8List?> read(String language, String version, String file);

  /// Keeps [bytes] as [file] of [language]'s pack of [version].
  Future<void> write(
    String language,
    String version,
    String file,
    Uint8List bytes,
  );

  /// Makes [pack] the installed pack of [language] and removes every other
  /// version's files, as one step.
  Future<void> commit(String language, InstalledPack pack);

  /// Removes everything of [language]: its installed pack and any files of a
  /// download that was not committed.
  Future<void> remove(String language);
}

/// A [DictionaryStore] in memory: for tests and the gallery.
class MemoryDictionaryStore implements DictionaryStore {
  final Map<String, InstalledPack> _installed = <String, InstalledPack>{};
  final Map<(String, String, String), Uint8List> _files =
      <(String, String, String), Uint8List>{};

  /// How many files are held, whatever their pack.
  int get fileCount => _files.length;

  @override
  Future<Map<String, InstalledPack>> installed() async =>
      Map<String, InstalledPack>.of(_installed);

  @override
  Future<Uint8List?> read(String language, String version, String file) async =>
      _files[(language, version, file)];

  @override
  Future<void> write(
    String language,
    String version,
    String file,
    Uint8List bytes,
  ) async {
    _files[(language, version, file)] = bytes;
  }

  @override
  Future<void> commit(String language, InstalledPack pack) async {
    _installed[language] = pack;
    _files.removeWhere(
      (key, _) => key.$1 == language && key.$2 != pack.version,
    );
  }

  @override
  Future<void> remove(String language) async {
    _installed.remove(language);
    _files.removeWhere((key, _) => key.$1 == language);
  }
}
