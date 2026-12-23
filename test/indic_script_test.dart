import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/ui/indic_script.dart';

void main() {
  test('Indic text gets no letter spacing and keeps its letters', () {
    for (final text in <String>[
      'नया बैज',
      'নতুন ব্যাজ',
      'નવો બેજ',
      'புதிய பேட்ஜ்',
      'కొత్త బ్యాడ్జ్',
      'उच्चारण (ipa)',
    ]) {
      expect(letterSpacingFor(text, 0.4), 0, reason: text);
      expect(letterSpacingFor(text, -0.5), 0, reason: text);
      expect(capitalsFor(text), text);
    }
  });

  test('other text keeps its spacing and is set in capitals', () {
    expect(letterSpacingFor('New badge', 0.4), 0.4);
    expect(capitalsFor('New badge'), 'NEW BADGE');
    expect(capitalsFor('Значок'), 'ЗНАЧОК');
  });
}
