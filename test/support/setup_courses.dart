/// Two tiny courses for setup: Spanish taught from English and Hindi, and
/// French taught from Hindi only, so that a learner can be asked how well
/// they read the language that would explain it.
library;

const _natives = <String, String>{
  'en': '{ code: en, iso639_3: eng, name: English }',
  'hi': '{ code: hi, iso639_3: hin, name: Hindi }',
};

Map<String, String> _course(
  String code,
  String iso,
  String name,
  String word,
  List<String> natives,
) => <String, String>{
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
  - { id: $code-0001, target: "$word" }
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
  "$code-0001": { native: "g ($native)" }
''',
};

/// Spanish from English and Hindi, French from Hindi alone.
Map<String, String> setupCourses() => <String, String>{
  ..._course('es', 'spa', 'Spanish', 'hola', <String>['en', 'hi']),
  ..._course('fr', 'fra', 'French', 'salut', <String>['hi']),
};
