/// Two tiny courses for setup: Spanish taught from English and Hindi, and
/// French taught from Hindi only, so that a learner can be asked how well
/// they read the language that would explain it. Each has three words, the
/// fewest a lesson can teach: a word is learned by two different questions,
/// and choosing it needs two others to choose from.
library;

const _natives = <String, String>{
  'en': '{ code: en, iso639_3: eng, name: English }',
  'hi': '{ code: hi, iso639_3: hin, name: Hindi }',
};

Map<String, String> _course(
  String code,
  String iso,
  String name,
  List<String> words,
  List<String> natives,
) {
  // Each word, by the id both its core and its layers use.
  final cards = <String, String>{
    for (final (i, word) in words.indexed) '$code-000${i + 1}': word,
  };
  return <String, String>{
    'decks/$code/$code-path.yaml':
        '''
schema: 1
kind: path
id: $code-path
language: $code
units:
  - [$code-a]
''',
    'decks/$code/$code-a.yaml':
        '''
schema: 1
id: $code-a
part: core
language: { code: $code, iso639_3: $iso, name: $name, script: latin }
license: CC0-1.0
cards:
${cards.entries.map((c) => '  - { id: ${c.key}, target: "${c.value}" }').join('\n')}
''',
    for (final native in natives)
      'decks/$code/$native/$code-$native-a.yaml':
          '''
schema: 1
id: $code-$native-a
kind: layer
core: $code-a
native: ${_natives[native]}
name: "A"
license: CC0-1.0
cards:
${cards.keys.map((id) => '  "$id": { native: "$id ($native)" }').join('\n')}
''',
  };
}

/// Spanish from English and Hindi, French from Hindi alone.
Map<String, String> setupCourses() => <String, String>{
  ..._course(
    'es',
    'spa',
    'Spanish',
    <String>['hola', 'gracias', 'casa'],
    <String>['en', 'hi'],
  ),
  ..._course(
    'fr',
    'fra',
    'French',
    <String>['salut', 'merci', 'maison'],
    <String>['hi'],
  ),
};
