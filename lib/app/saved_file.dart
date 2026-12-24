import 'package:flutter/foundation.dart' show kIsWeb;

/// Whether the learner has the file that `FilePicker.saveFile` was asked to
/// save, given [where] it says the file went.
///
/// On the phone, null means the save dialog was cancelled. A browser only
/// downloads the file and always answers null, whatever became of it (#2440),
/// so there the file counts as saved: a save that fails throws instead.
bool fileWasSaved(Uri? where, {bool inBrowser = kIsWeb}) =>
    where != null || inBrowser;
