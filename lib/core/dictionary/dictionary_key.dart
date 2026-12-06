import '../review/fix_text.dart' show canonicalDecomposition, nfc;

/// The search key of [text]: what a learner's typing is reduced to, and
/// what a pack's index keys are reduced to (wiki Dictionary-Pack-Format,
/// "Search keys"): the combining marks removed when [stripMarks], lower-cased
/// when [lowercase], then NFC. The same three steps as `dictionary_lib.fold`
/// in the tools, so that a key typed here is found in an index built there.
///
/// Compatibility mappings (a ligature, a full-width letter) are not applied:
/// the tools' NFKD does, and no pack headword needs it. Keys are compared by
/// UTF-16 code unit, which is Dart's `String.compareTo`.
String foldKey(
  String text, {
  required bool stripMarks,
  required bool lowercase,
}) {
  var s = text;
  if (stripMarks) {
    final base = StringBuffer();
    for (final rune in s.runes) {
      final parts = canonicalDecomposition(rune);
      if (parts == null) {
        if (!_isMark(rune)) base.writeCharCode(rune);
        continue;
      }
      for (final part in parts) {
        if (!_isMark(part)) base.writeCharCode(part);
      }
    }
    s = base.toString();
  }
  if (lowercase) s = s.toLowerCase();
  return nfc(s);
}

/// Whether [rune] is a combining mark the tools' folding removes: the
/// combining blocks, and the Hebrew and Arabic points.
bool _isMark(int rune) =>
    (rune >= 0x0300 && rune <= 0x036F) ||
    (rune >= 0x0591 && rune <= 0x05BD) ||
    (rune >= 0x064B && rune <= 0x065F) ||
    rune == 0x0670 ||
    (rune >= 0x1AB0 && rune <= 0x1AFF) ||
    (rune >= 0x1DC0 && rune <= 0x1DFF) ||
    (rune >= 0x20D0 && rune <= 0x20FF) ||
    (rune >= 0xFE20 && rune <= 0xFE2F);
