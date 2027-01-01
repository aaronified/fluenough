/// Braille cells as Unicode writes them (ADR-0043): the block U+2800 to
/// U+28FF, where dot n of a cell is bit n − 1 of the code point's offset
/// from U+2800, so that ⠃ (b), dots 1 and 2, is U+2803.
library;

/// The first code point of the braille block, the blank cell.
const int brailleBlank = 0x2800;

/// The cell with [dots], each 1 to 6 (or to 8, for eight-dot braille).
String brailleCell(Iterable<int> dots) {
  var bits = 0;
  for (final dot in dots) {
    if (dot < 1 || dot > 8) {
      throw ArgumentError.value(dot, 'dots', 'a dot is 1 to 8');
    }
    bits |= 1 << (dot - 1);
  }
  return String.fromCharCode(brailleBlank + bits);
}
