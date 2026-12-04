import 'package:intl/intl.dart';

import '../../core/dictionary/dictionary_packs.dart';
import '../../core/dictionary/pack_manifest.dart';
import '../../l10n/app_localizations.dart';

/// A part of speech code of a pack (`noun`, `adj`) as the entry names it.
/// A code this app does not know is shown as the pack writes it.
String posLabel(AppLocalizations l10n, String code) => switch (code) {
  'noun' => l10n.wordsPosNoun,
  'verb' => l10n.wordsPosVerb,
  'adj' => l10n.wordsPosAdj,
  'adv' => l10n.wordsPosAdv,
  'pron' => l10n.wordsPosPron,
  'det' => l10n.wordsPosDet,
  'art' => l10n.wordsPosArt,
  'prep' => l10n.wordsPosPrep,
  'postp' => l10n.wordsPosPostp,
  'conj' => l10n.wordsPosConj,
  'intj' => l10n.wordsPosIntj,
  'num' => l10n.wordsPosNum,
  'part' => l10n.wordsPosPart,
  'contr' => l10n.wordsPosContr,
  'phrase' => l10n.wordsPosPhrase,
  'proverb' => l10n.wordsPosProverb,
  _ => code,
};

/// An entry's gender letters (`m`, `f`, `mf`, `n`) in words, or null when the
/// pack has none.
String? genderLabel(AppLocalizations l10n, String? letters) =>
    switch (letters) {
      null || '' => null,
      'm' => l10n.wordsGenderM,
      'f' => l10n.wordsGenderF,
      'n' => l10n.wordsGenderN,
      'mf' => l10n.wordsGenderMF,
      _ => letters,
    };

/// An entry's part of speech and gender on one line: "noun, masculine".
String posLine(AppLocalizations l10n, String pos, String? gender) {
  final g = genderLabel(l10n, gender);
  final p = posLabel(l10n, pos);
  return g == null ? p : l10n.wordsPosGender(p, g);
}

/// [count] with the language's digit grouping: 48,212.
String wordCount(AppLocalizations l10n, int count) =>
    NumberFormat.decimalPattern(l10n.localeName).format(count);

/// Why a dictionary could not be downloaded, and what to do about it.
String dictionaryFailureText(
  AppLocalizations l10n,
  DictionaryFailure? failure,
) => switch (failure) {
  DictionaryFailure.rateLimited => l10n.wordsFailureRateLimited,
  DictionaryFailure.badFile => l10n.wordsFailureBadFile,
  DictionaryFailure.invalid => l10n.wordsFailureInvalid,
  DictionaryFailure.storage => l10n.wordsFailureStorage,
  DictionaryFailure.appTooOld => l10n.wordsFailureAppTooOld,
  DictionaryFailure.offline || null => l10n.wordsFailureOffline,
};

/// "Made from Wiktionary (CC BY-SA 4.0), Tatoeba (CC BY 2.0 FR).": each
/// source of a pack with its own licence, as its notice names them, or null
/// when the pack names none.
String? sourcesLine(AppLocalizations l10n, Map<String, PackSource> sources) {
  final parts = <String>[
    for (final source in sources.values)
      if (source.licence != null && source.licence!.isNotEmpty)
        l10n.wordsSourceLicence(source.name, source.licence!),
  ];
  return parts.isEmpty
      ? null
      : l10n.wordsLicenceLine(parts.join(l10n.commonListSeparator));
}
