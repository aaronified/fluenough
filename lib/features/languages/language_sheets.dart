/// The sheets of the Languages pages (wiki/Plan-Language-Selection.md): the
/// app's language, a course's minutes a day, the deck updates, and a language
/// the learner knows to add.
library;

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_explaining.dart';
import '../../app/interface_locale.dart';
import '../../app/language_skills.dart';
import '../../app/review_courses.dart';
import '../../app/routes.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/decks/deck_index.dart';
import '../../core/languages/language_finder.dart';
import '../../core/onboarding/review_rules.dart';
import '../../core/progress/streak.dart' show dateOnly;
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/app_language_picker.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/grouped_list.dart';
import '../../ui/widgets/snack.dart';
import '../downloads/deck_update_controls.dart';
import '../settings/daily_minutes.dart';
import 'language_names.dart';
import 'language_page.dart';
import 'language_views.dart';

Future<void> _sheet(BuildContext context, Widget sheet) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => sheet,
    );

/// "App language": the phone's, or one the app is written in. Changing it
/// moves no lessons.
Future<void> showAppLanguageSheet(BuildContext context) =>
    _sheet(context, const _AppLanguageSheet());

/// "Minutes a day for [name]", the course in [code].
Future<void> showMinutesSheet(BuildContext context, String code, String name) =>
    _sheet(context, _MinutesSheet(code: code, name: name));

/// "Deck updates": checking, checking by itself, and Your decks. [names]
/// names the languages that have updates.
Future<void> showDeckUpdatesSheet(
  BuildContext context,
  Map<String, String> names,
) => _sheet(context, _DeckUpdatesSheet(names: names));

/// "Add a language you know": picking one opens its page, or, in setup,
/// calls [onPick], with [listed] and [learning] as answered so far.
Future<void> showAddKnownSheet(
  BuildContext context,
  List<SpokenLanguage> all, {
  ValueChanged<LanguageView>? onPick,
  Set<String>? listed,
  Set<String>? learning,
}) => _sheet(
  context,
  _AddKnownSheet(
    all: all,
    page: context,
    onPick: onPick,
    listed: listed,
    learning: learning,
  ),
);

/// A sheet's title with its Close button, then [children], which scroll.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: Semantics(
                      header: true,
                      child: Text(title, style: theme.textTheme.titleLarge),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey<String>('sheet-close'),
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _AppLanguageSheet extends StatelessWidget {
  const _AppLanguageSheet();

  /// Whether some course is explained in [code].
  static bool _explains(AppState state, String code) =>
      code == 'en' ||
      state.explainingCounts().containsKey(code) ||
      (state.deckDownloads?.index?.languages.any(
            (IndexLanguage l) => l.natives.any((n) => n.code == code),
          ) ??
          false);

  /// Makes [code] the app's language, '' the phone's. The usual language
  /// lessons are explained in stays where it was.
  void _choose(BuildContext context, String code) {
    final state = AppScope.read(context);
    final settings = state.settings;
    final before = state.languageUndo();
    final chosen = settings.appLocale;
    final reviewable = reviewableCoursesOf(state);
    if (settings.explainingLanguage.isEmpty && state.learningCodes.isNotEmpty) {
      settings.explainingLanguage = state.usualExplaining;
    }
    settings.appLocale = code.isEmpty ? null : Locale(code);
    // This sheet has no save step, so the reviewing question is not asked
    // here: the card after a lesson asks, on a later day.
    if (gaveFirstCourse(reviewable, reviewableCoursesOf(state))) {
      state.reviewAskHeldOn = dateOnly(state.now());
    }
    final app = state.appLanguageCode;
    // Asked only where a course learned can be explained in it.
    if (state.appLanguageAsk == null) settings.explainingAppAsked = app;
    final said = lookupAppLocalizations(
      interfaceLocale(settings.appLocale, PlatformDispatcher.instance.locales),
    );
    final name = said.localeOwnName;
    showAppSnackBar(
      context,
      state.usualExplaining == app
          ? said.toastAppAndLessons(name)
          : said.toastApp(name),
      actionLabel: said.commonUndo,
      // The card that offers to move the lessons is at the top.
      atBottom: state.appLanguageAsk != null,
      onAction: () {
        settings.appLocale = chosen;
        before();
      },
    );
    state.haptics.select();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final phone = interfaceLocale(null, PlatformDispatcher.instance.locales);
    final chosen = shippedLocale(state.settings.appLocale)?.languageCode ?? '';
    Widget row(String value, String title, String? subtitle) => GroupedTile(
      key: ValueKey<String>('app-language-${value.isEmpty ? 'phone' : value}'),
      title: title,
      subtitle: subtitle,
      onTap: () => _choose(context, value),
      leading: Radio<String>(
        value: value,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: const VisualDensity(
          horizontal: VisualDensity.minimumDensity,
          vertical: VisualDensity.minimumDensity,
        ),
      ),
    );
    return _SheetBody(
      title: l10n.settingsAppLanguage,
      children: <Widget>[
        RadioGroup<String>(
          groupValue: chosen,
          onChanged: (value) {
            if (value != null) _choose(context, value);
          },
          child: GroupedList(
            children: <Widget>[
              row(
                '',
                l10n.explainPhoneLanguage(AppLanguagePicker.ownName(phone)),
                null,
              ),
              for (final locale in AppLocalizations.supportedLocales)
                row(
                  locale.languageCode,
                  AppLanguagePicker.ownName(locale),
                  _explains(state, locale.languageCode)
                      ? null
                      : l10n.explainUnsupported,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MinutesSheet extends StatelessWidget {
  const _MinutesSheet({required this.code, required this.name});

  final String code;
  final String name;

  @override
  Widget build(BuildContext context) => _SheetBody(
    title: AppLocalizations.of(context)!.minutesSheetTitle(name),
    children: <Widget>[DailyMinutes(language: code)],
  );
}

class _DeckUpdatesSheet extends StatelessWidget {
  const _DeckUpdatesSheet({required this.names});

  final Map<String, String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final downloads = state.deckDownloads;
    return _SheetBody(
      title: l10n.deckUpdatesRow,
      children: <Widget>[
        if (downloads != null)
          DeckUpdateControls(downloads: downloads, names: names),
        // Decks the learner added (#475): a page of their own, so the link
        // icon.
        ListenableBuilder(
          listenable: state.settings,
          builder: (context, _) => GroupedList.settings(
            children: <Widget>[
              GroupedTile(
                key: const ValueKey<String>('languages-your-decks'),
                leading: const Icon(Icons.style_outlined),
                title: l10n.settingsRowDecks,
                subtitle: l10n.settingsSumDecks(state.ownDeckCount),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => AppNavigator.openSettingsPage(
                  context,
                  AppRoutes.settingsDecks,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddKnownSheet extends StatefulWidget {
  const _AddKnownSheet({
    required this.all,
    required this.page,
    this.onPick,
    this.listed,
    this.learning,
  });

  final List<SpokenLanguage> all;
  final ValueChanged<LanguageView>? onPick;
  final Set<String>? listed;
  final Set<String>? learning;

  /// The page under the sheet, which the language's page is opened from.
  final BuildContext page;

  @override
  State<_AddKnownSheet> createState() => _AddKnownSheetState();
}

class _AddKnownSheetState extends State<_AddKnownSheet> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The languages [query] finds, as Add a language finds them.
  List<LanguageView> _found(
    AppLocalizations l10n,
    List<LanguageView> views,
    String query,
  ) {
    final byCode = <String, LanguageView>{for (final v in views) v.code: v};
    final found = finderSearch(<FinderEntry>[
      for (final v in views)
        FinderEntry(
          language: v.language,
          shownName: v.nameIn(l10n),
          names: languageNamesEverywhere(v.code, v.name),
        ),
    ], query);
    return <LanguageView>[for (final entry in found) byCode[entry.code]!];
  }

  /// A language to add, by its own name with its other names under it, as
  /// the list it is added to shows it.
  Widget _pickRow(
    AppLocalizations l10n,
    LanguageView view,
    Set<String> listed,
    Set<String> learning,
  ) {
    final own = shippedName(view.code) ?? ownTitle(l10n, view.language);
    final others = otherNames(
      l10n,
      view.language,
      own,
      AppScope.read(context).usualExplaining,
    );
    return GroupedTile(
      key: ValueKey<String>('known-pick-${view.code}'),
      leading: DeckGlyph(glyph: view.glyph, size: 36),
      title: own,
      subtitleLines: <String>[
        if (others.isNotEmpty) others.join(' · '),
        if (learning.contains(view.code)) l10n.languagesFilterLearning,
      ],
      trailing: Icon(listed.contains(view.code) ? Icons.check : Icons.add),
      onTap: () => _pick(view),
    );
  }

  Future<void> _pick(LanguageView view) async {
    Navigator.of(context).pop();
    if (widget.onPick case final pick?) return pick(view);
    await showLanguagePage(widget.page, widget.all, view);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final query = _search.text.trim();
    final views = languageViews(state, widget.all);
    final listed =
        widget.listed ??
        <String>{
          for (final v in views)
            if (state.listsLanguage(v.language)) v.code,
        };
    final learning =
        widget.learning ??
        <String>{
          for (final v in views)
            if (state.skillsOf(v.language).anyLearn) v.code,
        };
    final matching = query.isEmpty
        ? <LanguageView>[
            for (final v in views)
              if (v.language.popular &&
                  !v.language.isNotation &&
                  !listed.contains(v.code))
                v,
          ]
        : _found(l10n, views, query);
    final shown = matching.take(query.isEmpty ? 8 : 20).toList();
    return _SheetBody(
      title: l10n.knownAdd,
      children: <Widget>[
        TextField(
          key: const ValueKey<String>('known-search'),
          controller: _search,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: l10n.languagesAddSearch,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        if (shown.isEmpty)
          Text(
            l10n.languagesAddNoMatch(query),
            style: theme.textTheme.bodyMedium,
          )
        else
          GroupedList(
            children: <Widget>[
              for (final v in shown) _pickRow(l10n, v, listed, learning),
            ],
          ),
      ],
    );
  }
}
