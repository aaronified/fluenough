/// The other spellings decks use of a card tag, each with the one the app
/// counts and names it by (#2512). One course can hold both.
const Map<String, String> _tagVariants = <String, String>{
  'places': 'place',
  'adverbs': 'adverb',
  'adv': 'adverb',
  'pronouns': 'pronoun',
  'emergencies': 'emergency',
  'questions': 'question',
  'numbers': 'number',
  'adj': 'adjective',
};

/// The spelling [tag] is counted and named by: `place` for `places`.
String tagKey(String tag) => _tagVariants[tag] ?? tag;

/// Every spelling a card may carry [tag] under.
Set<String> tagSpellings(String tag) {
  final key = tagKey(tag);
  return <String>{
    key,
    for (final MapEntry(key: variant, value: of) in _tagVariants.entries)
      if (of == key) variant,
  };
}
