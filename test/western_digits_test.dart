import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluenough/ui/western_digits.dart';
import 'package:intl/intl.dart';

void main() {
  test('Bengali dates and numbers are written with Western digits', () async {
    useWesternDigits();
    final material = await GlobalMaterialLocalizations.delegate.load(
      const Locale('bn'),
    );
    final day = DateTime(2026, 1, 5);
    final written = <String>[
      NumberFormat.decimalPattern('bn').format(1234),
      DateFormat.yMMMd('bn').format(day),
      material.formatDecimal(1234),
      material.formatMediumDate(day),
    ];
    for (final text in written) {
      expect(text, isNot(matches(RegExp('[০-৯]'))), reason: text);
    }
    expect(written.first, '1,234');
    expect(written[1], contains('2026'));
  });
}
