import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/course_download.dart';
import '../../app/routes.dart';
import '../../app/situations.dart';
import '../../core/models/situation.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/hint.dart';
import '../../ui/widgets/incoming.dart';
import '../../ui/widgets/snack.dart';
import '../../ui/widgets/whole_words.dart';
import '../downloads/course_download_note.dart';
import '../situations/fitted_label.dart';
import '../situations/situation_page.dart';
import '../situations/situation_visuals.dart';
import '../situations/situations_editor.dart';

/// The situation buttons on Today, under the streak (#724): one button
/// for each of the six everyday moments, hailing a cab to the rail station,
/// each in a colour of its own, with how many of its cards the learner has
/// not met yet. A button opens its sheet.
///
/// A course whose situations are not written shows the same buttons dimmed
/// with an "Upcoming" pill and no counts (owner, 2026-10-30: "Other decks
/// show the Situations card blank, with the upcoming pill"). Mockup
/// `docs/mockups/situations.html`, screen 1. With no language learned, or a
/// notation or a sign language shown, they say which languages to add.
class SituationsCard extends StatelessWidget {
  const SituationsCard({super.key});

  /// How many buttons sit in a row.
  static const int perRow = 3;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    return ListenableBuilder(
      // The learner's pick is a setting: the card follows it, and the
      // download of its decks.
      listenable: Listenable.merge(<Listenable?>[
        state.settings,
        state.deckDownloads,
      ]),
      builder: (context, _) => _card(context),
    );
  }

  Widget _card(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final language = state.situationsLanguage;
    final file = language == null ? null : state.situationsOf(language);
    final download = language == null ? null : state.courseDownloadOf(language);
    // Morse code, Braille, the IPA and sign languages have no situations of
    // their own: like no language at all, they need one added (#2500).
    final need = file == null && state.situationsNeedLanguage
        ? _needLanguage(l10n, state)
        : null;
    // Written sheets: those the learner picked, the first six. Unwritten:
    // the six dimmed placeholders.
    final buttons = <_ButtonSpec>[
      if (file != null && language != null)
        for (final sheet in state.cardSituations(language))
          _spec(context, state, language, sheet, sheet.icon, download)
      else
        for (final key in firstSituationIcons)
          _spec(context, state, language, null, key, download, need: need),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.textInset,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: WholeWords(
                    child: Text(
                      l10n.todaySituationsTitle,
                      style: theme.textTheme.sectionTitle,
                    ),
                  ),
                ),
              ),
              // Only once every deck of the course is here.
              if (file != null && download == null) ...<Widget>[
                Icon(
                  Icons.offline_pin_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.situationsOffline,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (file != null && language != null)
                LabelledIconButton(
                  label: l10n.situationsEditLabel,
                  hint: l10n.hintEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => showSituationsEditor(context, language),
                ),
            ],
          ),
        ),
        if (need != null)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSizes.textInset,
            ),
            child: Text(
              need,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            // The width of one button, so that every label is fitted to it.
            final width = (box.maxWidth - 8 * (perRow - 1)) / perRow;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (
                  var start = 0;
                  start < buttons.length;
                  start += perRow
                ) ...<Widget>[
                  if (start > 0) const SizedBox(height: 8),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: <Widget>[
                        for (var i = start; i < start + perRow; i++)
                          Expanded(
                            child: i < buttons.length
                                ? _SituationButton(
                                    spec: buttons[i],
                                    width: width,
                                  )
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  /// "Add Spanish or Telugu to use these", with languages that have
  /// situations.
  String _needLanguage(AppLocalizations l10n, AppState state) {
    final offers = <String>[
      for (final language in state.situationLanguageOffers())
        l10n.languageNameOf(language.code, language.name),
    ];
    return offers.length < 2
        ? l10n.situationsNeedAny
        : l10n.situationsNeedOneOf(offers[0], offers[1]);
  }

  _ButtonSpec _spec(
    BuildContext context,
    AppState state,
    String? language,
    Situation? sheet,
    String key,
    CourseDownload? download, {
    String? need,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final waiting = download == null
        ? null
        : deckToDownloadText(l10n, download);
    if (sheet == null &&
        waiting != null &&
        state.situationsToDownload(language!)) {
      // Its sheets are written, and only not here yet.
      return _ButtonSpec(
        icon: key,
        title: key.situationName(l10n),
        count: null,
        waiting: waiting,
        onTap: () => showAppSnackBar(context, waiting),
      );
    }
    if (sheet == null || language == null) {
      return _ButtonSpec(
        icon: key,
        title: key.situationName(l10n),
        count: null,
        need: need,
        onTap: () => need == null
            ? showIncomingSnackBar(context)
            : showAppSnackBar(context, need),
      );
    }
    // Cards of decks still to download are neither new nor learnt.
    final missing =
        waiting != null &&
        state.sheetCards(language, sheet.cardIds).length < sheet.cardIds.length;
    return _ButtonSpec(
      icon: key,
      title: sheet.titleFor(state.settings.spokenLanguages),
      count: state.newCardsIn(language, sheet),
      waiting: missing ? waiting : null,
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.situation,
        arguments: SituationRequest(language: language, situationId: sheet.id),
      ),
    );
  }
}

/// What one button shows: its icon key, its title, how many cards are new
/// (null while the course has no sheet) and what a tap does.
class _ButtonSpec {
  const _ButtonSpec({
    required this.icon,
    required this.title,
    required this.count,
    required this.onTap,
    this.waiting,
    this.need,
  });

  /// What the button needs before it works, when that is a language.
  final String? need;

  final String icon;
  final String title;
  final int? count;
  final VoidCallback onTap;

  /// What stands for the count while its cards are still to download, all
  /// or some: "Downloading", or "Not downloaded yet".
  final String? waiting;

  bool get live => count != null || waiting != null;
}

class _SituationButton extends StatelessWidget {
  const _SituationButton({required this.spec, required this.width});

  final _ButtonSpec spec;

  /// The button's width, which its label is fitted to.
  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = spec.icon.situationColor(context);
    final count = spec.count;
    final line =
        spec.waiting ??
        (count != null && count > 0 ? l10n.situationNewCount(count) : null);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FittedLabel(text: spec.title, width: width, color: colors.onContainer),
        if (line != null)
          Text(
            line,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              color: colors.onContainer,
            ),
          ),
      ],
    );
    // The label block (and the pill) sits in the middle of the space under
    // the icon, whatever the number of lines.
    final below = spec.live
        ? content
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // The name keeps its contrast on the coloured tile: the icon
              // is what is dimmed.
              content,
              if (spec.need == null) ...const <Widget>[
                SizedBox(height: 6),
                _UpcomingPill(),
              ],
            ],
          );
    final face = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: MediaQuery.textScalerOf(context)
            .scale(situationTileMinHeight),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
        child: Column(
          children: <Widget>[
            Opacity(
              opacity: spec.live ? 1 : kIncomingOpacity,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.onContainer.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(spec.icon.situationIcon, color: colors.onContainer),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(child: Center(child: below)),
          ],
        ),
      ),
    );
    final button = Material(
      color: colors.container,
      borderRadius: BorderRadius.circular(AppRadii.field),
      // hint-ok: shows text
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.field),
        onTap: spec.onTap,
        child: face,
      ),
    );
    return Semantics(
      button: true,
      label: spec.waiting != null
          ? l10n.pathMetaJoin(spec.title, spec.waiting!)
          : spec.live
          ? l10n.situationButtonLabel(spec.title, count ?? 0)
          : spec.need == null
          ? l10n.situationUpcomingLabel(spec.title)
          : spec.title,
      hint: spec.need,
      excludeSemantics: true,
      onTap: spec.onTap,
      child: button,
    );
  }
}

class _UpcomingPill extends StatelessWidget {
  const _UpcomingPill();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Text(
        AppLocalizations.of(context)!.situationUpcoming,
        maxLines: 1,
        style: Theme.of(context).textTheme.badge
            .copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}
