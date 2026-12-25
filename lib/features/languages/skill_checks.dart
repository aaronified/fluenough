/// What learning a skill asks of the phone first: the decks' download, a test
/// of the sound, or whether a script shows. Shared by the language page and
/// the setup's skills sheet.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../core/decks/font_check.dart';
import '../../core/decks/script_fonts.dart';
import '../../core/languages/language_skills.dart';
import '../../core/models/deck.dart' show LanguageInfo;
import '../../l10n/app_localizations.dart';
import '../../ui/script_name.dart';
import '../../ui/widgets/snack.dart';
import '../downloads/download_text.dart';
import '../fonts/font_check_sheet.dart';
import 'language_views.dart';

/// Whether learning [key] tests the sound or the script's font first. A
/// gesture skill has nothing to check, and neither has a notation (the IPA
/// and braille have no voice and no font to try) or a script every phone
/// draws, such as Latin. The sound test means nothing for a constructed
/// language whose decks, on the phone, declare no voice (no `tts` tag), as
/// Toki Pona's, since no voice exists to test or install.
bool skillNeedsCheck(AppState state, LanguageView view, SkillKey key) =>
    !key.kind.isGesture &&
    !view.language.isNotation &&
    (key.kind.isScript
        ? scriptSamples.containsKey(fontScriptFor(view.code, key.script!))
        : view.language.family != 'constructed' ||
              state.hasDeclaredVoice(view.code));

/// Whether [view]'s decks would be downloaded by starting to learn it.
bool needsLanguageDownload(AppState state, LanguageView view) {
  final downloads = state.deckDownloads;
  return downloads != null &&
      !downloads.hasDecks(view.code) &&
      !downloads.isDownloading(view.code);
}

/// Asks before [view]'s decks are downloaded.
Future<bool> confirmLanguageDownload(
  BuildContext context,
  LanguageView view,
) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.languagesDownloadTitle(view.nameIn(l10n))),
      content: Text(
        l10n.languagesDownloadBody(formatSize(l10n, view.course?.size ?? 0)),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.languagesDownloadGo),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Plays a sample in [view]'s voice and asks whether it sounded, saying the
/// result in a toast.
Future<bool> runSoundCheck(
  BuildContext context,
  AppState state,
  LanguageView view,
) async {
  final l10n = AppLocalizations.of(context)!;
  final name = view.nameIn(l10n);
  final voice = state.voiceBlocksOf(view.code).firstOrNull;
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SoundCheckDialog(
      state: state,
      name: name,
      sample: view.language.ownName,
      voice: voice,
    ),
  );
  if (!context.mounted) return false;
  showAppSnackBar(
    context,
    ok == true
        ? l10n.languagesToastSoundOk(name)
        : l10n.languagesToastSoundBad(name),
  );
  return ok == true;
}

/// Looks at whether [script] of [view] shows on the phone, saying the result
/// in a toast.
Future<bool> runScriptCheck(
  BuildContext context,
  AppState state,
  LanguageView view,
  String script,
) async {
  final l10n = AppLocalizations.of(context)!;
  final fonts = state.fontCheck;
  // The font this language draws the script in: Persian's Naskh, say.
  final fontScript = fontScriptFor(view.code, script);
  if (scriptSamples.containsKey(fontScript) &&
      fonts.stateOf(fontScript) == FontCheckState.notChecked) {
    await showFontCheckSheet(context, fontScript);
  }
  if (!context.mounted) return false;
  final language = view.nameIn(l10n);
  final name = l10n.scriptNameOr(script, language);
  final ok =
      !scriptSamples.containsKey(fontScript) ||
      switch (fonts.stateOf(fontScript)) {
        FontCheckState.phoneFont || FontCheckState.downloaded => true,
        _ => false,
      };
  showAppSnackBar(
    context,
    ok
        ? l10n.languagesToastScriptOk(language, name)
        : l10n.languagesToastScriptBad(language, name),
  );
  return ok;
}

/// The sound test: plays a sample in the language's voice, then says whether
/// it played. Pops true when it did, false on Close.
class _SoundCheckDialog extends StatefulWidget {
  const _SoundCheckDialog({
    required this.state,
    required this.name,
    required this.sample,
    required this.voice,
  });

  final AppState state;
  final String name;
  final String sample;
  final LanguageInfo? voice;

  @override
  State<_SoundCheckDialog> createState() => _SoundCheckDialogState();
}

class _SoundCheckDialogState extends State<_SoundCheckDialog> {
  bool _running = true;
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    setState(() => _running = true);
    final voice = widget.voice;
    var ok = true;
    // Decks not on the phone yet: there is no voice to ask, so nothing to
    // fail; the Voices page says what is missing once they are.
    if (voice != null) {
      final error = await widget.state.speak(widget.sample, voice);
      ok = error == null && widget.state.hasVoice(voice);
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _ok = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final title = _running
        ? l10n.languagesCheckSoundTitle
        : _ok
        ? l10n.languagesCheckSoundOk
        : l10n.languagesCheckSoundBad;
    final body = _running
        ? l10n.languagesCheckSoundBody(widget.name)
        : _ok
        ? l10n.languagesCheckSoundOkBody(widget.name)
        : l10n.languagesCheckSoundBadBody(widget.name);
    return AlertDialog(
      icon: Icon(
        _running
            ? Icons.hearing
            : _ok
            ? Icons.check_circle_outline
            : Icons.close,
        color: _running || _ok ? scheme.primary : scheme.error,
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(body),
      actions: <Widget>[
        if (_running)
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          )
        else if (_ok)
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDone),
          )
        else ...<Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonClose),
          ),
          TextButton(onPressed: _run, child: Text(l10n.languagesTestAgain)),
        ],
      ],
    );
  }
}
