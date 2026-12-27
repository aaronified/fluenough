import '../private/private_ids.dart' show languageOfId;
import 'level.dart';
import 'card_source.dart';
import 'character.dart';
import 'drill_mode.dart';
import 'rule.dart';

class CardExample {
  const CardExample({
    required this.target,
    required this.native,
    this.reading,
    this.ipa,
    this.bases = const <CardBase>[],
    this.source,
    this.language,
    this.sounds = true,
    this.words,
    this.targetScripts = const <String, String>{},
  });

  final String target;
  final String native;

  /// [target] spelled in the language's other scripts, by script id
  /// (`target_scripts`, ADR-0053): the kana of a Japanese example written in
  /// kanji. Empty for an example with one spelling.
  final Map<String, String> targetScripts;

  /// The example as spelled in [script]: [target] for the language's first
  /// script, [targetScripts]'s spelling for another, or null where it has
  /// none (as [Card.targetIn]).
  String? targetIn(String script, {required String firstScript}) =>
      script == firstScript ? target : targetScripts[script];

  /// [target]'s words in order, as the deck gives them for a script written
  /// without spaces (`words`, DECK-FORMAT.md, Base words); null where the
  /// deck gives none, and [wordsForBases] splits it.
  final List<String>? words;

  /// The language the example is in, when it is not the card's: an IPA card
  /// takes its examples from several (ADR-0041). Null means the card's own.
  final String? language;

  /// Whether the letter the card is about is said with the card's sound in
  /// this example (true), or is said as something else (false): the IPA
  /// course's "sounds / does not sound" pair (ADR-0041).
  final bool sounds;

  /// [target] romanised, for an example in a script that needs it.
  final String? reading;

  /// [target] in the IPA, broad, without slashes.
  final String? ipa;

  /// The base words of [target]'s inflected or derived words.
  final List<CardBase> bases;

  /// Where the example was taken from, when it was taken from outside
  /// (Tatoeba, Wiktionary): named per item (#506, #511).
  final String? source;
}

/// What a note is about (DECK-FORMAT.md, Notes).
enum NoteKind {
  /// A word that sounds almost the same: the minimal-pair partner.
  pair,

  /// A custom, a habit or a fact about the culture, with its source.
  culture,

  /// How the word is used: register, a fixed phrase, a false friend.
  usage,

  /// How the word behaves: its stem, its plural, its irregular forms.
  behaviour,

  /// The same spelling as another word of the language, with a different
  /// sound or meaning: names that word by `ref`, like [pair].
  homograph,

  /// Differs from another word only by a dot, a length mark or another
  /// short mark, such as a nukta: names that word by `ref`, like [pair].
  lookalike,

  /// Anything else, and every note written as plain text.
  note,
}

/// One note on a card.
class CardNote {
  const CardNote({
    required this.id,
    required this.kind,
    required this.text,
    this.ref,
    this.source,
    this.regions = const <String>[],
  });

  /// The note's id, or its 1-based position for a note written without one.
  /// The app remembers which notes it has shown by card id and note id.
  final String id;

  final NoteKind kind;

  /// The note, in the learner's language, its placeholders filled.
  final String text;

  /// A pair note's partner, by card id.
  final String? ref;

  /// Where a culture note's claim can be checked.
  final String? source;

  /// A region note's regions (ADR-0036): ids of regions of the language's
  /// path, where the word is used or heard as the note says. Empty for a
  /// note about every region.
  final List<String> regions;
}

/// The base word of an inflected or derived word in a card's target or in
/// one of its examples: by the card that teaches it ([ref]), or written in
/// full ([base]) with its reading and meaning.
class CardBase {
  const CardBase({
    required this.word,
    this.ref,
    this.base,
    this.reading,
    this.ipa,
    this.meaning,
    this.wiktionary = false,
  });

  /// The word as it stands in the text.
  final String word;

  /// The card teaching the base; null for a base written in full.
  final String? ref;

  /// The base written in full; null for a base given by [ref].
  final String? base;

  /// [base] romanised.
  final String? reading;

  /// [base] in the IPA.
  final String? ipa;

  /// [base]'s meaning in the learner's language.
  final String? meaning;

  /// Whether Wiktionary in the learner's language has an entry for [base].
  final bool wiktionary;
}

/// An item of a card's data (DECK-FORMAT.md, Card data): a synonym or an
/// antonym (#513), a confusable (#514), a form or a collocation (#517). It
/// names a card of the language ([ref]) or is a word written in full
/// ([word]) with its reading; its [text] is in the learner's language.
class CardItem {
  const CardItem({
    required this.id,
    this.ref,
    this.word,
    this.reading,
    this.ipa,
    this.kind,
    this.source,
    this.text,
    this.note,
  });

  /// Unique among the card's items of its field; the layer names it by it.
  final String id;

  /// The card it names; null for a word written in full.
  final String? ref;

  /// The word written in full; null for an item given by [ref].
  final String? word;

  /// [word] romanised.
  final String? reading;

  /// [word] in the IPA.
  final String? ipa;

  /// A confusable's kind (`form`, `word`, `sound`, `mark`) or a form's
  /// (`plural`, `oblique`, `oblique-plural`, `feminine`, `masculine`,
  /// `other`); null for any other item.
  final String? kind;

  /// Where the item was taken from, named per item (#506).
  final String? source;

  /// Its text in the learner's language: a word's meaning, a confusable's
  /// why, a form's line. Null when the layer gives none.
  final String? text;

  /// A collocation's note beside its meaning.
  final String? note;
}

/// One of a word's separate meanings (#517), with its own examples. The
/// card's [Card.native] stays its main meaning.
class CardSense {
  const CardSense({
    required this.id,
    required this.native,
    this.pos,
    this.source,
    this.examples = const <CardExample>[],
  });

  final String id;

  /// The sense's meaning in the learner's language.
  final String native;
  final String? pos;
  final String? source;
  final List<CardExample> examples;
}

/// A short dictionary entry for a card, imported from Wiktionary into a
/// deck's layer (DECK-FORMAT.md, A layer): the word's meanings, its
/// etymology and the page it came from, for the CC BY-SA credit.
class CardDictionary {
  const CardDictionary({
    required this.senses,
    required this.source,
    this.etymology,
  });

  /// The word's meanings, in the learner's language, one per line.
  final List<String> senses;

  /// Where the word comes from, or null when the entry gives none.
  final String? etymology;

  /// The Wiktionary page the entry was taken from.
  final String source;
}

/// Where a card's own recording or image came from (#518, #523): the file
/// it was made from, its licence and whom to credit. Shown on the deck
/// screen and the Sources screen.
class MediaCredit {
  const MediaCredit({
    required this.source,
    required this.license,
    required this.credit,
  });

  /// The file it was made from, such as its Wikimedia Commons page.
  final String source;

  /// Its licence, such as `CC-BY-SA-4.0`.
  final String license;

  /// Whom to credit: the speaker, or the photographer.
  final String credit;
}

/// A word's rank in a count of its language (#516), and where it was
/// counted.
class CardFrequency {
  const CardFrequency({required this.rank, required this.source});

  /// From 1, the most frequent.
  final int rank;
  final String source;
}

/// A card written in another deck, listed in this one by its id (ADR-0018).
///
/// A card id names a word of the language learned, not a deck or a course,
/// so a word met again in another deck, or from another native language, is
/// the same card with one schedule. The ref may give the native-side fields
/// this deck wants; the card's target, its alternatives and its part of
/// speech stay the card's own.
class CardRef {
  const CardRef({
    required this.id,
    required this.position,
    this.native,
    this.reading,
    this.ipa,
    this.altNative,
    this.notSynonyms,
    this.tags,
    this.notes,
    this.examples,
    this.modes,
    this.wiktionary,
  });

  final String id;

  /// Where the ref sits in its deck's `cards`, from 0, written cards
  /// counted, so that the deck keeps its order once the ref is resolved.
  final int position;

  // Each null when the ref does not give it.
  final String? native;
  final String? reading;
  final String? ipa;
  final List<String>? altNative;
  final List<String>? notSynonyms;
  final List<String>? tags;
  final List<CardNote>? notes;
  final List<CardExample>? examples;
  final Set<DrillMode>? modes;

  /// Whether Wiktionary has an entry for the word, in this deck's native
  /// language; null when the ref does not say, and the written card's mark
  /// is taken as its notes are.
  final bool? wiktionary;

  /// [written] as this ref lists it in [deckId]. A deck taught from the
  /// language [written] was written for takes the card's own native-side
  /// fields where the ref gives none. A deck taught from another language
  /// takes none of its notes, tags, alternative meanings, examples, card
  /// data with text (items and senses) or Wiktionary mark, and is null when
  /// the ref gives no [native]. The card's [reading], [ipa] and [modes],
  /// which belong to the word, come across either way unless the ref gives
  /// its own, and so do its phrasebook mark, bases, rules, rule cell,
  /// register and frequency, which a ref cannot give.
  Card? resolve(
    Card written, {
    required String deckId,
    required bool sameNative,
  }) {
    final native = this.native ?? (sameNative ? written.native : null);
    if (native == null) return null;
    return Card(
      id: id,
      deckId: deckId,
      target: written.target,
      native: native,
      reading: reading ?? written.reading,
      altReading: reading == null ? written.altReading : const <String>[],
      ipa: ipa ?? written.ipa,
      // The narrow form is of the word's own `ipa`; a ref that gives another
      // `ipa` has no narrow form for it.
      phonetic: ipa == null ? written.phonetic : null,
      phoneticSource: ipa == null ? written.phoneticSource : null,
      altTarget: written.altTarget,
      targetScripts: written.targetScripts,
      words: written.words,
      altNative:
          altNative ?? (sameNative ? written.altNative : const <String>[]),
      notSynonyms:
          notSynonyms ?? (sameNative ? written.notSynonyms : const <String>[]),
      pos: written.pos,
      hears: written.hears,
      warning: written.warning,
      gender: written.gender,
      tags: tags ?? (sameNative ? written.tags : const <String>[]),
      notes: notes ?? (sameNative ? written.notes : const <CardNote>[]),
      audio: written.audio,
      audioCredit: written.audioCredit,
      examples:
          examples ?? (sameNative ? written.examples : const <CardExample>[]),
      modes: modes ?? written.modes,
      pair: written.pair,
      picture: written.picture,
      pictureAsk: written.pictureAsk,
      image: written.image,
      imageCredit: written.imageCredit,
      phrasebook: written.phrasebook,
      bases: written.bases,
      rules: written.rules,
      wiktionary: wiktionary ?? (sameNative && written.wiktionary),
      rule: written.rule,
      ownRoot: written.ownRoot,
      practiceOnly: written.practiceOnly,
      heardAs: written.heardAs,
      register: written.register,
      frequency: written.frequency,
      synonyms: sameNative ? written.synonyms : const <CardItem>[],
      antonyms: sameNative ? written.antonyms : const <CardItem>[],
      collocations: sameNative ? written.collocations : const <CardItem>[],
      confusables: sameNative ? written.confusables : const <CardItem>[],
      forms: sameNative ? written.forms : const <CardItem>[],
      senses: sameNative ? written.senses : const <CardSense>[],
      dictionary: sameNative ? written.dictionary : null,
      // What the card is in the language learned, the same in every deck.
      level: written.level,
      creators: written.creators,
      sourceBlock: written.sourceBlock,
      legacy: written.legacy,
      character: written.character,
    );
  }
}

/// One item of content.
///
/// The field set is a deliberate superset, chosen so that the same model serves
/// Latin, syllabic and logographic scripts without per-language branching:
/// [reading] carries romanisation for scripts that need it, [altTarget] and
/// [altNative] carry the alternative answers that make automatic grading
/// tolerable, and [modes] lets a card opt out of drills that make no sense for
/// it.
class Card {
  const Card({
    required this.id,
    required this.deckId,
    required this.target,
    required this.native,
    this.reading,
    this.ipa,
    this.phonetic,
    this.phoneticSource,
    this.altReading = const <String>[],
    this.altTarget = const <String>[],
    this.targetScripts = const <String, String>{},
    this.words,
    this.altNative = const <String>[],
    this.notSynonyms = const <String>[],
    this.pos,
    this.hears,
    this.warning,
    this.gender,
    this.tags = const <String>[],
    this.notes = const <CardNote>[],
    this.audio,
    this.audioCredit,
    this.examples = const <CardExample>[],
    this.modes = const <DrillMode>{},
    this.pair,
    this.picture,
    this.pictureAsk = false,
    this.image,
    this.imageCredit,
    this.phrasebook = false,
    this.bases = const <CardBase>[],
    this.rules = const <String>[],
    this.wiktionary = false,
    this.rule,
    this.ownRoot = false,
    this.practiceOnly = false,
    this.heardAs,
    this.register,
    this.frequency,
    this.synonyms = const <CardItem>[],
    this.antonyms = const <CardItem>[],
    this.collocations = const <CardItem>[],
    this.confusables = const <CardItem>[],
    this.forms = const <CardItem>[],
    this.senses = const <CardSense>[],
    this.dictionary,
    this.level,
    this.creators = const <String>[],
    this.sourceBlock,
    this.legacy,
    this.character,
  });

  /// Stable for the life of the card. This is the key the user's entire review
  /// history hangs off, so it must never be reused or renumbered. It names
  /// the language learned and a number, such as `bn-0042`, and is the same in
  /// every deck that lists the card (ADR-0018).
  final String id;

  /// The deck this card is listed in. A card in two decks is two [Card]s
  /// with one [id], and one schedule.
  final String deckId;

  final String target;
  final String native;

  /// Romanisation, for non-Latin scripts: ISO 15919 letters for the Indic
  /// languages, spelled as the word is said (ADR-0025).
  final String? reading;

  /// How the word is said, in the IPA: broad, without the slashes, as
  /// `paːlu` (ADR-0025).
  final String? ipa;

  /// How the word is said in a narrow transcription, in square brackets, as
  /// `[ˈkʰæt]`: the card's `phonetic`. [ipa] stays the broad form. Read, not
  /// shown yet; null where no narrow form is known.
  final String? phonetic;

  /// Where [phonetic] came from: `wiktionary` (taken from a Wiktionary
  /// entry) or `rules` (derived by the language's rules, so less certain).
  /// Null exactly when [phonetic] is.
  final String? phoneticSource;

  /// The readings of [altTarget], for a grammar cell that lists several
  /// forms: accepted too when the answer is typed in Latin letters (#47).
  final List<String> altReading;

  /// Every reading a romanised answer is compared with, [reading] first.
  /// Empty for a card with none.
  List<String> get readings => <String>[?reading, ...altReading];

  /// Extra answers accepted when the learner is typing the target.
  final List<String> altTarget;

  /// The word spelled in the language's other scripts, by script id
  /// (`target_scripts`, #623): Hindustani's `target` is in Devanagari and
  /// `{perso_arabic: "کتاب"}` is its Perso-Arabic spelling. One [reading]
  /// and one [ipa] serve every spelling. Empty for a card with one script.
  final Map<String, String> targetScripts;

  /// The word as spelled in [script]: [target] for the language's first
  /// script, [targetScripts]'s spelling for another, or null where the card
  /// has none.
  String? targetIn(String script, {required String firstScript}) =>
      script == firstScript ? target : targetScripts[script];

  /// [target]'s words in order, as the deck gives them for a script written
  /// without spaces (`words`, DECK-FORMAT.md, Base words): `["我", "听不懂"]`
  /// for 我听不懂. Null where the deck gives none, and the target is split
  /// at its spaces.
  final List<String>? words;

  /// How many words [target] has: its [words] where given, else its
  /// [wordsOf].
  int get wordCount => words?.length ?? wordsOf(target).length;

  /// The words of [text], the card spelled in [script], where the deck
  /// gives them: [words] for [target]; for another spelling in
  /// [targetScripts], [words] carried over letter for letter, which only a
  /// spelling with as many letters as [target] allows (simplified 听不懂,
  /// traditional 聽不懂). Null where there are none, and [text] is split at
  /// its spaces.
  List<String>? wordsOfSpelling(String text) {
    final given = words;
    if (given == null) return null;
    if (text == target) return given;
    if (!targetScripts.containsValue(text)) return null;
    return carryWords(given, from: target, to: text);
  }

  /// The tiles of [text], the card spelled in one of its scripts, to put
  /// in order (#347): [tilesOfWords] by its [wordsOfSpelling], where it
  /// has them, else [tilesOf].
  List<String> tilesOfSpelling(String text) {
    final language = languageOfId(deckId);
    return switch (wordsOfSpelling(text)) {
      final words? => tilesOfWords(text, words, language: language),
      null => tilesOf(text, language: language),
    };
  }

  /// Extra answers accepted when the learner is typing the meaning.
  final List<String> altNative;

  /// Typed meanings the synonym sets must not accept for this card
  /// (`not_synonyms`, ADR-0050): its wrong-sense escape. They never block the
  /// card's own answers or [altNative].
  final List<String> notSynonyms;

  final String? pos;

  /// `form` (`hears: "form"`, #522 step 7): hearing the card asks for what
  /// was heard, typed as its form, though it is a word with a part of speech,
  /// as the spelling decks' and the script reading decks' words are. A letter
  /// or a digit does so by its `pos` ([isLetterOrDigit]). Null otherwise.
  final String? hears;

  /// The one warning the teach card shows (`warning`, #691): the id of one of
  /// the card's pair, homograph or lookalike notes, `senses` for its other
  /// meanings, or `none` for no warning. Null when the deck does not say, and
  /// the card then shows the first warning in the fixed order. The word sheet
  /// shows every warning either way.
  final String? warning;
  final String? gender;
  final List<String> tags;

  /// Its notes, in order. A note written as plain text is one note of kind
  /// [NoteKind.note].
  final List<CardNote> notes;

  /// Its own recording, played in place of text-to-speech: a file shipped
  /// with the deck, `decks/hi/audio/hi-0001.opus` (#518), downloaded with
  /// it. An asset path or a URL is read too, and not played yet.
  final String? audio;

  /// Where [audio] came from, when it is a file shipped with the deck.
  final MediaCredit? audioCredit;

  final List<CardExample> examples;

  /// The skills this card is excluded from (#522, step 6, ADR-0039). Empty
  /// means every skill its data allows, resolved by [modesIn]. Excluding
  /// [DrillMode.grammar] excludes both grammar skills; a card that excludes
  /// all four [DrillMode.vocabulary] skills is a grammar cell.
  final Set<DrillMode> modes;

  /// The id of a word that sounds almost the same, its minimal-pair partner,
  /// such as కాలం (time) for కలం (pen). Hear offers its meaning among the
  /// options, so that a learner who confuses the two is caught (ADR-0034).
  final String? pair;

  /// A picture of what the word means, for a concrete word: one emoji, drawn
  /// from Noto Emoji ([picturePath]). A cue beside the meaning in Write, and
  /// beside each meaning Hear offers (ADR-0034).
  final String? picture;

  /// Whether [picture] is drawn with a small "?" badge on its corner: the
  /// card is a question word (where, when, who, what, why, how, which, how
  /// many), whose picture asks rather than shows (`picture_ask: true`).
  final bool pictureAsk;

  /// Its own image, shown where [picture] is, and in its place: a photo
  /// from Wikimedia Commons or an OpenMoji drawing, shipped with the deck,
  /// `decks/hi/images/hi-0001.webp` (#523), downloaded with it. Without
  /// the file on the phone, [picture] shows.
  final String? image;

  /// Where [image] came from.
  final MediaCredit? imageCredit;

  /// Whether the card shows a picture of what it means: [picture], or its
  /// own [image]. Not a sign card's: its image is the sign itself, drawn as
  /// its target and never beside the meaning, where it would give the answer
  /// away (ADR-0056).
  bool get hasPicture => !isSign && (picture != null || image != null);

  /// Whether the card teaches a whole sign of a sign language (ADR-0056): its
  /// [target] is one sign in Formal SignWriting, which is two-dimensional and
  /// no text a learner reads, so the card is shown by its [image], drawn from
  /// that text, and the text is never shown. A symbol card's target is
  /// Unicode SignWriting, which a font draws, and is not one.
  bool get isSign => isFswText(target);

  /// Whether the card is one of the course's phrasebook chunks: taught whole
  /// in the first lessons, never held back, its words not counted as taught
  /// by it.
  final bool phrasebook;

  /// The base words of the target's inflected or derived words.
  final List<CardBase> bases;

  /// The rules the sentence uses, by rule id, such as `te-rule-ki`.
  final List<String> rules;

  /// Whether Wiktionary in the learner's language has an entry for the
  /// target. The link is built from the target, not stored.
  final bool wiktionary;

  /// For a rules table's cell, its rule and word; null for any other card.
  final RuleCell? rule;

  // Card data (DECK-FORMAT.md, Card data), read for the question engine.

  /// Whether the word is its own root, `bases: self` (#513).
  final bool ownRoot;

  /// Whether the card is generated practice (a number, #54, #522 step 9a):
  /// it is drilled but nothing drilled from it is recorded, it is not a unit's
  /// word, and it is never a wrong option for another card. Set only by code
  /// that generates cards; it is not a deck key, so no deck file carries it
  /// and released apps are unaffected.
  final bool practiceOnly;

  /// What is typed when this card is heard, where that is not its [target]: a
  /// generated number is heard and typed as its digits. Null for every other
  /// card. Like [practiceOnly], it is never read from a deck.
  final String? heardAs;

  /// How formal or rude the word is (#517): `formal`, `neutral`,
  /// `informal`, `slang` or `offensive`.
  final String? register;

  final CardFrequency? frequency;

  /// Words of like and of opposite meaning (#513).
  final List<CardItem> synonyms;
  final List<CardItem> antonyms;

  /// Words it often goes with (#517).
  final List<CardItem> collocations;

  /// The shared wrong alternatives (#514).
  final List<CardItem> confusables;

  /// Its inflected forms (#517).
  final List<CardItem> forms;

  /// Its separate meanings (#517), each the layer gives a meaning.
  final List<CardSense> senses;

  /// Its Wiktionary entry, when the deck's layer gives one: what the word
  /// sheet and the teach card's dictionary show.
  final CardDictionary? dictionary;

  /// The lowest level the card suits (`level`, D2 of the deck-kinds plan): it
  /// orders and labels the card, never blocks it. Null: the deck's level, if it
  /// has one, applies.
  final Level? level;

  /// The ids of the creators of the work the card quotes (`creator`: one id,
  /// or a list for a work by several), in the language's creators file. Empty
  /// for a card with none.
  final List<String> creators;

  /// Where the text comes from (`source`, a mapping), for a culture or proverb
  /// card; null for any other. Named so apart from a note's or an example's
  /// `source` text, and from [QuestionCard.source].
  final CardSource? sourceBlock;

  /// How the work still shapes the culture (`legacy`, D5b): the plain mapping
  /// the deck gives, read tolerantly and not shown yet. Null for a card with
  /// none.
  final Map<String, Object?>? legacy;

  /// Structured data about the character a script deck's card teaches
  /// (`character`, #1226): readings by kind, levels, strokes, radical. Null
  /// for a card with none. Read against the deck's [CharacterScheme].
  final CardCharacter? character;

  /// The drills this card can actually be used for, given whether the device
  /// has a voice for the language, and whether it can recognise speech in it.
  ///
  /// Every skill the card's data allows, less those [modes] excludes. A card
  /// is recognised, produced, heard and spoken, except that a phrase
  /// (`pos: phrase`) is not typed: a whole sentence is too hard to grade
  /// fairly (ADR-0010). A phrase of two words or more is produced by putting
  /// its words in order instead ([rearranges], ADR-0024). A phrase can be
  /// spoken, since the recogniser does the writing (ADR-0014).
  ///
  /// The grammar skills come from the card's forms: a rules table's cell
  /// (produced always, and understood only where its form can be told from
  /// the row's others by what it means, [choosesMeaning]), a card with
  /// [siblings] (cards each with the same single base, `formSiblings`; those
  /// give it other forms, and understood where one means something else), and
  /// a card that excludes all four vocabulary skills, a pattern's cell, which
  /// is produced.
  Set<DrillMode> modesIn({
    required bool ttsAvailable,
    bool speechAvailable = false,
    List<Card> siblings = const <Card>[],
  }) {
    final forms = rule == null ? siblings : const <Card>[];
    final allowed = <DrillMode>{
      if (pos == 'phrase' && !rearranges) ...const <DrillMode>{
        DrillMode.recognition,
        DrillMode.listening,
        DrillMode.speaking,
      } else
        ...DrillMode.vocabulary,
      if (isGrammarCell || forms.isNotEmpty) DrillMode.grammar,
      if (choosesMeaning || forms.any((s) => s.native != native))
        DrillMode.grammarUnderstood,
    };
    final noGrammar = modes.contains(DrillMode.grammar);
    return <DrillMode>{
      for (final mode in allowed)
        if (!modes.contains(mode) &&
            // A sign has no sound to hear or say (ADR-0056), whatever the
            // phone's voices and whatever `modes` says.
            !(isSign &&
                (mode == DrillMode.listening || mode == DrillMode.speaking)) &&
            (ttsAvailable || mode != DrillMode.listening) &&
            (speechAvailable || mode != DrillMode.speaking) &&
            !(noGrammar && mode == DrillMode.grammarUnderstood))
          mode,
    };
  }

  /// Whether the card is one letter or digit of a script (`pos: letter` or
  /// `pos: digit`, #522 step 7): what is heard of it is its form, so Hear
  /// types the form, and a card of the script decks is found by this, not by
  /// where its deck stands on the path.
  bool get isLetterOrDigit => pos == 'letter' || pos == 'digit';

  /// Whether hearing this card asks for what was heard: a letter or a digit,
  /// or a card marked `hears: form` ([hears]), as a generated number is.
  bool get hearsForm => isLetterOrDigit || hears == 'form';

  /// Whether this is a grammar cell: a rules table's cell, or a card that
  /// excludes all four vocabulary skills, as a pattern's cell does. It is
  /// drilled in grammar alone, not as a word.
  bool get isGrammarCell =>
      rule != null || modes.containsAll(DrillMode.vocabulary);

  /// Whether this rules table's cell can be asked what its form means
  /// (`Ask.chooseFormMeaning`, DECK-FORMAT.md, Rules decks): another form of
  /// its row means something else. False for any other card.
  bool get choosesMeaning =>
      rule?.options.any((option) => option.prompt != native) ?? false;

  /// Whether the card's word has other forms to choose among
  /// (`Ask.chooseForm`, DECK-FORMAT.md, Rules decks): for a rules table's
  /// cell, its row has another form. False for any other card, until a card
  /// can name the forms of its word's family another way (#522, step 4).
  bool get hasOtherForms => rule?.options.isNotEmpty ?? false;

  /// Whether producing this card is asked by putting its words in order
  /// rather than typing it (ADR-0024): a sentence of three words or more,
  /// or a phrase of two or more.
  bool get rearranges {
    final words = wordCount;
    return words >= 3 || (pos == 'phrase' && words >= 2);
  }

  /// The first part of [native], split as [meanings] splits it, or all of
  /// it: the meaning a rule cell's prompt expresses ("mother").
  String get firstMeaning {
    final parts = _parts(native);
    return parts.isEmpty ? native : parts.first;
  }

  /// Every meaning a typed meaning is graded against (ADR-0034): [native]
  /// whole, then each part of it between `/`, `;` and `,` outside brackets,
  /// then [altNative], each once. `to go, to leave` accepts `to go`.
  List<String> get meanings {
    final seen = <String>{};
    return <String>[
      for (final m in <String>[native, ..._parts(native), ...altNative])
        if (m.isNotEmpty && seen.add(m)) m,
    ];
  }

  static List<String> _parts(String text) {
    final parts = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c == '(' || c == '[') depth++;
      if ((c == ')' || c == ']') && depth > 0) depth--;
      if (depth == 0 && (c == '/' || c == ';' || c == ',')) {
        parts.add(text.substring(start, i).trim());
        start = i + 1;
      }
    }
    if (parts.isEmpty) return const <String>[];
    return parts..add(text.substring(start).trim());
  }

  /// The accepted answers for [mode], the first being the canonical one. A
  /// rules table's cell understood is answered with its meaning, [native],
  /// chosen.
  List<String> acceptedAnswers(DrillMode mode) => switch (mode) {
    DrillMode.recognition ||
    DrillMode.reading ||
    DrillMode.readScript => <String>[native, ...altNative],
    DrillMode.grammarUnderstood => <String>[native],
    DrillMode.listening when heardAs != null => <String>[heardAs!],
    DrillMode.production ||
    DrillMode.listening ||
    DrillMode.grammar ||
    DrillMode.speaking ||
    DrillMode.writeScript => <String>[target, ...altTarget],
  };

  /// What the learner is shown (DECK-FORMAT.md, Rules decks). A rules table's
  /// cell understood ([DrillMode.grammarUnderstood]) shows its form with its
  /// reading, whose meaning is chosen: "అమ్మతో (ammatō)". Produced
  /// ([DrillMode.grammar]), it shows its word, with its reading, before the
  /// meaning to express, so that only the rule is tested: "అమ్మ (amma): with
  /// mother".
  String promptFor(DrillMode mode) => switch (mode) {
    DrillMode.recognition ||
    DrillMode.reading ||
    DrillMode.readScript => target,
    DrillMode.grammarUnderstood => switch (reading) {
      final reading? => '$target ($reading)',
      null => target,
    },
    DrillMode.grammar when rule != null => switch (rule!.wordReading) {
      final reading? => '${rule!.wordTarget} ($reading): $native',
      null => '${rule!.wordTarget}: $native',
    },
    DrillMode.production ||
    DrillMode.grammar ||
    DrillMode.speaking ||
    DrillMode.writeScript => native,
    // The listening prompt is the audio itself; the text is withheld until
    // the answer is in.
    DrillMode.listening => '',
  };

  @override
  String toString() => 'Card($id: $target = $native)';
}

/// Which cards mean the same as [card] (#2391): a question that shows a
/// meaning must not offer two of them, and either answers it. `cuántos` and
/// `cuántas` are both "how many", and `to leave` is one of the meanings of
/// "to go, to leave". What a card says in brackets counts, so "you (formal)"
/// is not "you (informal)".
class SameMeaning {
  SameMeaning(this.card)
    : _whole = _key(card.native),
      _parts = <String>{for (final m in card.meanings) _key(m)};

  final Card card;
  final String _whole;
  final Set<String> _parts;

  static String _key(String text) => text.trim().toLowerCase();

  /// Whether [other] means [card]'s whole meaning too, so that its word
  /// answers [card]'s prompt. A rules table's cell asks for a form of one
  /// word, so only that word's forms answer it.
  bool answeredBy(Card other) {
    if (_whole.isEmpty || other.isGrammarCell != card.isGrammarCell) {
      return false;
    }
    if (other.rule?.word != card.rule?.word) return false;
    // Cheap first: [Card.meanings] splits the text.
    bool may(String text) => text.toLowerCase().contains(_whole);
    return (may(other.native) || other.altNative.any(may)) &&
        other.meanings.any((m) => _key(m) == _whole);
  }

  /// Whether [other] and [card] could be taken for one another by meaning:
  /// either one's whole meaning is among the other's.
  bool overlaps(Card other) =>
      answeredBy(other) ||
      (_whole.isNotEmpty && _parts.contains(_key(other.native)));
}

/// The words of [text], split at spaces, without what holds no letter, such
/// as a dash standing alone. Punctuation stays with its word.
List<String> wordsOf(String text) => <String>[
  for (final word in text.trim().split(_space))
    if (_letter.hasMatch(word)) word,
];

/// The words of [text] as the validator's `_words` splits them, for
/// comparing a text's words with its `bases` and with the words a course
/// teaches (DECK-FORMAT.md, Base words): split at white space; within each
/// piece, every punctuation mark, symbol or separator except `’`, `'` and a
/// braille cell splits it too; `’` and `'` are stripped from each end; and
/// what is left empty or is all digits is dropped. Unlike the validator, this does not NFC-normalise
/// (#28).
List<String> wordsForBases(String text) => <String>[
  for (final chunk in text.split(_pySpace))
    for (final piece in chunk.replaceAll(_baseBreak, ' ').split(_pySpace))
      if (piece.replaceAll(_edgeApostrophes, '') case final word
          when word.isNotEmpty && !_allDigits.hasMatch(word))
        word,
];

/// One unstyled sign in Formal SignWriting in ASCII (FSW), as a sign card's
/// target is written: a sign box and its positioned symbols
/// (`M507x507S1f720487x492`, Deck Format, "Sign languages").
final RegExp _fsw = RegExp(
  r'^[BLMR]\d{3}x\d{3}(?:S[123][0-9a-f]{2}[0-5][0-9a-f]\d{3}x\d{3})+$',
);

/// Whether [text] is a sign written in FSW (never shown to a learner).
bool isFswText(String text) => _fsw.hasMatch(text);

/// A punctuation mark, symbol or separator other than an apostrophe or a
/// braille cell, which Unicode files as a symbol but is a letter of its
/// script, so that ⠉⠁⠞ is one word (ADR-0043).
final RegExp _baseBreak = RegExp(
  r"(?!['’\u2800-\u28FF])[\p{P}\p{S}\p{Z}]",
  unicode: true,
);
final RegExp _edgeApostrophes = RegExp(r"^['’]+|['’]+$");
final RegExp _allDigits = RegExp(r'^\p{Nd}+$', unicode: true);

/// White space as Python's `str.split()` sees it.
final RegExp _pySpace = RegExp(
  r'[\t-\r\x1C-\x20\x85\xA0  - '
  r'    　]+',
);

/// [word] as a tile: in lowercase, so that no capital shows where it goes.
/// The English pronoun (I, I'm, I'll) has its capital wherever it stands, and
/// keeps it. [language] is the code of the language [word] is written in,
/// null for a reading.
String tileWord(String word, {String? language}) {
  final lower = word.toLowerCase();
  return language == 'en' && _englishI.hasMatch(lower)
      ? 'I${lower.substring(1)}'
      : lower;
}

final RegExp _englishI = RegExp(r"^i(['’]\p{L}+)?$", unicode: true);

/// The tiles of [text] to put in order (#347): its [wordsOf], each as
/// [tileWord] writes it, without the marks at their edges, which are tiles of
/// their own, so that neither a capital nor a mark shows where a word goes.
/// An apostrophe or a hyphen inside a word stays in it.
List<String> tilesOf(String text, {String? language}) {
  final tiles = <String>[];
  for (final word in wordsOf(text)) {
    final parts = _edges.firstMatch(word)!;
    tiles
      ..addAll(_characters(parts[1]!))
      ..add(tileWord(parts[2]!, language: language))
      ..addAll(_characters(parts[3]!));
  }
  return <String>[
    for (final tile in tiles)
      if (tile.isNotEmpty) tile,
  ];
}

Iterable<String> _characters(String text) =>
    text.runes.map(String.fromCharCode);

final RegExp _edges = RegExp(
  r'^([^\p{L}\p{M}\p{N}]*)(.*?)([^\p{L}\p{M}\p{N}]*)$',
  unicode: true,
  dotAll: true,
);

final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _space = RegExp(r'\s+');

/// A letter, mark or digit: what a word is made of, and [tilesOfWords]
/// never leaves out of one.
final RegExp _wordChar = RegExp(r'[\p{L}\p{M}\p{N}]', unicode: true);

/// The tiles of [text] to put in order, by its [words] as the deck gives
/// them (`words`, DECK-FORMAT.md, Base words) for a script written without
/// spaces: each word, as [tileWord] writes it, and each mark between and
/// around them a tile of its own, as [tilesOf] makes them. 多少钱？ with
/// `["多少", "钱"]` is `多少`, `钱` and `？`. Where the words are not [text]'s,
/// in order and leaving no letter out, [tilesOf].
List<String> tilesOfWords(String text, List<String> words, {String? language}) {
  final tiles = <String>[];
  var at = 0;
  for (final word in words) {
    final i = word.isEmpty ? -1 : text.indexOf(word, at);
    if (i < 0) return tilesOf(text, language: language);
    final gap = _marks(text.substring(at, i));
    if (gap == null) return tilesOf(text, language: language);
    tiles
      ..addAll(gap)
      ..add(tileWord(word, language: language));
    at = i + word.length;
  }
  final rest = _marks(text.substring(at));
  if (rest == null) return tilesOf(text, language: language);
  return tiles..addAll(rest);
}

/// The marks of [gap], each a tile, without its spaces; null where it has
/// a letter, a mark or a digit, which a word should have held.
List<String>? _marks(String gap) {
  if (_wordChar.hasMatch(gap)) return null;
  return <String>[
    for (final c in _characters(gap))
      if (c.trim().isNotEmpty) c,
  ];
}

/// [words], the words of [from], carried over to [to], the same text in
/// another script, letter for letter: each word takes as many of [to]'s
/// letters as it has of [from]'s, marks and spaces aside. Null where the
/// two have not as many letters, or a word has none.
List<String>? carryWords(
  List<String> words, {
  required String from,
  required String to,
}) {
  final letters = <String>[
    for (final c in _characters(to))
      if (_wordChar.hasMatch(c)) c,
  ];
  final counts = <int>[
    for (final word in words)
      _characters(word).where(_wordChar.hasMatch).length,
  ];
  final total = _characters(from).where(_wordChar.hasMatch).length;
  if (letters.length != total ||
      counts.fold<int>(0, (a, b) => a + b) != total ||
      counts.contains(0)) {
    return null;
  }
  final carried = <String>[];
  var at = 0;
  for (final n in counts) {
    carried.add(letters.sublist(at, at + n).join());
    at += n;
  }
  return carried;
}

/// The bundled image of [emoji], a card's [Card.picture]: Noto Emoji's
/// picture of it, named by its code points in hex of at least four digits,
/// joined by `_`, without the variation selector U+FE0F
/// (`tools/pictures.py` copies it under this name).
String picturePath(String emoji) {
  final points = <String>[
    for (final rune in emoji.runes)
      if (rune != 0xfe0f) rune.toRadixString(16).padLeft(4, '0'),
  ];
  return 'assets/pictures/emoji_u${points.join('_')}.png';
}
