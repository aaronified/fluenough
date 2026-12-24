import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/core/data/spoken_languages.dart';
import 'package:fluenough/features/languages/language_views.dart';
import 'package:fluenough/l10n/app_localizations.dart';

void main() {
  test('a language is named once when the app is in it (#2515)', () {
    const hindustani = LanguageView(
      SpokenLanguage(
        code: 'hi',
        iso639_3: 'hin',
        name: 'Hindustani',
        ownName: 'हिन्दुस्तानी · ہندوستانی',
      ),
      null,
    );
    final hindi = lookupAppLocalizations(const Locale('hi'));
    expect(hindustani.titleIn(hindi), hindustani.nameIn(hindi));

    final english = lookupAppLocalizations(const Locale('en'));
    expect(
      hindustani.titleIn(english),
      'Hindustani · हिन्दुस्तानी · ہندوستانی',
    );
  });
}
