import 'app_state.dart';
import 'course_explaining.dart';
import 'deck_downloads.dart';

/// Where the download of a course that is not all here stands.
enum CourseDownload {
  /// Its files are coming.
  downloading,

  /// The last try failed, or was refused part way.
  failed,

  /// Some of its files were never fetched, and nothing is fetching them: the
  /// download was cut short, or new decks came out since it finished
  /// ([DeckDownloadsJobs.isFinished]).
  partial,
}

/// What a screen says of a course whose files are not all here (#2441), so
/// that no deck still to download is called unwritten or learned.
extension CourseDownloads on AppState {
  /// Where [language]'s download stands, or null when all of it is here, or
  /// where decks do not download.
  CourseDownload? courseDownloadOf(String language) {
    final downloads = deckDownloads;
    if (downloads == null) return null;
    final here = downloads.languagesOnPhone.contains(language);
    // Changed files of a course that is all here, a look for an update that
    // failed, or a language still on its way, leave nothing out.
    final spoken = settings.spokenLanguages;
    if (here && downloads.missingShown(language, spoken).isEmpty) {
      return null;
    }
    // A failure is told while its job is still winding up, and is cleared
    // when the next one starts.
    if (downloads.failureOf(language) != null) return CourseDownload.failed;
    if (downloads.hasJob(language) && !downloads.isPaused(language)) {
      return CourseDownload.downloading;
    }
    return here ? CourseDownload.partial : null;
  }

  /// Whether [language]'s situations are written and still to download.
  bool situationsToDownload(String language) =>
      situationsOf(language) == null &&
      (deckDownloads
              ?.missing(language, settings.spokenLanguages)
              .any((f) => f.kind == 'situations') ??
          false);

  /// Whether [language] has decks of the Culture list still to download.
  bool shelvesToDownload(String language) {
    if (courseDownloadOf(language) == null) return false;
    final shelves = deckDownloads?.index?.language(language)?.shelves;
    return shelves != null && shelves.any((s) => !s.hidden);
  }

  /// The decks of [language]'s course explained in [native], a borrowed one
  /// included, that the index offers and that are still to arrive, by core
  /// id: written, whatever the path says of a unit it has no deck for.
  Set<String> decksToDownload(String language, String native) {
    final downloads = deckDownloads;
    final download = courseDownloadOf(language);
    if (downloads == null || download == null || native.isEmpty) {
      return const <String>{};
    }
    final entry = downloads.index?.language(language);
    if (entry == null) return const <String>{};
    final natives = courseChain(language, native);
    final offered = <String>{
      for (final file in entry.filesForCourse(<List<String>>[natives]))
        if (file.native != null) ?file.deck,
    };
    // While files arrive, one kept a moment ago is not read yet.
    if (download == CourseDownload.downloading) return offered;
    return offered.intersection(<String>{
      for (final file in downloads.missingIn(language, natives)) ?file.deck,
    });
  }
}
