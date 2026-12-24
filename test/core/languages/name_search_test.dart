import 'dart:io';

import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/core/languages/name_search.dart';
import 'package:fluenough/ui/language_name.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finding a language by its everyday spellings, in every interface language
/// (#2452), on the list the app ships.
void main() {
  final all = parseSpokenLanguages(
    File(spokenLanguagesAsset).readAsStringSync(),
  );

  List<String> found(String query) => <String>[
    for (final l in all)
      if (l.matches(query, names: languageNamesEverywhere(l.code, l.name)))
        l.code,
  ];

  const wanted = <String, List<String>>{
    'hi': <String>[
      'hindi', 'urdu', 'हिंदी', 'हिन्दी', 'उर्दू', 'উর্দু', 'হিন্দি', //
      'હિન્દી', 'હિંદી', 'ઉર્દૂ', 'இந்தி', 'உருது', 'హిందీ', 'హిన్దీ', 'ఉర్దూ',
    ],
    'es': <String>['espanol', 'Español', 'સ્પેનિશ', 'સ્પૅનિશ', 'स्पेनिश'],
    'pt': <String>['portugues', 'Português'],
    'ar': <String>['અરેબિક', 'અરબી'],
    'te': <String>['તેલગુ', 'તેલુગુ', 'తెలుగు'],
    'bn': <String>['બાંગ્લા', 'বাংলা', 'বাংলা ', 'बांग्ला'],
    'fr': <String>['फ्रेंच', 'फ़्रेंच', 'ফ্রেঞ্চ', 'ফরাসি', 'ફ્રેંચ'],
    // Names listed with a joiner, typed without one.
    'bho': <String>['భోజ్పురి'],
    'hne': <String>['ఛత్తీస్గఢీ'],
  };
  for (final MapEntry(key: code, value: queries) in wanted.entries) {
    test('$code is found by ${queries.join(', ')}', () {
      for (final query in queries) {
        expect(found(query), contains(code), reason: query);
      }
    });
  }

  test('another language is not found by a spelling that is not its own', () {
    expect(found('মণিপুরি'), <String>['mni']);
    expect(found('अरेबिक'), <String>['ar']);
    expect(found('zzz'), isEmpty);
    expect(found('  '), isEmpty);
  });

  test('what is marked in a name is what was typed, as the name writes it', () {
    String? marked(String name, String query) {
      final match = NameSearch.find(name, query);
      return match == null ? null : name.substring(match.start, match.end);
    }

    expect(marked('Español', 'espan'), 'Españ');
    expect(marked('हिन्दुस्तानी', 'हिंदु'), 'हिन्दु');
    expect(marked('భోజ్\u200cపురి', 'పురి'), 'పురి');
    // One letter with its dot inside it, or the letter and the dot apart.
    expect(marked('\u0921\u093cच', '\u095cच'), '\u0921\u093cच');
    expect(marked('\u095cच', '\u0921\u093cच'), '\u095cच');
    expect(marked('Telugu', 'x'), isNull);
    expect(marked('Telugu', ' '), isNull);
  });
}
