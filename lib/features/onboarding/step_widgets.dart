/// What setup's steps share: the question with its speaker, the muted line, a
/// note, and the wait for the list of courses.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/deck_downloads.dart';
import '../../app/setup.dart';
import '../../core/data/spoken_languages.dart';
import '../../core/models/deck.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/whole_words.dart';
import '../downloads/update_escape.dart';

/// The voice [code] is read aloud in: as the decks name it, else by its code.
LanguageInfo voiceFor(AppState state, List<SpokenLanguage> all, String code) {
  if (state.languageByCode(code) case final named?) return named;
  final spoken = all.where((l) => l.code == code).firstOrNull;
  return LanguageInfo(
    code: code,
    iso639_3: spoken?.iso639_3 ?? code,
    name: spoken?.name ?? code,
    script: spoken?.scripts.firstOrNull ?? 'latin',
  );
}

/// The languages of [setup]'s screens are read in the app's voice.
LanguageInfo appVoice(AppState state, SetupAnswers setup) =>
    voiceFor(state, setup.all, setup.appLanguageCode);

/// Reads [text] aloud in [voice]; nothing on a phone without that voice.
class HearButton extends StatefulWidget {
  const HearButton({super.key, required this.text, required this.voice});

  final String text;
  final LanguageInfo voice;

  @override
  State<HearButton> createState() => _HearButtonState();
}

class _HearButtonState extends State<HearButton> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _check();
  }

  @override
  void didUpdateWidget(HearButton old) {
    super.didUpdateWidget(old);
    if (old.voice.ttsTag != widget.voice.ttsTag) _check();
  }

  void _check() => unawaited(
    AppScope.read(context).checkVoices(<LanguageInfo>[widget.voice]),
  );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.settings.soundOn || !state.hasVoice(widget.voice)) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: AppLocalizations.of(context)!.setupListen,
      icon: const Icon(Icons.volume_up_outlined),
      onPressed: () {
        state.haptics.tap();
        unawaited(state.speak(widget.text, widget.voice));
      },
    );
  }
}

/// A step's question. It scrolls with the answers, and grows at most one and
/// a half times, as Android's own scaling does for large type, so that the
/// first answers stay in view; on a narrow phone with large text it is a
/// smaller title altogether (#2434).
class StepHeading extends StatelessWidget {
  const StepHeading(this.title, {super.key, this.voice, this.leading});

  final String title;

  /// The voice the question is read in, or null for no speaker.
  final LanguageInfo? voice;

  /// Drawn before the question, on the first step.
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tight =
        MediaQuery.sizeOf(context).width < 360 &&
        MediaQuery.textScalerOf(context).scale(1) > 1.2;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (leading case final icon?)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 4, end: 12),
              child: Icon(icon, color: theme.colorScheme.primary),
            ),
          Expanded(
            child: Semantics(
              header: true,
              namesRoute: true,
              child: WholeWords(
                child: Text(
                  title,
                  style: tight
                      ? theme.textTheme.titleLarge
                      : theme.textTheme.headlineSmall,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.5),
                ),
              ),
            ),
          ),
          if (voice case final voice?) HearButton(text: title, voice: voice),
        ],
      ),
    );
  }
}

/// A quieter line under a question or a group.
class StepNote extends StatelessWidget {
  const StepNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 24,
        vertical: 6,
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A line that asks for attention, in the Learn yellow, with [action] under
/// it.
class StepWarning extends StatelessWidget {
  const StepWarning(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = theme.extension<ModeColors>()!.pillLearn;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: tint.container,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                text,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: tint.onContainer,
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// The list of courses on its way, or not to be had, with "Try again".
class ListingWait extends StatefulWidget {
  const ListingWait({super.key, required this.setup});

  final SetupAnswers setup;

  @override
  State<ListingWait> createState() => _ListingWaitState();
}

class _ListingWaitState extends State<ListingWait> {
  /// How many times the learner has asked again.
  int _retries = 0;

  @override
  Widget build(BuildContext context) {
    final setup = widget.setup;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final failure = setup.state.deckDownloads?.indexFailure;
    final failed = failure != null;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          if (failed) ...<Widget>[
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.listFailed,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              failure == DeckDownloadFailure.rateLimited
                  ? l10n.downloadsRateLimited
                  : l10n.listFailedSub,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              key: const ValueKey<String>('setup-list-retry'),
              onPressed: () {
                setState(() => _retries++);
                unawaited(setup.fetchListing());
              },
              child: Text(l10n.commonRetry),
            ),
            const SizedBox(height: 8),
            // Settings, and its update check, are out of reach from here.
            UpdateEscape(failures: _retries + 1, detail: 'list of courses'),
          ] else ...<Widget>[
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(l10n.listGetting, textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
  }
}
