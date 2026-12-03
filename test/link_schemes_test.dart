// A link that comes from deck data is opened only when it is an https page
// (or the app's own mailto and UPI links), and a picture's licence and
// source links are read only when they are https (APP-CROSS-001).
import 'package:fluenough/app/links.dart';
import 'package:fluenough/core/data/creators.dart';
import 'package:fluenough/core/data/kinds_read.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the links the app opens', () {
    test('are https pages, the report mail and the support payment', () {
      for (final url in <String>[
        'https://creativecommons.org/licenses/by/4.0/',
        'HTTPS://example.org/a',
        'mailto:report@example.org?subject=Hi',
        AppLinks.supportUpi,
        AppLinks.releases,
      ]) {
        expect(isOpenableLink(url), isTrue, reason: url);
      }
    });

    test('are not any other scheme', () {
      for (final url in <String>[
        'javascript:alert(1)',
        'file:///etc/passwd',
        'http://example.org/a',
        'tel:+911234567890',
        'intent://scan/#Intent;scheme=zxing;end',
        'upi-evil://pay',
        'example.org/no-scheme',
        '',
      ]) {
        expect(isOpenableLink(url), isFalse, reason: url);
      }
    });

    test('the launcher refuses one that is not, without the phone', () async {
      const links = LauncherLinks();
      expect(await links.open('javascript:alert(1)'), isFalse);
      expect(await links.open('tel:+911234567890'), isFalse);
    });
  });

  test('a picture link that is not https is left out and named', () {
    final problems = KindsProblems();
    final image = readCultureImage(
      <String, Object?>{
        'file': 'a.webp',
        'licence_url': 'upi://pay?pa=x@y&am=100',
        'source_url': 'https://commons.wikimedia.org/wiki/File:A.png',
      },
      'creators[0].image',
      problems,
    )!;
    expect(image.licenceUrl, isNull);
    expect(image.sourceUrl, 'https://commons.wikimedia.org/wiki/File:A.png');
    expect(problems.lines, hasLength(1));
    expect(problems.lines.single, contains('licence_url'));
    expect(problems.lines.single, contains('not an https link'));
  });
}
