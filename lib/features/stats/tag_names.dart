import '../../core/progress/tag_spelling.dart';
import '../../l10n/app_localizations.dart';

/// The name of the card tag [tag] in the app's language, or null for a tag
/// the app has no name for: a deck's own label, such as `verbs-3`, that says
/// nothing to a learner, so it is not shown (#2512).
String? tagName(AppLocalizations l10n, String tag) =>
    _textOf(l10n.statsTagName, tag);

/// One line on what [tag] covers, or null when its name says enough.
String? tagAbout(AppLocalizations l10n, String tag) =>
    _textOf(l10n.statsTagAbout, tag);

String? _textOf(String Function(String) message, String tag) {
  final key = tagKey(tag);
  // `time` is a word of its own in the strings' syntax.
  final text = message(key == 'time' ? 'clock' : key.replaceAll('-', '_'));
  return text.isEmpty ? null : text;
}
