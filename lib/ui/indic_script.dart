/// A letter or sign of an Indic script: the blocks from Devanagari to Sinhala
/// (U+0900 to U+0DFF), which hold Bengali, Gurmukhi, Gujarati, Odia, Tamil,
/// Telugu, Kannada and Malayalam between them.
final RegExp _indic = RegExp(r'[\u0900-\u0DFF]');

/// [spacing] between the letters of [text], or none where [text] is in an
/// Indic script: space there breaks the line that joins Devanagari, Bengali
/// and Gujarati letters, and pulls signs away from their consonants.
double letterSpacingFor(String text, double spacing) =>
    _indic.hasMatch(text) ? 0 : spacing;

/// [text] in capitals, as some small headings are set. Indic scripts have no
/// capitals, so a text holding one is left as it is, Latin words and all.
String capitalsFor(String text) =>
    _indic.hasMatch(text) ? text : text.toUpperCase();
