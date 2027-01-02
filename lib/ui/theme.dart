import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/settings.dart';
import '../core/decks/script_fonts.dart';
import '../app/skill.dart';
import 'widgets/whole_words.dart';

/// The family all interface text is drawn in: Roboto, bundled in `pubspec.yaml`
/// so that no phone can answer the request for it with another font.
const String interfaceFontFamily = 'Roboto';

/// The app's Material 3 themes, built from the learner's colour seed, or from
/// the phone's wallpaper colour on Android 12 and later when they ask.
///
/// The design's "Forest" is the M3 tonal-spot scheme from seed `#3F6C51`, so
/// the schemes are generated with [ColorScheme.fromSeed] and never copied from
/// the design's hex tables. High contrast is the same scheme at M3's highest
/// contrast level, with [ModeColors.lightHigh] or [ModeColors.darkHigh].
/// Pure black makes the dark theme's background black, for OLED screens;
/// cards, bars and sheets keep their tones, so they still stand out.
/// Component shapes and sizes follow the design: 56 px stadium buttons, 12 px
/// chips, 16 px SnackBars, an 80 px navigation bar.
abstract final class AppTheme {
  // A theme is worked out once for what it reads (#854): a settings change
  // that is not the colour, the contrast or pure black, hands MaterialApp the
  // identical object, so nothing under it restyles. The colour is the ARGB
  // the scheme is made from: a seed's, or the wallpaper's.
  static final Map<(int, bool), ThemeData> _lights = <(int, bool), ThemeData>{};
  static final Map<(int, bool, bool), ThemeData> _darks =
      <(int, bool, bool), ThemeData>{};

  /// The light theme. [wallpaper], when the learner has Wallpaper colours on
  /// and the phone gives one (Android 12 and later), is the colour the scheme
  /// is made from instead of [seed]; high contrast still applies.
  static ThemeData light({
    ThemeSeed seed = ThemeSeed.forest,
    bool highContrast = false,
    Color? wallpaper,
  }) {
    final source = _source(seed, wallpaper);
    return _lights.putIfAbsent(
      (source, highContrast),
      () => fromScheme(
        _scheme(source, Brightness.light, highContrast),
        modes: highContrast ? ModeColors.lightHigh : ModeColors.light,
      ),
    );
  }

  /// The dark theme; pure black goes on top of the scheme, wallpaper colours
  /// or not.
  static ThemeData dark({
    ThemeSeed seed = ThemeSeed.forest,
    bool highContrast = false,
    bool pureBlack = false,
    Color? wallpaper,
  }) {
    final source = _source(seed, wallpaper);
    return _darks.putIfAbsent((
      source,
      highContrast,
      pureBlack,
    ), () => _dark(source, highContrast, pureBlack));
  }

  static int _source(ThemeSeed seed, Color? wallpaper) =>
      // Opaque, whatever the phone says: the scheme is made from a hue.
      wallpaper == null ? seed.argb : 0xFF000000 | (wallpaper.toARGB32());

  static ThemeData _dark(int source, bool highContrast, bool pureBlack) {
    final scheme = _scheme(source, Brightness.dark, highContrast);
    return fromScheme(
      pureBlack
          ? scheme.copyWith(
              surface: Colors.black,
              surfaceDim: Colors.black,
              surfaceContainerLowest: Colors.black,
            )
          : scheme,
      modes: highContrast ? ModeColors.darkHigh : ModeColors.dark,
    );
  }

  static ColorScheme _scheme(int source, Brightness b, bool high) =>
      ColorScheme.fromSeed(
        seedColor: Color(source),
        brightness: b,
        contrastLevel: high ? 1.0 : 0.0,
      );

  /// A theme for [scheme], with the design's component shapes.
  static ThemeData fromScheme(ColorScheme scheme, {required ModeColors modes}) {
    // The braille font is the fallback of all text: a braille cell in a note
    // or a deck's prose is drawn with its shadow dots too (#835).
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: interfaceFontFamily,
      fontFamilyFallback: const <String>[brailleFontFamily],
    );
    // `base.textTheme` has colours and weights and no sizes or line heights:
    // `Theme.of` adds those to a theme's text theme, never to a component's
    // style, which is used as it stands and would be drawn at Flutter's own
    // 14. So the component styles below are made from [text], which has the
    // type scale's sizes, and the text theme itself is left for `Theme.of` to
    // size (`test/theme_text_sizes_test.dart`).
    final unsized = _textTheme(base.textTheme);
    final text = base.typography.englishLike.merge(unsized);
    const stadium = StadiumBorder();

    return base.copyWith(
      textTheme: unsized,
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[modes],
      appBarTheme: AppBarTheme(
        toolbarHeight: 64,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge!.copyWith(color: scheme.onSurface),
        titleSpacing: 4,
      ),
      // The hint of a long press on a control without text (#913): one
      // compact line of small text, never a wrapped sentence.
      tooltipTheme: TooltipThemeData(
        triggerMode: TooltipTriggerMode.longPress,
        constraints: const BoxConstraints(minHeight: 24, maxWidth: 220),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        margin: const EdgeInsets.all(4),
        waitDuration: const Duration(milliseconds: 500),
        showDuration: const Duration(milliseconds: 1500),
        preferBelow: false,
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        textStyle: text.labelMedium!.copyWith(color: scheme.onInverseSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        // 14/20 semibold, the size the bar has always been drawn at and the
        // owner keeps (2027-01-02), not M3's 12/16.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.bodyMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          foregroundBuilder: _wholeWordsCentred,
          minimumSize: const WidgetStatePropertyAll(
            Size(64, AppSizes.primaryButton),
          ),
          // The vertical part is for a label that wraps: two lines are as
          // tall as the button, and keep clear of its edge. It changes
          // nothing for a label of one line.
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: 24, vertical: 8),
          ),
          shape: const WidgetStatePropertyAll(stadium),
          textStyle: WidgetStatePropertyAll(
            text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundBuilder: _wholeWordsCentred,
          minimumSize: const WidgetStatePropertyAll(
            Size(64, AppSizes.primaryButton),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 8),
          ),
          shape: const WidgetStatePropertyAll(stadium),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? scheme.onSurface.withValues(alpha: 0.12)
                  : scheme.outline,
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            text.titleMedium!.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundBuilder: _wholeWords,
          minimumSize: const WidgetStatePropertyAll(
            Size(48, AppSizes.compactButton),
          ),
          shape: const WidgetStatePropertyAll(stadium),
          textStyle: WidgetStatePropertyAll(
            text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(
        style: ButtonStyle(shape: WidgetStatePropertyAll(stadium)),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.square(AppSizes.iconButton)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        // A chosen chip's label is the colour made for its fill: the text
        // theme's own is dark on dark in high contrast (#2468).
        labelStyle: text.labelLarge!.copyWith(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: 0.38)
                : states.contains(WidgetState.selected)
                ? scheme.onSecondaryContainer
                : scheme.onSurface,
          ),
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(color: scheme.secondaryContainer)
              : BorderSide(color: scheme.outline),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium!.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        // Symmetric, so the start and end insets are the same in either direction.
        insetPadding: const EdgeInsets.symmetric(horizontal: 16)
            .copyWith(bottom: 16),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: AppCards.shape(scheme),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        // The page's colour, and in pure black a card's, so that the sheet
        // still stands out from the black under it.
        backgroundColor: scheme.surface == Colors.black
            ? scheme.surfaceContainerLow
            : scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.dialog),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        titleTextStyle: text.titleMedium!.copyWith(color: scheme.onSurface),
        subtitleTextStyle: text.bodyMedium!.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }

  /// A button's label wraps between words, and is drawn smaller where one word
  /// is wider than the button: it never breaks inside a word (#2461).
  static Widget _wholeWords(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => child == null ? const SizedBox.shrink() : WholeWords(child: child);

  /// The same for a filled or an outlined button, whose label is centred:
  /// one that wraps has each line centred in the button, where a text's own
  /// lines start at its edge. A text button keeps that, because the inline
  /// ones start at the edge of the text they belong to.
  static Widget _wholeWordsCentred(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => child == null
      ? const SizedBox.shrink()
      : WholeWords(
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            child: child,
          ),
        );

  /// M3's type scale with the design's heavier weights: headings at 600
  /// where M3 has 400, labels at 600 where M3 has 500.
  static TextTheme _textTheme(TextTheme t) {
    TextStyle w(TextStyle? s, FontWeight weight) =>
        s!.copyWith(fontWeight: weight);
    return t.copyWith(
      displaySmall: w(t.displaySmall, FontWeight.w600),
      headlineLarge: w(t.headlineLarge, FontWeight.w600),
      headlineMedium: w(t.headlineMedium, FontWeight.w600),
      headlineSmall: w(t.headlineSmall, FontWeight.w600),
      titleLarge: w(t.titleLarge, FontWeight.w600),
      titleMedium: w(t.titleMedium, FontWeight.w600),
      titleSmall: w(t.titleSmall, FontWeight.w600),
      labelLarge: w(t.labelLarge, FontWeight.w600),
      labelMedium: w(t.labelMedium, FontWeight.w600),
      labelSmall: w(t.labelSmall, FontWeight.w600),
    );
  }
}

/// The design's own text styles, beyond M3's scale. Read them as
/// `Theme.of(context).textTheme.hero` and so on; they take their colour from
/// the surrounding [DefaultTextStyle] like the rest of the text theme.
///
/// The rest of the design's type maps straight onto M3's scale:
///
/// | Design | Use |
/// | --- | --- |
/// | 36/44, "Who's practising?" | `displaySmall` |
/// | 32/40, a tab's title | `headlineLarge` |
/// | 28/36, a deck's name, "Hi, Aro" | `headlineMedium` |
/// | 24/32, Today's greeting | `headlineSmall` |
/// | 22/28, a back-button page's title | `titleLarge` |
/// | 16/24 semibold, a row's title | `titleMedium` |
/// | 16/24, body copy | `bodyLarge` |
/// | 14/20, secondary lines | `bodyMedium` |
/// | 12/16, a tooltip, a badge | `labelMedium` |
///
/// The navigation bar's labels are 14/20 semibold: `bodyMedium`'s size.
extension AppTextStyles on TextTheme {
  /// 72/72, extra bold, tight: the number of words due on Today.
  TextStyle get hero => displayLarge!.copyWith(
    fontSize: 72,
    height: 1,
    fontWeight: FontWeight.w800,
    letterSpacing: -2,
  );

  /// 18/24 semibold: "Your decks", the streak line, a summary card's title.
  TextStyle get sectionTitle => titleMedium!.copyWith(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
  );

  /// The meaning a question asks by, in the size of a [word] (`displaySmall`
  /// unless given) and smaller for a phrase and a sentence, so that the
  /// answers under it stay on the screen (#2453).
  TextStyle promptOf(String text, {TextStyle? word}) {
    final length = text.characters.length;
    final base = word ?? displaySmall!;
    final most = length > 32
        ? titleLarge!
        : length > 16
        ? headlineSmall!
        : base;
    return (most.fontSize! < base.fontSize! ? most : base).copyWith(
      fontWeight: FontWeight.w600,
    );
  }

  /// 28/34 bold: the number on a stat tile.
  TextStyle get statValue => headlineMedium!.copyWith(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
  );

  /// 12/16 bold: badges such as "Feature incoming" and "9 due".
  TextStyle get badge =>
      labelMedium!.copyWith(fontWeight: FontWeight.w700, height: 16 / 12);

  /// 14/20 bold: the heading of a settings group, drawn in `primary`.
  TextStyle get groupLabel => labelLarge!.copyWith(fontWeight: FontWeight.w700);
}

/// Sizes the design uses again and again.
abstract final class AppSizes {
  /// The largest text the app draws, whatever the phone's setting: Android
  /// goes to 2x, the app stops at 1.4x, on every screen alike (owner,
  /// 2026-10-13, #505).
  static const double maxTextScale = 1.4;

  /// A primary button: "Review all due", "Create profile".
  static const double primaryButton = 56;

  /// The main action of a screen: "Start review", "Show answer", "Continue".
  static const double tallButton = 64;

  /// The action that closes a screen: the summary's "Done".
  static const double closingButton = 60;

  /// A second action under a closing one: the summary's "Another lesson".
  static const double secondaryButton = 52;

  /// A small button inside a row: "Set up", "Test", "Switch".
  static const double compactButton = 40;

  /// Icon buttons, and the minimum touch target.
  static const double iconButton = 48;

  /// Side padding of a screen's content.
  static const double gutter = 16;

  /// Extra side inset of text that sits bare on the page, with no card
  /// around it: intros, footnotes, headings. The text starts at
  /// `gutter + textInset` (24), in line with the text inside a card.
  static const double textInset = 8;
}

/// The app's corner radii: one scale (4, 8, 12, 16, 24, 32, 40, plus a
/// stadium for anything whose radius follows its size), and one token for
/// each role. A widget takes the token of its role; it never writes a number
/// (`test/corner_radii_test.dart` fails if one does).
///
/// Nested shapes are concentric: an inner corner is the outer radius minus the
/// gap between the two, so a 24 card with 16 of padding holds an 8 control.
///
/// A radius that follows a size (a progress bar's half thickness, a round
/// button, a glyph tile's `size * 0.32`) is not a token: it is written as that
/// formula on purpose, or as a [StadiumBorder], with a comment that says so.
abstract final class AppRadii {
  /// Thin marks: bars, swatches and legend dots a few pixels across.
  static const double mark = 4;

  /// Small controls, and the inner rows of a group.
  static const double control = 8;

  /// Chips and small inline panels.
  static const double chip = 12;

  /// Text fields, SnackBars, stat tiles, glyph tiles, rows.
  static const double field = 16;

  /// Cards.
  static const double card = 24;

  /// Settings groups (the outer corners of a group of rows).
  static const double group = 24;

  /// Dialogs.
  static const double dialog = 24;

  /// Bottom sheets.
  static const double sheet = 32;

  /// Today's card with no decks, and the preview of the look.
  static const double hero = 32;

  /// The corners of a text field, for a field that sets its own border (a
  /// plain `OutlineInputBorder()` would draw M3's 4 px instead).
  static const BorderRadius fieldRadius = BorderRadius.all(
    Radius.circular(field),
  );

  /// A text field's outline, in the field radius.
  static const OutlineInputBorder fieldBorder = OutlineInputBorder(
    borderRadius: fieldRadius,
  );
}

/// The design's card: `surfaceContainerLow` in a 1 px `outlineVariant`
/// outline, at the card radius (wiki/Design-Language.md). The theme's [Card]
/// is this; these two are for the cards a screen draws by hand.
abstract final class AppCards {
  /// For a `Container` or a `DecoratedBox`. [color] is the card's fill,
  /// where it is not the plain one.
  static BoxDecoration decoration(
    ColorScheme scheme, {
    Color? color,
    double radius = AppRadii.card,
  }) => BoxDecoration(
    color: color ?? scheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: scheme.outlineVariant),
  );

  /// For a `Material`, which takes it in place of `borderRadius`.
  static RoundedRectangleBorder shape(
    ColorScheme scheme, {
    double radius = AppRadii.card,
  }) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
    side: BorderSide(color: scheme.outlineVariant),
  );
}

/// Button styles for the design's other sizes, merged over the theme's:
/// `FilledButton(style: AppButtonStyles.tall(context), …)`. They take their
/// text from the theme's type scale, so they keep its font.
abstract final class AppButtonStyles {
  /// A text button that sits under a column of text: its label starts where
  /// the text above it starts, not 12 px in (the button's own padding).
  ///
  /// Its shape is the chip's corner, not the stadium: a themed button clips
  /// to its shape, and with no padding on the label's side the round end of
  /// a two-line button cut into the first letters.
  static ButtonStyle inline(BuildContext context) => TextButton.styleFrom(
    padding: const EdgeInsetsDirectional.only(end: 12),
    alignment: AlignmentDirectional.centerStart,
    shape: _edgeShape,
  );

  static const OutlinedBorder _edgeShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadii.chip)),
  );

  /// A text button at the end of a heading's line: its label ends where the
  /// column of values below ends.
  static ButtonStyle trailing(BuildContext context) => TextButton.styleFrom(
    padding: const EdgeInsetsDirectional.only(start: 12),
    alignment: AlignmentDirectional.centerEnd,
    shape: _edgeShape,
  );

  /// 64 px, 18 px bold: the main action of a screen. A label that wraps at
  /// large text keeps clear of the button's edges (#2434).
  static ButtonStyle tall(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, AppSizes.tallButton)),
    padding: WidgetStatePropertyAll(
      ButtonStyleButton.scaledPadding(
        const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        MediaQuery.textScalerOf(context).scale(14) / 14,
      ),
    ),
    textStyle: WidgetStatePropertyAll(
      Theme.of(context).textTheme.titleLarge!
          .copyWith(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w700),
    ),
  );

  /// 60 px, 17 px bold: the action that closes a screen, the summary's
  /// "Done".
  static ButtonStyle closing(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, AppSizes.closingButton)),
    textStyle: WidgetStatePropertyAll(
      Theme.of(context).textTheme.titleMedium!
          .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
    ),
  );

  /// 52 px, 15 px semibold: a second action under a closing one, the
  /// summary's "Another lesson".
  static ButtonStyle secondary(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(64, AppSizes.secondaryButton),
    ),
    textStyle: WidgetStatePropertyAll(
      Theme.of(context).textTheme.titleSmall!
          .copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );

  /// 40 px with 14 px side padding: a button inside a row.
  static ButtonStyle compact(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(48, AppSizes.compactButton)),
    padding: const WidgetStatePropertyAll(
      EdgeInsetsDirectional.symmetric(horizontal: 14),
    ),
    textStyle: WidgetStatePropertyAll(rowLabel(context)),
  );

  /// 14 px semibold: the label of a button that shares its row, with text
  /// or with another button, whatever the button's height. The theme's 16 is
  /// for a button that has the row to itself.
  static TextStyle rowLabel(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!
          .copyWith(fontWeight: FontWeight.w600);
}

/// How large to draw a card's target text, from the design: 96 for one or two
/// characters, 64 up to five, 48 beyond, times the learner's card text scale;
/// a phrase is drawn smaller, 36, and a sentence 28, so that the answers under
/// it stay on the screen (#2453).
abstract final class TargetSizes {
  static double forText(String text, {double scale = 1.0}) {
    final graphemes = text.characters.length;
    final base = graphemes <= 2
        ? 96.0
        : graphemes <= 5
        ? 64.0
        : 48.0;
    return forLength(text, base) * scale;
  }

  /// [size], the size [text] would have as a word, or the smaller size of a
  /// phrase or a sentence where [text] is one: a prompt, a reading or a
  /// meaning on a card.
  static double forLength(String text, double size) {
    // A character of a script written without spaces is as wide as two
    // letters, and says as much.
    final length = text.characters.length + _wide.allMatches(text).length;
    if (length > 28) return math.min(size, 28);
    final word = !text.trim().contains(RegExp(r'\s')) && length <= 20;
    return length > 14 && !word ? math.min(size, 36) : size;
  }

  static final RegExp _wide = RegExp(
    '[\u3040-\u30ff\u3400-\u4dbf\u4e00-\u9fff\uac00-\ud7af]',
  );

  /// Line height for left-to-right scripts.
  static const double ltrHeight = 1.25;

  /// Line height for right-to-left scripts. Nastaliq climbs and descends far
  /// more than Latin, so it needs the room.
  static const double rtlHeight = 1.9;
}

/// A mode's container colour and the text colour on it.
@immutable
class ModeColor {
  const ModeColor(this.container, this.onContainer);

  final Color container;
  final Color onContainer;

  static ModeColor lerp(ModeColor a, ModeColor b, double t) => ModeColor(
    Color.lerp(a.container, b.container, t)!,
    Color.lerp(a.onContainer, b.onContainer, t)!,
  );
}

/// A fixed colour per skill, the same whatever the seed (Main.dc.html's
/// MODE_COLORS): tone 90 on tone 10 in light, tone 30 on tone 90 in dark.
///
/// Text contrast is 7:1 or better in both. The containers are close to the
/// surface (1.2:1 light, 2.0:1 dark), which is why a mode is never shown by
/// colour alone: every pill carries an icon and a label.
///
/// High contrast swaps them the way M3's highest contrast level swaps its own
/// containers: tone 30 under white in light, tone 80 under black in dark, from
/// the same hues. Text is then 9:1 or better and every container stands 6:1
/// or more off the surfaces it sits on.
class ModeColors extends ThemeExtension<ModeColors> {
  const ModeColors({
    required this.recognition,
    required this.production,
    required this.listening,
    required this.speaking,
    required this.grammar,
    required this.reading,
    required this.pair,
    required this.gesture,
    required this.pillLeave,
    required this.pillLearn,
    required this.pillKnow,
    required this.pillVerified,
    required this.levelNew,
    required this.levelLittle,
    required this.levelGetBy,
    required this.levelKnow,
  });

  static const ModeColors light = ModeColors(
    recognition: ModeColor(Color(0xFFD6E3FF), Color(0xFF001B3E)),
    production: ModeColor(Color(0xFFFFDCC2), Color(0xFF2E1500)),
    listening: ModeColor(Color(0xFFEADDFF), Color(0xFF21005D)),
    speaking: ModeColor(Color(0xFFBDF0B3), Color(0xFF002203)),
    grammar: ModeColor(Color(0xFFB8F0E4), Color(0xFF00201B)),
    reading: ModeColor(Color(0xFFF6E388), Color(0xFF211B00)),
    pair: ModeColor(Color(0xFFFFD8EC), Color(0xFF3A0028)),
    gesture: ModeColor(Color(0xFFFFDAD6), Color(0xFF410002)),
    pillLeave: ModeColor(Color(0xFFFFDAD6), Color(0xFF93000A)),
    pillLearn: ModeColor(Color(0xFFFFF3C2), Color(0xFF3A2F00)),
    pillKnow: ModeColor(Color(0xFFF2C230), Color(0xFF211B00)),
    pillVerified: ModeColor(Color(0xFF1B5E20), Color(0xFFFFFFFF)),
    levelNew: ModeColor(Color(0xFFFFE27A), Color(0xFF3A2F00)),
    levelLittle: ModeColor(Color(0xFFE2EC7A), Color(0xFF2C3200)),
    levelGetBy: ModeColor(Color(0xFFBCE08A), Color(0xFF173000)),
    levelKnow: ModeColor(Color(0xFF86D28F), Color(0xFF00320E)),
  );

  static const ModeColors dark = ModeColors(
    recognition: ModeColor(Color(0xFF284777), Color(0xFFD6E3FF)),
    production: ModeColor(Color(0xFF6E3900), Color(0xFFFFDCC2)),
    listening: ModeColor(Color(0xFF4F378B), Color(0xFFEADDFF)),
    speaking: ModeColor(Color(0xFF255023), Color(0xFFBDF0B3)),
    grammar: ModeColor(Color(0xFF00504A), Color(0xFFB8F0E4)),
    reading: ModeColor(Color(0xFF524700), Color(0xFFF6E388)),
    pair: ModeColor(Color(0xFF7A2963), Color(0xFFFFD8EC)),
    gesture: ModeColor(Color(0xFF93000A), Color(0xFFFFDAD6)),
    pillLeave: ModeColor(Color(0xFF93000A), Color(0xFFFFDAD6)),
    pillLearn: ModeColor(Color(0xFF4A3F00), Color(0xFFF6E388)),
    pillKnow: ModeColor(Color(0xFFE2C23D), Color(0xFF211B00)),
    pillVerified: ModeColor(Color(0xFF2E7D32), Color(0xFFFFFFFF)),
    levelNew: ModeColor(Color(0xFFE6C84C), Color(0xFF221B00)),
    levelLittle: ModeColor(Color(0xFFC3D15C), Color(0xFF1F2400)),
    levelGetBy: ModeColor(Color(0xFF94C766), Color(0xFF0F2400)),
    levelKnow: ModeColor(Color(0xFF5DBB6C), Color(0xFF00210A)),
  );

  static const ModeColors lightHigh = ModeColors(
    recognition: ModeColor(Color(0xFF284777), Color(0xFFFFFFFF)),
    production: ModeColor(Color(0xFF6E3900), Color(0xFFFFFFFF)),
    listening: ModeColor(Color(0xFF4F378B), Color(0xFFFFFFFF)),
    speaking: ModeColor(Color(0xFF255023), Color(0xFFFFFFFF)),
    grammar: ModeColor(Color(0xFF00504A), Color(0xFFFFFFFF)),
    reading: ModeColor(Color(0xFF524700), Color(0xFFFFFFFF)),
    pair: ModeColor(Color(0xFF772761), Color(0xFFFFFFFF)),
    gesture: ModeColor(Color(0xFF93000A), Color(0xFFFFFFFF)),
    pillLeave: ModeColor(Color(0xFF93000A), Color(0xFFFFFFFF)),
    pillLearn: ModeColor(Color(0xFFFFF3C2), Color(0xFF000000)),
    pillKnow: ModeColor(Color(0xFFFFD54F), Color(0xFF000000)),
    pillVerified: ModeColor(Color(0xFF0B3D0F), Color(0xFFFFFFFF)),
    levelNew: ModeColor(Color(0xFFFFD54F), Color(0xFF000000)),
    levelLittle: ModeColor(Color(0xFFDCE95A), Color(0xFF000000)),
    levelGetBy: ModeColor(Color(0xFFADE071), Color(0xFF000000)),
    levelKnow: ModeColor(Color(0xFF78DA84), Color(0xFF000000)),
  );

  static const ModeColors darkHigh = ModeColors(
    recognition: ModeColor(Color(0xFFAAC7FF), Color(0xFF000000)),
    production: ModeColor(Color(0xFFFFB77D), Color(0xFF000000)),
    listening: ModeColor(Color(0xFFCFBCFF), Color(0xFF000000)),
    speaking: ModeColor(Color(0xFFA2D399), Color(0xFF000000)),
    grammar: ModeColor(Color(0xFF92D2CA), Color(0xFF000000)),
    reading: ModeColor(Color(0xFFD9C76F), Color(0xFF000000)),
    pair: ModeColor(Color(0xFFFFADDF), Color(0xFF000000)),
    gesture: ModeColor(Color(0xFFFFB4AB), Color(0xFF000000)),
    pillLeave: ModeColor(Color(0xFFFFB4AB), Color(0xFF000000)),
    pillLearn: ModeColor(Color(0xFF5C4D00), Color(0xFFFFFFFF)),
    pillKnow: ModeColor(Color(0xFFFFD54F), Color(0xFF000000)),
    pillVerified: ModeColor(Color(0xFF7BC67E), Color(0xFF000000)),
    levelNew: ModeColor(Color(0xFFFFD54F), Color(0xFF000000)),
    levelLittle: ModeColor(Color(0xFFDCE95A), Color(0xFF000000)),
    levelGetBy: ModeColor(Color(0xFFADE071), Color(0xFF000000)),
    levelKnow: ModeColor(Color(0xFF78DA84), Color(0xFF000000)),
  );

  final ModeColor recognition;
  final ModeColor production;
  final ModeColor listening;
  final ModeColor speaking;
  final ModeColor grammar;
  final ModeColor reading;
  final ModeColor pair;

  /// A sign language's one skill, Gestures: red, apart from the others
  /// above, in the same tones.
  final ModeColor gesture;

  /// The skill pills' colour by level, not by skill (owner, 2026-11-01): Leave
  /// red, Learn and Know two yellow tints (pale, then strong), Learnt, the
  /// level verified by placement, dark green. Icon, tick and ring (the text
  /// colour) are 4.5:1 or better on the container in all four sets: light
  /// 7.2 / 11.9 / 10.3 / 7.9, dark 7.2 / 8.1 / 9.8 / 5.1, light high
  /// 9.4 / 18.9 / 14.9 / 12.4, dark high 12.4 / 8.3 / 14.9 / 10.2.
  final ModeColor pillLeave;
  final ModeColor pillLearn;
  final ModeColor pillKnow;
  final ModeColor pillVerified;

  /// A skill's level on the course cards and the sliders, yellow to green
  /// (owner, 2026-12-26): New, A little, I get by, Know it (a language only
  /// known: A little, I get by, Well). Skip is red ([pillLeave]) and "Not
  /// yet" neutral. The text colour is 4.5:1 or better on the fill in all four
  /// sets. High contrast is bright fills under black ink in light and dark
  /// alike, not the mode colours' dark tones, which turn yellow into brown.
  final ModeColor levelNew;
  final ModeColor levelLittle;
  final ModeColor levelGetBy;
  final ModeColor levelKnow;

  /// The colours for [skill].
  ModeColor forSkill(Skill skill) => switch (skill) {
    Skill.recognition => recognition,
    Skill.production => production,
    Skill.listening => listening,
    Skill.speaking => speaking,
    Skill.grammar => grammar,
    Skill.reading => reading,
    Skill.pair => pair,
  };

  /// The theme's mode colours, or the light set if a theme has none.
  static ModeColors of(BuildContext context) =>
      Theme.of(context).extension<ModeColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  ModeColors copyWith({
    ModeColor? recognition,
    ModeColor? production,
    ModeColor? listening,
    ModeColor? speaking,
    ModeColor? grammar,
    ModeColor? reading,
    ModeColor? pair,
    ModeColor? gesture,
    ModeColor? pillLeave,
    ModeColor? pillLearn,
    ModeColor? pillKnow,
    ModeColor? pillVerified,
    ModeColor? levelNew,
    ModeColor? levelLittle,
    ModeColor? levelGetBy,
    ModeColor? levelKnow,
  }) => ModeColors(
    recognition: recognition ?? this.recognition,
    production: production ?? this.production,
    listening: listening ?? this.listening,
    speaking: speaking ?? this.speaking,
    grammar: grammar ?? this.grammar,
    reading: reading ?? this.reading,
    pair: pair ?? this.pair,
    gesture: gesture ?? this.gesture,
    pillLeave: pillLeave ?? this.pillLeave,
    pillLearn: pillLearn ?? this.pillLearn,
    pillKnow: pillKnow ?? this.pillKnow,
    pillVerified: pillVerified ?? this.pillVerified,
    levelNew: levelNew ?? this.levelNew,
    levelLittle: levelLittle ?? this.levelLittle,
    levelGetBy: levelGetBy ?? this.levelGetBy,
    levelKnow: levelKnow ?? this.levelKnow,
  );

  @override
  ModeColors lerp(ModeColors? other, double t) {
    if (other == null) return this;
    return ModeColors(
      recognition: ModeColor.lerp(recognition, other.recognition, t),
      production: ModeColor.lerp(production, other.production, t),
      listening: ModeColor.lerp(listening, other.listening, t),
      speaking: ModeColor.lerp(speaking, other.speaking, t),
      grammar: ModeColor.lerp(grammar, other.grammar, t),
      reading: ModeColor.lerp(reading, other.reading, t),
      pair: ModeColor.lerp(pair, other.pair, t),
      gesture: ModeColor.lerp(gesture, other.gesture, t),
      pillLeave: ModeColor.lerp(pillLeave, other.pillLeave, t),
      pillLearn: ModeColor.lerp(pillLearn, other.pillLearn, t),
      pillKnow: ModeColor.lerp(pillKnow, other.pillKnow, t),
      pillVerified: ModeColor.lerp(pillVerified, other.pillVerified, t),
      levelNew: ModeColor.lerp(levelNew, other.levelNew, t),
      levelLittle: ModeColor.lerp(levelLittle, other.levelLittle, t),
      levelGetBy: ModeColor.lerp(levelGetBy, other.levelGetBy, t),
      levelKnow: ModeColor.lerp(levelKnow, other.levelKnow, t),
    );
  }
}
