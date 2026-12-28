/// After Start: the first lessons of each course come down before the first
/// lesson opens, and one who knows some of the course finds their level
/// first (wiki/Plan-Onboarding.md, section 5; the mockup `onboarding`).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_downloads.dart';
import '../../app/language_offer.dart';
import '../../app/setup.dart';
import '../../core/onboarding/intros.dart';
import '../../core/placement/declaration_options.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/deck_tile.dart';
import '../../ui/widgets/fluenough_mark.dart';
import '../downloads/download_text.dart';
import '../downloads/update_escape.dart';
import '../languages/language_names.dart';
import '../languages/language_views.dart';
import '../placement/find_level_entry.dart';
import '../placement/find_level_flow.dart';

/// How often a download that stopped for want of internet is tried again.
const Duration firstRetryEvery = Duration(seconds: 20);

enum _Phase { downloading, ready, offline, stopped, noSpace }

class FirstDownloadScreen extends StatefulWidget {
  const FirstDownloadScreen({
    super.key,
    required this.setup,
    required this.onStart,
    required this.onChange,
  });

  final SetupAnswers setup;

  /// Opens the app.
  final VoidCallback onStart;

  /// Goes back to the answers.
  final VoidCallback onChange;

  @override
  State<FirstDownloadScreen> createState() => _FirstDownloadScreenState();
}

class _FirstDownloadScreenState extends State<FirstDownloadScreen> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: _retry,
  );
  Timer? _timer;

  /// How many times the learner has asked to try again.
  int _retries = 0;

  /// Whether Find my level is being started.
  bool _leveling = false;

  List<String> get _codes => widget.setup.draft.learn;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    // A setup the app was closed on starts its downloads again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _retry();
    });
    _timer = Timer.periodic(firstRetryEvery, (_) {
      if (mounted && _phase(AppScope.read(context)) == _Phase.offline) {
        _retry();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Starts the download of each course not ready and not under way.
  void _retry() {
    final state = AppScope.read(context);
    final downloads = state.deckDownloads;
    if (downloads == null) return;
    final spoken = state.settings.spokenLanguages;
    for (final code in _codes) {
      if (!downloads.isReady(code, spoken) && !downloads.hasJob(code)) {
        unawaited(state.downloadLanguage(code));
      }
    }
  }

  /// "I already know some {language}": Find my level, and then the lessons.
  Future<void> _findLevel(AppState state, String code, String name) async {
    if (_leveling) return;
    setState(() => _leveling = true);
    try {
      // The files are on the phone before the catalogue has read them, and
      // the test would find no course.
      await state.catalogSettled();
      if (!mounted) return;
      final end = await openFindLevel(
        context,
        state: state,
        code: code,
        name: name,
      );
      if (end == FindLevelEnd.cancelled || !mounted) return;
      // Asked and answered: it is not offered again after the first lesson.
      state.settings.intros = state.settings.intros.ended(
        IntroId.level(code),
        IntroOutcome.done,
      );
      widget.onStart();
    } finally {
      if (mounted) setState(() => _leveling = false);
    }
  }

  _Phase _phase(AppState state) {
    final downloads = state.deckDownloads;
    if (downloads == null) return _Phase.ready;
    final spoken = state.settings.spokenLanguages;
    final failures = <DeckDownloadFailure>[];
    var ready = true;
    for (final code in _codes) {
      if (downloads.isReady(code, spoken)) continue;
      ready = false;
      // With no list of decks, the failure is the list's, not the course's.
      final failure =
          downloads.failureOf(code) ??
          (downloads.index == null ? downloads.indexFailure : null);
      if (failure != null && !downloads.hasJob(code)) failures.add(failure);
    }
    if (ready) return _Phase.ready;
    if (failures.contains(DeckDownloadFailure.storage)) return _Phase.noSpace;
    if (failures.contains(DeckDownloadFailure.offline)) return _Phase.offline;
    return failures.isEmpty ? _Phase.downloading : _Phase.stopped;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[
        state.deckDownloads,
        state.settings,
      ]),
      builder: (context, _) => _build(context, state),
    );
  }

  Widget _build(BuildContext context, AppState state) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final downloads = state.deckDownloads;
    final spoken = state.settings.spokenLanguages;
    final phase = _phase(state);
    final views = <String, LanguageView>{
      for (final view in languageViews(state, widget.setup.all))
        view.code: view,
    };
    var missing = 0;
    for (final code in _codes) {
      final at = downloads?.languageDownload(code, spoken);
      if (at != null) missing += at.totalBytes - at.bytes;
    }
    final (title, sub) = switch (phase) {
      _Phase.downloading => (l10n.firstGetting, l10n.firstGettingSub),
      _Phase.ready => (l10n.firstReady, l10n.firstReadySub),
      _Phase.offline => (l10n.firstOffline, l10n.firstOfflineSub),
      _Phase.stopped => (l10n.firstStopped, l10n.firstStoppedSub),
      _Phase.noSpace => (
        l10n.firstNoSpace,
        l10n.firstNoSpaceSub(formatSize(l10n, missing)),
      ),
    };
    final first = _codes.firstOrNull;
    final firstView = first == null ? null : views[first];
    final name = firstView == null
        ? ''
        : ownTitle(
            l10n,
            firstView.language,
            widget.setup.courseStanding(firstView.language).practised,
          );
    // A course with a level written to its end can be checked.
    final levelled =
        phase == _Phase.ready &&
        first != null &&
        firstView != null &&
        !firstView.language.isNotation &&
        state.builtLevelOf(first) >= builtA1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 32, 24, 16),
            children: <Widget>[
              Center(
                child: ExcludeSemantics(
                  child: Container(
                    width: 96,
                    height: 96,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: switch (phase) {
                      _Phase.downloading => const FluenoughMark(size: 56),
                      _Phase.ready => Icon(
                        Icons.check,
                        size: 48,
                        color: scheme.primary,
                      ),
                      _ => Icon(
                        Icons.cloud_off_outlined,
                        size: 48,
                        color: scheme.onSurfaceVariant,
                      ),
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  sub,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              for (final code in _codes)
                if (views[code] case final view?)
                  _Course(
                    view: view,
                    title: ownTitle(
                      l10n,
                      view.language,
                      widget.setup.courseStanding(view.language).practised,
                    ),
                    at: downloads?.languageDownload(code, spoken),
                  ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FilledButton(
                key: const ValueKey<String>('setup-first-action'),
                style: AppButtonStyles.tall(context),
                onPressed: switch (phase) {
                  _Phase.downloading => null,
                  _Phase.ready =>
                    _leveling
                        ? null
                        : () {
                            state.haptics.confirm();
                            widget.onStart();
                          },
                  _ => () {
                    state.haptics.tap();
                    setState(() => _retries++);
                    _retry();
                  },
                },
                child: Text(switch (phase) {
                  _Phase.downloading => l10n.firstWaiting,
                  _Phase.ready => l10n.setupStartNamed(name),
                  _ => l10n.commonRetry,
                }, textAlign: TextAlign.center),
              ),
              if (levelled)
                TextButton(
                  key: const ValueKey<String>('setup-first-level'),
                  onPressed: _leveling
                      ? null
                      : () {
                          state.haptics.tap();
                          unawaited(
                            _findLevel(state, first, firstView.nameIn(l10n)),
                          );
                        },
                  child: Text(
                    l10n.setupKnowSome(firstView.nameIn(l10n)),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (phase != _Phase.ready)
                TextButton(
                  key: const ValueKey<String>('setup-first-change'),
                  onPressed: widget.onChange,
                  child: Text(l10n.firstChange),
                ),
              // Settings, and its update check, are out of reach from here.
              if (phase != _Phase.ready && phase != _Phase.downloading)
                UpdateEscape(
                  failures: _retries + 1,
                  detail: 'first decks of ${_codes.join(', ')}: ${phase.name}',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One course and how much of it has arrived.
class _Course extends StatelessWidget {
  const _Course({required this.view, required this.title, required this.at});

  final LanguageView view;
  final String title;
  final LanguageDownload? at;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final got = at;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(child: DeckGlyph(glyph: view.glyph, size: 36)),
          const SizedBox(width: 12),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: theme.textTheme.titleMedium),
                  if (got != null) ...<Widget>[
                    Text(
                      l10n.firstSize(
                        formatSize(l10n, got.bytes),
                        formatSize(l10n, got.totalBytes),
                      ),
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: got.totalBytes == 0
                          ? 0
                          : got.bytes / got.totalBytes,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
