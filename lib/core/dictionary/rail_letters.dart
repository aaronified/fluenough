import 'pack_manifest.dart';

/// The letters of a language's alphabet rail, as data (the approved Words tab
/// mockup, words-tab.md, "Letter sets"): the letters the rail shows, in the
/// language's order, and where each letter it does not show goes.
class RailSet {
  const RailSet({
    required this.letters,
    this.groups = const <String, String>{},
  });

  /// The letters the rail shows, in order.
  final List<String> letters;

  /// A letter the rail does not show, and the shown letter it is grouped
  /// under. A letter in neither goes under the nearest shown letter before it
  /// in the pack's own order.
  final Map<String, String> groups;
}

/// The rail sets by language code. A language with none uses the first
/// letters of the pack's own headwords, in the pack's order ([railSections]).
/// Sets are added here, one entry per language.
const Map<String, RailSet> railSets = <String, RailSet>{
  // Spanish: ch and ll are not letters (RAE, 2010).
  'es': RailSet(
    letters: <String>[
      'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', //
      'Ñ', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
    ],
  ),
  // Bengali, the common grouped set.
  'bn': RailSet(
    letters: <String>[
      'অ', 'ই', 'উ', 'এ', 'ও', 'ক', 'খ', 'গ', 'চ', 'জ', 'ট', 'ড', //
      'ত', 'দ', 'ন', 'প', 'ব', 'ম', 'য', 'র', 'ল', 'শ', 'স', 'হ',
    ],
    groups: <String, String>{
      'আ': 'অ',
      'ঈ': 'ই',
      'ঊ': 'উ',
      'ঋ': 'উ',
      'ঐ': 'এ',
      'ঔ': 'ও',
      'ঘ': 'গ',
      'ঙ': 'গ',
      'ছ': 'চ',
      'ঝ': 'জ',
      'ঞ': 'জ',
      'ঠ': 'ট',
      'ঢ': 'ড',
      'ণ': 'ড',
      'থ': 'ত',
      'ধ': 'দ',
      'ফ': 'প',
      'ভ': 'ব',
    },
  ),
  // Hindustani, the Devanagari grouped set.
  'hi': RailSet(
    letters: <String>[
      'अ', 'इ', 'उ', 'ए', 'ओ', 'क', 'ख', 'ग', 'च', 'ज', 'ट', 'ड', //
      'त', 'द', 'न', 'प', 'ब', 'म', 'य', 'र', 'ल', 'व', 'श', 'स', 'ह',
    ],
    groups: <String, String>{
      'आ': 'अ',
      'ई': 'इ',
      'ऊ': 'उ',
      'ऋ': 'उ',
      'ऐ': 'ए',
      'औ': 'ओ',
      'घ': 'ग',
      'छ': 'च',
      'झ': 'ज',
      'ठ': 'ट',
      'ढ': 'ड',
      'थ': 'त',
      'ध': 'द',
      'फ': 'प',
      'भ': 'ब',
      'ष': 'श',
    },
  ),
};

/// One letter of the rail: where its words start in the pack and how many
/// entries they run to.
typedef RailSection = ({String letter, int start, int count});

/// The rail's sections for [manifest], in the pack's order: the jump letters
/// of the pack, grouped by [set] (null: each jump letter stands for itself).
/// A section holds the entries from its first jump letter's entry to the next
/// section's start. A shown letter the pack has no words for is left out.
List<RailSection> railSections(PackManifest manifest, RailSet? set) {
  final jump = <JumpLetter>[...manifest.jump]
    ..sort((a, b) => a.entry.compareTo(b.entry));
  final shown = <String>{...?set?.letters};
  final starts = <(String, int)>[];
  String? current;
  for (final j in jump) {
    final key = j.letter.toUpperCase();
    final String group;
    if (set == null) {
      group = j.letter;
    } else if (shown.contains(key)) {
      group = key;
    } else if (set.groups[key] case final g?) {
      group = g;
    } else {
      group = current ?? j.letter;
    }
    if (group == current) continue;
    current = group;
    starts.add((group, j.entry));
  }
  return <RailSection>[
    for (final (i, (letter, start)) in starts.indexed)
      (
        letter: letter,
        start: start,
        count:
            (i + 1 < starts.length ? starts[i + 1].$2 : manifest.entryCount) -
            start,
      ),
  ];
}
