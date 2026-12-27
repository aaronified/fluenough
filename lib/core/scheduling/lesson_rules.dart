/// What one language's lessons ask, from its skill switches and how well its
/// letters are known (wiki/Plan-Language-Selection.md). Pure Dart.
library;

import '../models/drill_mode.dart';

/// Which drills a language's cards are asked. The switches say which skills
/// lessons practise; a script's Read and Write levels say how well its
/// letters are known, and a letter card is asked only what is not known.
/// Grammar, matching pairs, choosing and sound contrasts are asked whatever
/// is switched.
class LessonRules {
  const LessonRules({
    this.understand = true,
    this.speak = true,
    this.scripts = const <String>{},
    this.typed = true,
    this.switchedOff = const <String>{},
    this.readKnown = const <String>{},
    this.writeKnown = const <String>{},
  });

  /// Whether heard words are asked (Understand is practised).
  final bool understand;

  /// Whether spoken words are asked (Speak is practised).
  final bool speak;

  /// The scripts the language is written in, as decks name them.
  final Set<String> scripts;

  /// Whether answers in the language are typed: one that is not has no
  /// Write skill.
  final bool typed;

  /// The ids of the Read and Write skills switched off (`read:devanagari`).
  final Set<String> switchedOff;

  /// The scripts whose letters are read well.
  final Set<String> readKnown;

  /// The scripts whose letters are written well.
  final Set<String> writeKnown;

  /// Whether Read is on for [script].
  bool readsIn(String script) => !switchedOff.contains('read:$script');

  /// Whether Write is on for [script]; never for a language not typed.
  bool writesIn(String script) =>
      typed && !switchedOff.contains('write:$script');

  /// Whether seen words and passages are asked: Read is practised in a
  /// script.
  bool get read => scripts.isEmpty || scripts.any(readsIn);

  /// Whether written words are asked: Write is practised in a script, or the
  /// language has no Write to switch.
  bool get write => !typed || scripts.isEmpty || scripts.any(writesIn);

  /// Whether lessons practise [script], by reading or writing it.
  bool practises(String script) => readsIn(script) || writesIn(script);

  /// Whether nothing of [script]'s letters is left to learn.
  bool knowsLetters(String script) =>
      readKnown.contains(script) && (!typed || writeKnown.contains(script));

  /// Whether the course teaches [script]'s letters.
  bool teaches(String script) => practises(script) && !knowsLetters(script);

  /// Whether [mode] is asked of a card. [letters] is the script whose letters
  /// the card's deck teaches, null for any other card. With [studying], the
  /// learner opened a letter deck the course leaves out, so its letters are
  /// asked all the same.
  bool allows(DrillMode mode, {String? letters, bool studying = false}) {
    if (letters == null) {
      return switch (mode) {
        DrillMode.recognition || DrillMode.reading => read,
        DrillMode.production => write,
        _ => _sound(mode),
      };
    }
    if (!teaches(letters)) return studying && _sound(mode);
    return switch (mode) {
      DrillMode.recognition => !readKnown.contains(letters),
      DrillMode.production => !writeKnown.contains(letters),
      _ => _sound(mode),
    };
  }

  /// Whether some card of the language, of words or of letters, could be
  /// asked [mode]: for a count made from the log alone, where a card's deck
  /// does not say its script.
  bool allowsSome(DrillMode mode, {required bool letters}) => letters
      ? scripts.isEmpty || scripts.any((s) => allows(mode, letters: s))
      : allows(mode);

  bool _sound(DrillMode mode) => switch (mode) {
    DrillMode.listening => understand,
    DrillMode.speaking => speak,
    _ => true,
  };
}
