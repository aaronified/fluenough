import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../core/onboarding/intros.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/language_name.dart';
import '../../ui/theme.dart';
import 'find_level_entry.dart';
import 'find_level_flow.dart' show FindLevelEnd;

/// "Find my level" for each language the learner chose to Learn on the first
/// launch, in turn, before the app opens (owner, 2026-11-02: "It should be
/// offered, and skippable to start at the beginning"). It opens the same check
/// as the Languages page does (#2416).
///
/// **Start at the beginning** places nothing and goes on to the next language,
/// or the app. A check that is finished does the same with its result saved.
/// One left part-way comes back here: it is paused, and Find my level offers
/// to carry it on. A language leaves [SettingsNotifier.placementOffers] as the
/// learner goes on from it, so leaving the app between two does not offer the
/// first again. When the last has gone, `lib/app.dart` swaps this for the app.
class OnboardingPlacementOffer extends StatefulWidget {
  const OnboardingPlacementOffer({super.key, required this.languages});

  /// The language codes to offer, in the order the learner set them: the
  /// first is asked about now.
  final List<String> languages;

  @override
  State<OnboardingPlacementOffer> createState() =>
      _OnboardingPlacementOfferState();
}

class _OnboardingPlacementOfferState extends State<OnboardingPlacementOffer> {
  bool _busy = false;

  void _goOn(AppState state, String code) {
    state.settings.placementOffers = <String>[
      for (final offered in state.settings.placementOffers)
        if (offered != code) offered,
    ];
  }

  Future<void> _find(AppState state, String code, String name) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final end = await openFindLevel(
        context,
        state: state,
        code: code,
        name: name,
      );
      if (end != FindLevelEnd.cancelled) _goOn(state, code);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Start at the beginning: nothing is placed, and the level test waits on
  /// Today's card.
  void _start(AppState state, String code) {
    state.settings.intros = state.settings.intros.noted(
      IntroId.levelCard(code),
    );
    _goOn(state, code);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final code = widget.languages.firstOrNull;
    if (code == null) return const SizedBox.shrink();
    // Its first decks may be on the phone with the catalogue still reading
    // them: nothing can be checked until it has.
    final ready =
        state.status != CatalogStatus.loading &&
        state.languages.any((l) => l.code == code);
    final l10n = AppLocalizations.of(context)!;
    final name = l10n.languageNameOf(
      code,
      state.summaryOf(code)?.info.name ?? code,
    );
    return LevelOffer(
      name: name,
      onFind: _busy || !ready ? null : () => _find(state, code, name),
      onStart: _busy ? null : () => _start(state, code),
    );
  }
}

/// "Do you already know some Spanish?", for a course about to be started
/// (wiki/Plan-Onboarding.md): "Find my level", or "Start at the beginning". A
/// null callback disables its button.
class LevelOffer extends StatelessWidget {
  const LevelOffer({
    super.key,
    required this.name,
    required this.onFind,
    required this.onStart,
  });

  /// The language's name in the app.
  final String name;
  final VoidCallback? onFind;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.gutter),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.flag_outlined,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.offerLevelTitle(name),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.offerLevelBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  FilledButton(
                    key: const ValueKey<String>('offer-find-level'),
                    style: AppButtonStyles.tall(context),
                    onPressed: onFind,
                    child: Text(l10n.languagesFindLevel),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const ValueKey<String>('offer-start-beginning'),
                    style: AppButtonStyles.tall(context),
                    onPressed: onStart,
                    child: Text(l10n.placementStartAtBeginning),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
