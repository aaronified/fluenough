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

/// "Words and meanings from Wiktionary (CC BY-SA 4.0); examples from Tatoeba
/// (CC BY 2.0 FR)": the sources a pack has, each with its licence. `e` is the
/// app's own tools (readings, IPA), named as such; any other source follows as
/// "also from". It says where the content comes from, nothing about how it was
/// checked.
String? sourceLine(AppLocalizations l10n, Map<String, PackSource> sources) {
  String? named(PackSource? source) {
    if (source == null || source.name.isEmpty) return null;
    final licence = source.licence;
    return licence == null || licence.isEmpty
        ? source.name
        : l10n.wordsSourceLicence(source.name, licence);
  }

  final words = named(sources['w']);
  final examples = named(sources['t']);
  final String? main;
  if (words != null && examples != null) {
    main = l10n.wordsSourceBoth(
      l10n.wordsSourceWords(words),
      l10n.wordsSourceExamples(examples),
    );
  } else if (words != null) {
    main = l10n.wordsSourceWords(words);
  } else if (examples != null) {
    main = l10n.wordsSourceExamplesOnly(examples);
  } else {
    main = null;
  }
  final others = <String>[
    for (final entry in sources.entries)
      if (entry.key != 'w' && entry.key != 't' && entry.key != 'e')
        ?named(entry.value),
  ];
  final also = others.isEmpty
      ? null
      : l10n.wordsSourceAlso(others.join(l10n.commonListSeparator));
  final engines = sources.containsKey('e') ? l10n.wordsSourceEngines : null;
  final parts = <String>[?main, ?also, ?engines];
  if (parts.isEmpty) return null;
  return parts.join(l10n.commonListSeparator);
}
