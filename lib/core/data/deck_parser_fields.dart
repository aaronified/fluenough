part of 'deck_parser.dart';

const _headerFields = {
  'schema',
  'id',
  'name',
  'kind',
  'language',
  'native',
  'license',
  'authors',
  'source',
  'description',
  'tags',
  'cards',
  'pattern',
  'theme',
  'passages',
  // The characters' readings and levels (deck_character.dart, #1226).
  'character_scheme',
  // The deck kinds (deck_kinds.dart), read tolerantly.
  ..._kindHeaderKeys,
};

final _scriptId = RegExp(r'^[a-z]+(?:_[a-z]+)*$');

const _cardFields = {
  'hears',
  // A private package's card that replaces a built-in card (#1017,
  // Plan-Private-Languages): the id of the card it replaces, read by the
  // package's checks and never by the parser, so a deck of the repository
  // that has it fails the validator, which does not know it.
  'replaces',
  'id',
  'target',
  'native',
  'reading',
  'ipa',
  'phonetic',
  'phonetic_source',
  'alt_target',
  'target_scripts',
  'words',
  'alt_native',
  'not_synonyms',
  'pos',
  'gender',
  'tags',
  'notes',
  'audio',
  'audio_credit',
  'examples',
  'modes',
  'pair',
  'picture',
  'picture_ask',
  'image',
  'image_credit',
  'phrasebook',
  'bases',
  'rules',
  'wiktionary',
  'register',
  'frequency',
  // A reviewer's proposed change (ADR-0038), read by [proposalsIn].
  'proposed',
  // Who checked the card (#449), read by [checkedByIn].
  'checked_by',
  // Which data points of the card are settled (#519), read by [verifiedIn].
  'verified',
  // What reviewers said about each facet of the card (ADR-0058, W9), read by
  // [facetChecksIn].
  'facet_checks',
  // The deck kinds (deck_kinds.dart): a card's source block, level, creator
  // and legacy.
  ..._kindCardKeys,
  // A script deck's character data (deck_character.dart, #1226).
  'character',
};

/// A layer-only card's fields: a single-file card's, its id being its key.
final _layerCardFields = _cardFields.difference(const {'id', 'replaces'});

/// What a ref may give: the native side of a card written in another deck
/// (ADR-0018).
const _refFields = {
  'ref',
  'native',
  'reading',
  'ipa',
  'alt_native',
  'not_synonyms',
  'tags',
  'notes',
  'examples',
  'modes',
  'wiktionary',
  // A reviewer's proposed change (ADR-0038), read by [proposalsIn].
  'proposed',
  // Who checked the card (#449), read by [checkedByIn].
  'checked_by',
  // Which data points of the card are settled (#519), read by [verifiedIn].
  'verified',
  // What reviewers said about each facet of the card (ADR-0058, W9), read by
  // [facetChecksIn].
  'facet_checks',
};

// The B1 format (docs/DECK-FORMAT.md).
const _coreHeaderFields = {
  'schema',
  'id',
  'part',
  'kind',
  'language',
  'license',
  'authors',
  'source',
  'tags',
  'theme',
  'cards',
  'pattern',
  'table',
  'rules',
  // The characters' readings and levels (deck_character.dart, #1226).
  'character_scheme',
  ..._kindHeaderKeys,
};

const _layerHeaderFields = {
  'schema',
  'id',
  'kind',
  'core',
  'native',
  'name',
  'description',
  'license',
  'authors',
  'source',
  'tags',
  'cards',
  'pattern',
  'table',
  'rules',
  // A layer has no kind fields: the validator refuses them, and they are
  // read from its core. Allowed here so that none can break a layer.
  ..._kindHeaderKeys,
};

const _coreCardFields = {
  'hears',
  'replaces',
  'warning',
  'not_sounds_like',
  'not_looks_like',
  'id',
  'target',
  'reading',
  'ipa',
  'phonetic',
  'phonetic_source',
  'alt_target',
  'target_scripts',
  'words',
  'pos',
  'gender',
  'tags',
  'audio',
  'audio_credit',
  'examples',
  'modes',
  'picture',
  'picture_ask',
  'image',
  'image_credit',
  'notes',
  'phrasebook',
  'bases',
  'rules',
  'register',
  'frequency',
  // Card data (DECK-FORMAT.md, Card data): the fields of [_itemFields].
  'synonyms',
  'antonyms',
  'collocations',
  'confusables',
  'forms',
  'senses',
  // A reviewer's proposed change (ADR-0038), read by [proposalsIn].
  'proposed',
  // Who checked the card (#449), read by [checkedByIn].
  'checked_by',
  // Which data points of the card are settled (#519), read by [verifiedIn].
  'verified',
  // What reviewers said about each facet of the card (ADR-0058, W9), read by
  // [facetChecksIn].
  'facet_checks',
  // The deck kinds (deck_kinds.dart).
  ..._kindCardKeys,
  // A script deck's character data (deck_character.dart, #1226).
  'character',
};

/// A core card's item lists (DECK-FORMAT.md, Card data), and each item's
/// fields: a card by `ref`, or a word written in full. Every item may take
/// `ipa` and `source` (owner, 2026-10-15, #506).
const _itemFields = <String, Set<String>>{
  'synonyms': {'id', 'word', 'ref', 'reading', 'ipa', 'source'},
  'antonyms': {'id', 'word', 'ref', 'reading', 'ipa', 'source'},
  'collocations': {'id', 'word', 'ref', 'reading', 'ipa', 'source'},
  'confusables': {'id', 'word', 'ref', 'reading', 'ipa', 'kind', 'source'},
  'forms': {'id', 'kind', 'word', 'reading', 'ipa', 'source'},
};

const _senseFields = {'id', 'pos', 'examples', 'source'};

const _coreRefFields = {
  'ref',
  'reading',
  'ipa',
  'tags',
  'modes',
  'examples',
  'notes',
  // A reviewer's proposed change (ADR-0038), read by [proposalsIn].
  'proposed',
  // Who checked the card (#449), read by [checkedByIn].
  'checked_by',
  // Which data points of the card are settled (#519), read by [verifiedIn].
  'verified',
  // What reviewers said about each facet of the card (ADR-0058, W9), read by
  // [facetChecksIn].
  'facet_checks',
};

const _coreExampleFields = {
  'target',
  'reading',
  'ipa',
  'bases',
  'source',
  'language',
  'sounds',
  'words',
  'target_scripts',
};

const _layerEntryFields = {
  'native',
  // A set card's explanation (DECK-FORMAT.md, Set cards).
  'explanation',
  'alt_native',
  'not_synonyms',
  'notes',
  'examples',
  'bases',
  'wiktionary',
  // A short entry imported from Wiktionary (DECK-FORMAT.md, A layer).
  'dictionary',
  // Card data (DECK-FORMAT.md, Card data): the fields of [_itemFields].
  'synonyms',
  'antonyms',
  'collocations',
  'confusables',
  'forms',
  'senses',
  // A reviewer's proposed change (ADR-0038), read by [proposalsIn].
  'proposed',
  // Who checked the card (#449), read by [checkedByIn].
  'checked_by',
  // Which data points of the card are settled (#519), read by [verifiedIn].
  'verified',
  // What reviewers said about each facet of the card (ADR-0058, W9), read by
  // [facetChecksIn].
  'facet_checks',
};

const _noteFields = {'kind', 'text', 'id', 'ref', 'source', 'words', 'region'};

const _noteWordFields = {'word', 'reading', 'ipa'};

const _baseFields = {
  'word',
  'ref',
  'base',
  'reading',
  'ipa',
  'meaning',
  'wiktionary',
};

const _tableFields = {'applies_to', 'slots', 'rows'};

const _appliesToFields = {'pos', 'tags', 'except'};

const _rowFields = {'word', 'key', 'forms', 'readings', 'ipas'};

const _ruleFields = {'id', 'slots', 'words'};

/// YAML 1.1's boolean words, which a slot key or a note id may not be:
/// other tools may still read them as booleans.
const _yaml11Words = {'yes', 'no', 'on', 'off', 'true', 'false', 'y', 'n'};

/// A slot key or a written note id: it starts with a letter, so it is never
/// a number, nor a note's position.
final _letterKey = RegExp(r'^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$');

/// A placeholder in a note's text or a rule's explanation (DECK-FORMAT.md,
/// Notes), and anything that looks like one.
final _placeholder = RegExp(r'\{([1-9][0-9]*)\}');

final _bracedNumber = RegExp(r'\{([0-9]+)\}');

const _patternFields = {
  'name',
  'slot_name',
  'slots',
  'prompt',
  'entries',
  'notes',
};

const _entryFields = {
  'lemma',
  'key',
  'gloss',
  'forms',
  'reading',
  'readings',
  'ipa',
  'ipas',
};

const _passageFields = {
  'id',
  'title',
  'sentences',
  'source',
  'theme',
  'questions',
  'glossary',
  // The deck kinds (deck_kinds.dart): a culture passage's level, creator
  // and legacy; its `source` may be a mapping.
  'level',
  'creator',
  'legacy',
};

const _sentenceFields = {'text', 'reading', 'ipa'};

const _glossFields = {'word', 'modern', 'reading', 'ipa', 'meaning', 'note'};

const _questionFields = {'id', 'prompt', 'options', 'answer'};

const _exampleFields = {
  'target',
  'native',
  'reading',
  'ipa',
  'bases',
  'source',
  'language',
  'sounds',
  'words',
  'target_scripts',
};

const _authorFields = {'name', 'url'};

/// Deck and card ids: lowercase letters and digits, joined by single hyphens.
final _languageCodePattern = RegExp(r'^[a-z]{2,3}(?:-[A-Za-z0-9]+)*$');

final _idPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');

/// A language code keying a reading question's text, such as `en`.
final _languageCode = RegExp(r'^[a-z]{2,3}$');

final _iso639_3Pattern = RegExp(r'^[a-z]{3}$');
