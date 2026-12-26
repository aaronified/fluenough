import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:fluenough/core/data/spoken_languages.dart';

/// Reading the list of languages (`assets/languages.yaml`) in widget tests.

/// The languages of `assets/languages.yaml`: their scripts and families,
/// which a page reads from the asset bundle, a read a widget test does not
/// wait for. Passed to a page as its `spokenList` where a test needs them at
/// once.
final List<SpokenLanguage> pickerSpokenList = parseSpokenLanguages(
  File('assets/languages.yaml').readAsStringSync(),
);

/// An asset bundle that has `assets/languages.yaml` already in hand, so that
/// a page's read of it ends in the next microtask, whichever tests ran
/// before and however loaded the machine is. A test that pumps the whole app
/// puts it above the app with [withLanguageList]. The bundle caches what it
/// read, and a read that goes to the platform takes real time, which a widget
/// test does not wait for; the page then never got the list, and offered a
/// course's own script only. Anything else is read as ever.
class LanguageListBundle extends AssetBundle {
  final Future<String> _list = Future<String>.value(
    File(spokenLanguagesAsset).readAsStringSync(),
  );

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      key == spokenLanguagesAsset
      ? _list
      : rootBundle.loadString(key, cache: cache);
}

/// [app] with [LanguageListBundle] above it.
Widget withLanguageList(Widget app) =>
    DefaultAssetBundle(bundle: LanguageListBundle(), child: app);

/// Lets a page's read of `assets/languages.yaml` finish, which takes real
/// time, not the test clock's.
Future<void> settleAssets(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pumpAndSettle();
}
