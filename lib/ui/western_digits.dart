import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';

/// Writes dates and numbers with the Western digits, 0 to 9, in Bengali too,
/// as Hindi, Gujarati, Tamil and Telugu already do. intl gives Bengali its
/// own digits by default. Call it before anything is formatted: a format
/// reads these settings as it is made, and Flutter's Material localizations
/// make theirs once and keep them.
void useWesternDigits() {
  const code = 'bn';
  DateFormat.useNativeDigitsByDefaultFor(code, false);
  final symbols = numberFormatSymbols[code];
  if (symbols == null || symbols.ZERO_DIGIT == '0') return;
  numberFormatSymbols[code] = NumberSymbols(
    NAME: symbols.NAME,
    DECIMAL_SEP: symbols.DECIMAL_SEP,
    GROUP_SEP: symbols.GROUP_SEP,
    PERCENT: symbols.PERCENT,
    ZERO_DIGIT: '0',
    PLUS_SIGN: symbols.PLUS_SIGN,
    MINUS_SIGN: symbols.MINUS_SIGN,
    EXP_SYMBOL: symbols.EXP_SYMBOL,
    PERMILL: symbols.PERMILL,
    INFINITY: symbols.INFINITY,
    NAN: symbols.NAN,
    DECIMAL_PATTERN: symbols.DECIMAL_PATTERN,
    SCIENTIFIC_PATTERN: symbols.SCIENTIFIC_PATTERN,
    PERCENT_PATTERN: symbols.PERCENT_PATTERN,
    CURRENCY_PATTERN: symbols.CURRENCY_PATTERN,
    DEF_CURRENCY_CODE: symbols.DEF_CURRENCY_CODE,
  );
}
