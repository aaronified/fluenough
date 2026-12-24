/// What a reviewer says about cards, kept on the phone until it is sent
/// (docs/plans/deck-browser.md, "Review in the app, by mail"): which cards
/// look right, the changes they suggest, how offensive a rude word is, and
/// whether a word really sounds or looks like a rude one.
///
/// Stored as JSON in the profile's settings ([Reviews.toJson]); sent as one
/// file per deck (`review_file.dart`).
library;

import 'dart:convert';

import 'facets.dart';
import 'review_problems.dart';
import 'review_receipt.dart';
import 'sent_mail.dart';

/// The part of a card a suggestion is about, as "Suggest a change" offers
/// them. The names are written to the review file, so they are permanent.
///
/// [base] is one of the card's base words (its `bases`, #410, #476): the
/// [Suggestion] names which by its [Suggestion.word], and says by its
/// [Suggestion.action] whether it is added, changed or removed. One from
/// before #476 has no action: it changes the meaning of a base written in
/// full, and its [Suggestion.now] and [Suggestion.text] are that meaning.
///
/// [alt] is the card's accepted alternative answers, "Also heard"
/// (`alt_target`), one a line: suggested with a change to the [word], to
/// keep the old word as one (#476).
///
/// [place] is where the card belongs (#477): a suggestion to move it to
/// another deck of the course's path. Its [Suggestion.now] and
/// [Suggestion.text] are the ids of the deck it is in and of the deck it
/// is moved to, never free text, and its [Suggestion.label] names the
/// target for people. The review bot refuses a target the path does not
/// list: a new theme goes by pull request.
///
/// Every field of a card can be reviewed (#508). The parts from
/// [phonetic] on are those: a scalar ([gender], [register], [hears]) is a
/// text suggestion like [reading]; a list ([isList]: [senses], [examples],
/// [synonyms] and the rest) is suggested one item at a time, the item named
/// by [Suggestion.word] and added or changed by [Suggestion.action]; and a
/// part that only a tool writes or a recording or image the reviewer cannot
/// change ([flagOnly]) is flagged, never edited. [warning] is the one
/// warning the teach card shows (#691): its text is a warning's id, a note's
/// `id`, `senses` or `none`.
///
/// [altNative] and [notSynonyms] (ADR-0050) are the two lists of a card's
/// native side a reviewer only adds to: another accepted answer, and a word
/// that is not a synonym of the card's answer. Each suggestion adds one item,
/// as `action: "add"` with the item in [Suggestion.text] and `new-N` as its
/// [Suggestion.word]; never a change or a removal. In a review file their
/// names are `alt_native` and `not_synonyms` ([CardPartWire.wire]).
enum CardPart {
  word,
  reading,
  ipa,
  meaning,
  notes,
  example,
  picture,
  base,
  alt,
  place,
  phonetic,
  gender,
  register,
  hears,
  frequency,
  warning,
  senses,
  examples,
  synonyms,
  antonyms,
  confusables,
  forms,
  collocations,
  pairs,
  facts,
  dictionary,
  image,
  recording,
  setCard,
  altNative,
  notSynonyms,
}

/// How a [CardPart] is named in a review file.
extension CardPartWire on CardPart {
  /// The part's name in a review file: the review bot reads `alt_native` and
  /// `not_synonyms`, so these two are not their Dart names.
  String get wire => switch (this) {
    CardPart.altNative => 'alt_native',
    CardPart.notSynonyms => 'not_synonyms',
    _ => name,
  };

  /// The part a review file names [wire], or null when it is not one.
  static CardPart? fromWire(Object? wire) {
    for (final part in CardPart.values) {
      if (part.wire == wire) return part;
    }
    return null;
  }
}

/// What a [CardPart] is for, which says how the sheet offers it.
extension CardPartKind on CardPart {
  /// A list a reviewer only adds items to (ADR-0050): a suggestion on it is
  /// an item added, with `new-N` as its word, and never an edit or a removal.
  bool get isAddOnly =>
      this == CardPart.altNative || this == CardPart.notSynonyms;

  /// A list field: a suggestion on it names an item ([Suggestion.word]) and
  /// adds or changes it, and each item can be checked "Looks right".
  bool get isList => switch (this) {
    CardPart.senses ||
    CardPart.examples ||
    CardPart.synonyms ||
    CardPart.antonyms ||
    CardPart.confusables ||
    CardPart.forms ||
    CardPart.collocations ||
    CardPart.pairs ||
    CardPart.facts ||
    CardPart.dictionary => true,
    _ => false,
  };

  /// A part reviewers only flag: written by a tool (the narrow IPA, the
  /// frequency), or a recording, an image or a set card, which a reviewer
  /// cannot record, draw or write.
  bool get flagOnly => switch (this) {
    CardPart.phonetic ||
    CardPart.frequency ||
    CardPart.image ||
    CardPart.recording ||
    CardPart.setCard => true,
    _ => false,
  };
}

/// What a suggestion on a base does (#476). The names are written to the
/// review file, so they are permanent.
enum BaseAction { add, edit, remove }

/// A base word as a suggestion gives it: written in full, its [base] form,
/// [reading] and [meaning], or by [ref], the card that teaches it. The word
/// of the target it explains is the suggestion's [Suggestion.word].
class BaseForm {
  const BaseForm({this.base, this.reading, this.meaning, this.ref, this.link});

  final String? base;
  final String? reading;
  final String? meaning;

  /// The id of the card that teaches the base, which then gives its form,
  /// reading and meaning.
  final String? ref;

  /// False when the base form is another card's word and the reviewer
  /// chose not to link it, so that the review bot writes it in full; null
  /// otherwise.
  final bool? link;

  bool get byRef => ref != null;

  Map<String, Object?> toJson() => <String, Object?>{
    if (ref case final r?)
      'ref': r
    else ...<String, Object?>{
      'base': ?base,
      'reading': ?reading,
      'meaning': ?meaning,
      if (link == false) 'link': false,
    },
  };

  static BaseForm? fromJson(Object? json) {
    if (json is! Map) return null;
    String? text(String key) => switch (json[key]) {
      final String t when t.trim().isNotEmpty => t,
      _ => null,
    };
    final ref = text('ref');
    final base = text('base');
    if (ref == null && base == null) return null;
    return ref != null
        ? BaseForm(ref: ref)
        : BaseForm(
            base: base,
            reading: text('reading'),
            meaning: text('meaning'),
            link: json['link'] == false ? false : null,
          );
  }

  @override
  bool operator ==(Object other) =>
      other is BaseForm &&
      other.base == base &&
      other.reading == reading &&
      other.meaning == meaning &&
      other.ref == ref &&
      other.link == link;

  @override
  int get hashCode => Object.hash(base, reading, meaning, ref, link);
}

/// Whether a rude word can be friendly among peers, as a rater says
/// (docs/plans/offensive-words.md).
enum Friendly { yes, no, sometimes }

/// How a word is like a rude one: by sound, a care when speaking, or by
/// writing, a care when writing (docs/plans/offensive-words.md).
enum AlikeKind { sound, look }

/// A change suggested to one part of a card: what it says [now], the
/// suggestion, and why.
class Suggestion {
  const Suggestion({
    required this.part,
    required this.now,
    required this.text,
    this.why = '',
    this.word,
    this.action,
    this.was,
    this.base,
    this.label,
    this.flag = false,
  });

  final CardPart part;

  /// A flag (#508): the reviewer says the part is missing or wrong, and
  /// offers no text. [now] and [text] are empty. For a list part it flags
  /// the whole field, so there is no [word].
  final bool flag;

  /// For a [CardPart.base] suggestion, the base's word as it stands in the
  /// card's target: the key the layer gives its meaning by. For an item of
  /// a list part (#508), the item's key in the field, or `new-N` for an
  /// item added. Null for any other part.
  final String? word;

  /// For a [CardPart.base] suggestion since #476, whether the base is
  /// added, changed or removed; null for one from before, which changes a
  /// base's meaning only. For an item of a list part ([CardPartKind.isList],
  /// #508), [BaseAction.add] or [BaseAction.edit]: never a removal.
  final BaseAction? action;

  /// The base as it was, for a base changed or removed.
  final BaseForm? was;

  /// The base as suggested, for a base added or changed.
  final BaseForm? base;

  /// For a [CardPart.place] suggestion, the target's name as the reviewer
  /// saw it ("Unit 24 · Home and neighbourhood"), for the pages that list
  /// the suggestion; the review bot reads [text], the deck's id.
  final String? label;

  /// What the part said when the suggestion was made, so that the file
  /// stands on its own if the deck changes.
  final String now;
  final String text;
  final String why;

  /// Whether this and [other] are about the same part: the same [part],
  /// and for a base, the same [word]. A card keeps one suggestion a part.
  bool samePart(Suggestion other) => part == other.part && word == other.word;

  Map<String, Object?> toJson() => <String, Object?>{
    'part': part.wire,
    'word': ?word,
    'action': ?action?.name,
    'was': ?was?.toJson(),
    'base': ?base?.toJson(),
    'label': ?label,
    if (flag) 'flag': true,
    'now': now,
    'text': text,
    if (why.isNotEmpty) 'why': why,
  };

  static Suggestion? fromJson(Object? json) {
    if (json is! Map) return null;
    final part = CardPartWire.fromWire(json['part']);
    final now = json['now'];
    final text = json['text'];
    final why = json['why'];
    final word = json['word'];
    if (part == null || now is! String || text is! String) return null;
    final flag = json['flag'] == true;
    final isBase = part == CardPart.base;
    // An item of a list part names the item; a flag on a list part does not.
    final isItem = (part.isList || part.isAddOnly) && !flag;
    if ((isBase || isItem) && (word is! String || word.isEmpty)) {
      return null;
    }
    final label = json['label'];
    final action = isBase || isItem
        ? BaseAction.values.asNameMap()[json['action']]
        : null;
    if ((isBase || isItem) && json['action'] != null && action == null) {
      return null;
    }
    if (isItem && action == BaseAction.remove) return null;
    // An item added to a list a reviewer only adds to is never a change.
    if (part.isAddOnly && !flag && action != BaseAction.add) return null;
    final was = isBase && action != null
        ? BaseForm.fromJson(json['was'])
        : null;
    final base = isBase && action != null
        ? BaseForm.fromJson(json['base'])
        : null;
    final complete =
        !isBase ||
        switch (action) {
          null => true,
          BaseAction.add => base != null,
          BaseAction.edit => base != null && was != null,
          BaseAction.remove => was != null,
        };
    if (!complete) return null;
    return Suggestion(
      part: part,
      now: now,
      text: text,
      why: why is String ? why : '',
      word: isBase || isItem ? word as String : null,
      action: action,
      was: action == BaseAction.add ? null : was,
      base: action == BaseAction.remove ? null : base,
      label: part == CardPart.place && label is String && label.isNotEmpty
          ? label
          : null,
      flag: flag,
    );
  }
}

/// How offensive a rude word is to native speakers in general, 1 to 9
/// (Janschewitz 2008's question, in the owner's wording), where the rater
/// speaks the language, and whether it can be friendly among peers.
class WordRating {
  const WordRating({required this.score, this.region, this.friendly})
    : assert(score >= minScore && score <= maxScore);

  static const int minScore = 1;
  static const int maxScore = 9;

  /// The region id answered, from the language's regions, or [elsewhere].
  /// Null for a language with no regions, or when the rater did not say.
  final String? region;

  /// The answer "Elsewhere" is stored as, after the language's own regions.
  static const String elsewhere = 'elsewhere';

  final int score;
  final Friendly? friendly;

  Map<String, Object?> toJson() => <String, Object?>{
    'score': score,
    'region': ?region,
    'friendly': ?friendly?.name,
  };

  static WordRating? fromJson(Object? json) {
    if (json is! Map) return null;
    final score = json['score'];
    final region = json['region'];
    if (score is! int || score < minScore || score > maxScore) return null;
    return WordRating(
      score: score,
      region: region is String ? region : null,
      friendly: Friendly.values.asNameMap()[json['friendly']],
    );
  }
}

/// A reviewer's answer on a pair the similarity check found: whether the
/// card really sounds (or looks) like the rude word [partner], and if so the
/// care note learners read, at most [careLimit] letters.
class AlikeCheck {
  const AlikeCheck({
    required this.partner,
    required this.kind,
    required this.real,
    this.care = '',
  });

  /// The most letters a care note may have (owner, 2026-10-09).
  static const int careLimit = 40;

  /// The rude word's card id.
  final String partner;
  final AlikeKind kind;

  /// Confirmed: a real risk. False: rejected.
  final bool real;

  /// What to take care of, such as "Keep the long ā". Empty when rejected.
  final String care;

  Map<String, Object?> toJson() => <String, Object?>{
    'with': partner,
    'kind': kind.name,
    'real': real,
    if (care.isNotEmpty) 'care': care,
  };

  static AlikeCheck? fromJson(Object? json) {
    if (json is! Map) return null;
    final partner = json['with'];
    final kind = AlikeKind.values.asNameMap()[json['kind']];
    final real = json['real'];
    final care = json['care'];
    if (partner is! String || kind == null || real is! bool) return null;
    return AlikeCheck(
      partner: partner,
      kind: kind,
      real: real,
      care: care is String ? care : '',
    );
  }
}

/// What a reviewer answers to another reviewer's proposed change
/// (ADR-0038). An edit is a suggestion of the reviewer's own, sent with the
/// card; the proposal it edits keeps waiting. The names are written to the
/// review file, so they are permanent.
enum ProposalVerdict { accept, edit, reject }

/// A reviewer's answer to the proposal [id]: what they said, and the
/// proposal's [field] and [text], so that the file stands on its own and an
/// acceptance is of the text verbatim.
class ProposalAnswer {
  const ProposalAnswer({
    required this.id,
    required this.verdict,
    required this.field,
    required this.text,
  });

  final String id;
  final ProposalVerdict verdict;
  final String field;
  final String text;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'answer': verdict.name,
    'field': field,
    'text': text,
  };

  static ProposalAnswer? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final verdict = ProposalVerdict.values.asNameMap()[json['answer']];
    final field = json['field'];
    final text = json['text'];
    if (id is! String ||
        verdict == null ||
        field is! String ||
        text is! String) {
      return null;
    }
    return ProposalAnswer(id: id, verdict: verdict, field: field, text: text);
  }
}

/// Everything a reviewer has said about one card, and when they last
/// changed it.
class CardReview {
  const CardReview({
    required this.at,
    this.right = false,
    this.suggestions = const <Suggestion>[],
    this.rating,
    this.alike,
    this.answers = const <String, ProposalAnswer>{},
    this.itemsRight = const <String>{},
    this.facets = const <Facet, FacetAnswer>{},
    this.receipts = const <ReviewReceipt>[],
  });

  /// The key [itemsRight] holds for the item [key] of the list [part]
  /// (#508).
  static String itemKey(CardPart part, String key) => '${part.name}:$key';

  final DateTime at;

  /// The items of the card's list fields this reviewer checked "Looks
  /// right", each as [itemKey] writes it. Independent of [right], which is
  /// the whole card, and of the suggestions.
  final Set<String> itemsRight;

  /// "Looks right". Never with [suggestions] or a [flagged] facet.
  final bool right;

  /// The answers to the card's facets, one a facet at most (ADR-0058, W1):
  /// right, or flagged with pointer tags. Independent of [right] and of the
  /// suggestions, which older reviews and the screens built on them still
  /// use. In a file as `facets`, which a reader that does not know it
  /// ignores.
  final Map<Facet, FacetAnswer> facets;

  /// What the reviewer saw when they answered, for the stale-review rule;
  /// in a file as `receipts`.
  final List<ReviewReceipt> receipts;

  /// The changes suggested to the card, one a part at most (#468), in the
  /// order the parts are shown.
  final List<Suggestion> suggestions;
  final WordRating? rating;
  final AlikeCheck? alike;

  /// The reviewer's answers to other reviewers' proposals on the card, by
  /// proposal id.
  final Map<String, ProposalAnswer> answers;

  /// Whether a facet of the card is flagged as wrong.
  bool get flagged => facets.values.any((a) => a.isFlagged);

  /// Whether the card is marked: right, or with a suggestion or a flag.
  bool get marked => right || suggestions.isNotEmpty || flagged;

  /// This review with its time set to [time]: what keeps a review held back
  /// from a mail waiting to send, since a review is unsent when it is newer
  /// than the deck's last send.
  CardReview withAt(DateTime time) => CardReview(
    at: time,
    right: right,
    suggestions: suggestions,
    rating: rating,
    alike: alike,
    answers: answers,
    itemsRight: itemsRight,
    facets: facets,
    receipts: receipts,
  );

  /// Whether there is anything to send.
  bool get isEmpty =>
      !marked &&
      rating == null &&
      alike == null &&
      answers.isEmpty &&
      itemsRight.isEmpty &&
      facets.isEmpty &&
      receipts.isEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    'at': at.toUtc().toIso8601String(),
    if (right) 'looks_right': true,
    // One suggestion is written as before; more go in a list, which the
    // review bot reads as well (#468).
    if (suggestions.length == 1)
      'suggestion': suggestions.single.toJson()
    else if (suggestions.isNotEmpty)
      'suggestions': <Object?>[for (final s in suggestions) s.toJson()],
    'rating': ?rating?.toJson(),
    'alike': ?alike?.toJson(),
    if (answers.isNotEmpty)
      'proposals': <Object?>[for (final a in answers.values) a.toJson()],
    if (itemsRight.isNotEmpty) 'items_right': itemsRight.toList(),
    if (facets.isNotEmpty)
      'facets': <String, Object?>{
        for (final MapEntry(:key, :value) in facets.entries)
          key.wire: value.toJson(),
      },
    if (receipts.isNotEmpty)
      'receipts': <Object?>[for (final r in receipts) r.toJson()],
  };

  /// The review [json] holds, or null. [cardId] is the card it is the
  /// review of, for a receipt that does not name it.
  static CardReview? fromJson(Object? json, {String? cardId}) {
    if (json is! Map) return null;
    final at = DateTime.tryParse('${json['at']}');
    if (at == null) return null;
    final many = json['suggestions'];
    final suggestions = <Suggestion>[];
    for (final s in <Suggestion?>[
      Suggestion.fromJson(json['suggestion']),
      if (many is List) ...many.map(Suggestion.fromJson),
    ].nonNulls) {
      if (!suggestions.any(s.samePart)) suggestions.add(s);
    }
    final proposals = json['proposals'];
    final checked = json['items_right'];
    final facets = _facetsFromJson(json['facets']);
    return CardReview(
      at: at,
      itemsRight: Set<String>.unmodifiable(<String>{
        if (checked is List)
          for (final k in checked)
            if (k is String && k.contains(':')) k,
      }),
      // A problem said of the card outweighs a "Looks right" kept beside it
      // by an earlier version of the app.
      right:
          json['looks_right'] == true &&
          suggestions.isEmpty &&
          !facets.values.any((a) => a.isFlagged),
      suggestions: List<Suggestion>.unmodifiable(suggestions),
      rating: WordRating.fromJson(json['rating']),
      alike: AlikeCheck.fromJson(json['alike']),
      answers: Map<String, ProposalAnswer>.unmodifiable(
        <String, ProposalAnswer>{
          if (proposals is List)
            for (final a in proposals.map(ProposalAnswer.fromJson).nonNulls)
              a.id: a,
        },
      ),
      facets: facets,
      receipts: _receiptsFromJson(json['receipts'], cardId),
    );
  }

  /// The facet answers [json] holds. One bad entry is reported and left
  /// out; the others stay.
  static Map<Facet, FacetAnswer> _facetsFromJson(Object? json) {
    if (json == null) return const <Facet, FacetAnswer>{};
    if (json is! Map) {
      ReviewProblems.report('facets is not an object');
      return const <Facet, FacetAnswer>{};
    }
    final out = <Facet, FacetAnswer>{};
    for (final MapEntry(:key, :value) in json.entries) {
      try {
        final facet = Facet.fromWire(key);
        if (facet == null) {
          ReviewProblems.report('facets: unknown facet $key');
          continue;
        }
        final answer = FacetAnswer.fromJson(facet, value);
        if (answer != null) out[facet] = answer;
      } on Object catch (e) {
        ReviewProblems.report('facets: entry unreadable: $e');
      }
    }
    return Map<Facet, FacetAnswer>.unmodifiable(out);
  }

  static List<ReviewReceipt> _receiptsFromJson(Object? json, String? cardId) {
    if (json == null) return const <ReviewReceipt>[];
    if (json is! List) {
      ReviewProblems.report('receipts is not a list');
      return const <ReviewReceipt>[];
    }
    return List<ReviewReceipt>.unmodifiable(<ReviewReceipt>[
      for (final entry in json) ?ReviewReceipt.fromJson(entry, cardId: cardId),
    ]);
  }
}

/// One deck's review: its cards' reviews by card id, when the reviewer
/// signed it off, and when it was last sent.
class DeckReview {
  const DeckReview({
    required this.deckId,
    required this.language,
    this.cards = const <String, CardReview>{},
    this.signedOff,
    this.sent,
  });

  final String deckId;

  /// The deck's language code, which the file and the mail's subject carry.
  final String language;
  final Map<String, CardReview> cards;

  /// When the reviewer signed off every card, or null.
  final DateTime? signedOff;

  /// When the review was last sent, or null if never. A send only opens the
  /// mail app: [Reviews.unsendMail] puts it back for a mail that did not go.
  final DateTime? sent;

  bool _unsent(DateTime at) => sent == null || at.isAfter(sent!);

  /// The card reviews made or changed since the last send, by card id.
  Map<String, CardReview> get unsentCards => <String, CardReview>{
    for (final MapEntry(:key, :value) in cards.entries)
      if (!value.isEmpty && _unsent(value.at)) key: value,
  };

  /// The card reviews that have been sent, by card id: those not changed
  /// since the last send. Empty for a deck never sent.
  Map<String, CardReview> get sentCards => sent == null
      ? const <String, CardReview>{}
      : <String, CardReview>{
          for (final MapEntry(:key, :value) in cards.entries)
            if (!value.isEmpty && !_unsent(value.at)) key: value,
        };

  /// Whether a sign-off has not been sent yet.
  bool get unsentSignOff => signedOff != null && _unsent(signedOff!);

  /// Whether there is anything to send.
  bool get hasUnsent => unsentCards.isNotEmpty || unsentSignOff;

  /// How many of the deck's cards are marked right, or with a suggestion or
  /// a flag.
  int get markedCount => cards.values.where((c) => c.marked).length;

  DeckReview copyWith({
    Map<String, CardReview>? cards,
    DateTime? signedOff,
    bool clearSignOff = false,
  }) => DeckReview(
    deckId: deckId,
    language: language,
    cards: Map<String, CardReview>.unmodifiable(cards ?? this.cards),
    signedOff: clearSignOff ? null : signedOff ?? this.signedOff,
    sent: sent,
  );

  /// Sent at [at]. The cards in [held] were left out of the mail: they stay
  /// unsent, as they were reviewed, one millisecond after it.
  DeckReview sentAt(DateTime at, {Set<String> held = const <String>{}}) =>
      DeckReview(
        deckId: deckId,
        language: language,
        cards: held.isEmpty
            ? cards
            : Map<String, CardReview>.unmodifiable(<String, CardReview>{
                for (final MapEntry(:key, :value) in cards.entries)
                  key: held.contains(key) && !value.isEmpty
                      ? value.withAt(at.add(const Duration(milliseconds: 1)))
                      : value,
              }),
        signedOff: signedOff,
        sent: at,
      );

  /// This deck with [sent] as it was before a send that is put back
  /// ([at] null: never sent).
  DeckReview withSent(DateTime? at) => DeckReview(
    deckId: deckId,
    language: language,
    cards: cards,
    signedOff: signedOff,
    sent: at,
  );

  /// The unsent cards without [held]: what a mail carries when the reviewer
  /// dropped some from it.
  DeckReview without(Set<String> held) => held.isEmpty
      ? this
      : DeckReview(
          deckId: deckId,
          language: language,
          cards: Map<String, CardReview>.unmodifiable(<String, CardReview>{
            for (final MapEntry(:key, :value) in cards.entries)
              if (!held.contains(key)) key: value,
          }),
          signedOff: signedOff,
          sent: sent,
        );

  Map<String, Object?> toJson() => <String, Object?>{
    'language': language,
    'cards': <String, Object?>{
      for (final MapEntry(:key, :value) in cards.entries) key: value.toJson(),
    },
    'signed_off': ?signedOff?.toUtc().toIso8601String(),
    'sent': ?sent?.toUtc().toIso8601String(),
  };

  static DeckReview? fromJson(String deckId, Object? json) {
    if (json is! Map) return null;
    final language = json['language'];
    final cards = json['cards'];
    if (language is! String) return null;
    return DeckReview(
      deckId: deckId,
      language: language,
      cards: Map<String, CardReview>.unmodifiable(<String, CardReview>{
        if (cards is Map)
          for (final MapEntry(:key, :value) in cards.entries)
            if (key is String) key: ?CardReview.fromJson(value, cardId: key),
      }),
      signedOff: DateTime.tryParse('${json['signed_off']}'),
      sent: DateTime.tryParse('${json['sent']}'),
    );
  }
}

/// Every deck's review on this phone, by deck id, and the mails sent.
/// Immutable: each change makes a new one.
class Reviews {
  const Reviews([
    this.decks = const <String, DeckReview>{},
    this.mails = const <SentMail>[],
  ]);

  final Map<String, DeckReview> decks;

  /// The mails sent, oldest first, each its own record ([SentMail]).
  final List<SentMail> mails;

  /// Where [mails] are kept in the stored JSON, among the decks. No deck id
  /// starts with an underscore, and an app from before the mail records
  /// reads this entry as a deck it cannot read and leaves it out.
  static const String mailsKey = '_mails';

  DeckReview? of(String deckId) => decks[deckId];

  /// The card's review in [deckId], or null.
  CardReview? card(String deckId, String cardId) =>
      decks[deckId]?.cards[cardId];

  /// The decks with something not sent yet, in the order they were first
  /// reviewed.
  List<DeckReview> get unsent => <DeckReview>[
    for (final deck in decks.values)
      if (deck.hasUnsent) deck,
  ];

  /// With [cardId]'s review in [deckId] replaced by what [change] makes of
  /// it (null when there is none yet), at [at]. A change that leaves
  /// nothing removes the card's review. Any change after a sign-off takes
  /// the sign-off back, since it no longer covers every card as it is.
  Reviews withCard(
    String deckId,
    String language,
    String cardId,
    DateTime at,
    CardReview Function(CardReview? old) change,
  ) {
    final deck =
        decks[deckId] ?? DeckReview(deckId: deckId, language: language);
    final next = change(deck.cards[cardId]);
    final cards = Map<String, CardReview>.of(deck.cards);
    if (next.isEmpty) {
      cards.remove(cardId);
    } else {
      cards[cardId] = next;
    }
    return _with(deck.copyWith(cards: cards, clearSignOff: true));
  }

  /// With [deckId] signed off at [at].
  Reviews signOff(String deckId, String language, DateTime at) {
    final deck =
        decks[deckId] ?? DeckReview(deckId: deckId, language: language);
    return _with(deck.copyWith(signedOff: at));
  }

  /// With [deckIds] marked sent at [at], and the mail recorded: what they
  /// held stays on the phone, to show what the reviewer has done, but is
  /// not sent again, unless the mail is put back ([unsendMail]). The mail
  /// also carries [answerIds], the daily-question answers sent with it.
  /// [held] names, by deck id, the cards the reviewer left out of the mail:
  /// they stay unsent.
  Reviews sentAt(
    Iterable<String> deckIds,
    DateTime at, {
    Iterable<String> answerIds = const <String>[],
    Map<String, Set<String>> held = const <String, Set<String>>{},
  }) {
    var next = this;
    final before = <String, DateTime?>{};
    for (final id in deckIds) {
      final deck = decks[id];
      if (deck == null) continue;
      before[id] = deck.sent;
      next = next._with(deck.sentAt(at, held: held[id] ?? const <String>{}));
    }
    final answers = answerIds.toList();
    if (before.isEmpty && answers.isEmpty) return next;
    return next._withMails(<SentMail>[
      ...mails,
      SentMail(at: at, decks: before, answers: answers),
    ]);
  }

  /// The mail made at [at], or null.
  SentMail? mailAt(DateTime at) =>
      mails.where((m) => m.at.isAtSameMomentAs(at)).firstOrNull;

  /// With [deckIds] of [mail] put back, for a mail that never went: what
  /// they carried waits to send again, as the decks stood before the mail,
  /// and the mail's answers are the caller's to put back. The mail's record
  /// loses them, and is dropped when nothing is left of it. A later mail
  /// that carried the same decks loses them too: waiting again covers
  /// what it sent.
  Reviews unsendMail(SentMail mail, Iterable<String> deckIds) {
    final back = <String>{
      for (final id in deckIds)
        if (mail.decks.containsKey(id)) id,
    };
    var next = this;
    for (final id in back) {
      final deck = decks[id];
      if (deck != null) next = next._with(deck.withSent(mail.decks[id]));
    }
    final kept = <SentMail>[];
    for (final m in mails) {
      if (m.at.isBefore(mail.at)) {
        kept.add(m);
        continue;
      }
      final rest = m.without(back, withAnswers: m.at.isAtSameMomentAs(mail.at));
      if (!rest.isEmpty) kept.add(rest);
    }
    return next._withMails(kept);
  }

  Reviews _with(DeckReview deck) => Reviews(
    Map<String, DeckReview>.unmodifiable(<String, DeckReview>{
      ...decks,
      deck.deckId: deck,
    }),
    mails,
  );

  Reviews _withMails(List<SentMail> next) =>
      Reviews(decks, List<SentMail>.unmodifiable(next));

  String toJson() => jsonEncode(<String, Object?>{
    for (final MapEntry(:key, :value) in decks.entries) key: value.toJson(),
    if (mails.isNotEmpty)
      mailsKey: <Object?>[for (final m in mails) m.toJson()],
  });

  /// [text] as [toJson] wrote it, or null if it is not that. A deck or card
  /// that cannot be read is left out rather than losing the rest. Stored
  /// reviews from before the mail records are read too: a deck whose last
  /// send could still be taken back (`can_unsend`) makes a mail of its own,
  /// with the decks sent at the same time.
  static Reviews? fromJson(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    final stored = json[mailsKey];
    final mails = <SentMail>[
      if (stored is List) ...stored.map(SentMail.fromJson).nonNulls,
    ];
    if (stored == null) {
      final legacy = <DateTime, Map<String, DateTime?>>{};
      for (final MapEntry(:key, :value) in json.entries) {
        if (key is! String || value is! Map || value['can_unsend'] != true) {
          continue;
        }
        final sent = DateTime.tryParse('${value['sent']}');
        if (sent == null) continue;
        legacy.putIfAbsent(sent, () => <String, DateTime?>{})[key] =
            DateTime.tryParse('${value['sent_before']}');
      }
      for (final MapEntry(:key, :value) in legacy.entries) {
        mails.add(SentMail(at: key, decks: value));
      }
      mails.sort((a, b) => a.at.compareTo(b.at));
    }
    return Reviews(
      Map<String, DeckReview>.unmodifiable(<String, DeckReview>{
        for (final MapEntry(:key, :value) in json.entries)
          if (key is String && key != mailsKey)
            key: ?DeckReview.fromJson(key, value),
      }),
      List<SentMail>.unmodifiable(mails),
    );
  }
}
