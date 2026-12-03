// What a language summary holds is kept on the phone, and since #1798 only
// `LanguageSummary.format` says that a kept one is out of date. This test
// pins the summary of one small fixed language, with the format number, so
// that a change to a field, or to a rule a field is worked out by, cannot
// pass without the number being raised (APP-CORE-005).
import 'dart:convert';
import 'dart:io';

import 'package:fluenough/app/deck_catalog.dart';
import 'package:fluenough/app/language_unit_job.dart';
import 'package:fluenough/core/decks/language_summary.dart';
import 'package:flutter_test/flutter_test.dart';

const String _golden = 'test/fixtures/language-summary-golden.json';

/// A deck of [count] cards from id [from]. [head] replaces its licence line
/// (to give it a source, a genre or a theme) and [extra] adds more cards.
String _deck(
  String id,
  int from,
  int count, {
  String head = 'license: CC0-1.0',
  String extra = '',
}) =>
    '''
schema: 1
id: $id
name: "$id"
language: { code: es, iso639_3: spa, name: Spanish, script: latin }
native: { code: en, iso639_3: eng, name: English }
$head
cards:
${[for (var i = 0; i < count; i++) '  - { id: es-${from + i}, target: "w$i", native: "n$i" }'].join('\n')}
$extra''';

void main() {
  test('the summary of the fixture language is the one kept for this '
      'format', () {
    final catalog = DeckCatalog.parseLanguage('es', <String, String>{
      // A deck that names a source (a credit), one with a card that is heard
      // as a form, and a culture deck with a theme.
      'decks/es/es-en-a.yaml': _deck(
        'es-en-a',
        100,
        3,
        head: 'license: CC0-1.0\nsource: "Wiktionary"',
      ),
      'decks/es/es-en-b.yaml': _deck(
        'es-en-b',
        200,
        2,
        extra: '  - { id: es-299, target: "w9", native: "n9", hears: form }\n',
      ),
      'decks/es/es-en-c.yaml': _deck(
        'es-en-c',
        300,
        2,
        head: 'license: CC0-1.0\ngenre: culture\nlevel: A2\ntheme: home',
      ),
    });
    expect(catalog.broken, isEmpty);
    final summary = summariseLanguage(
      catalog,
      'es',
      const SummaryStamp(
        format: LanguageSummary.format,
        filesDigest: 'd',
        app: '1.0.0',
      ),
    );
    final actual = jsonDecode(encodeSummaries(<LanguageSummary>[summary]));
    final kept = jsonDecode(File(_golden).readAsStringSync());
    expect(
      actual,
      equals(kept),
      reason:
          'What a summary holds changed: raise LanguageSummary.format in '
          'lib/core/decks/language_summary.dart (and update this golden)',
    );
  });
}
