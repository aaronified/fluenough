import 'package:fluenough/core/dictionary/form_tags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a form with only error tags shows none', () {
    expect(
      shownFormTags(<String>['error-unrecognized-form', 'error-other']),
      isEmpty,
    );
  });

  test('error tags go and the others stay, in order', () {
    expect(
      shownFormTags(<String>['plural', 'error-unrecognized-form', 'dative']),
      <String>['plural', 'dative'],
    );
  });

  test('a form with no tags has none', () {
    expect(shownFormTags(const <String>[]), isEmpty);
  });
}
