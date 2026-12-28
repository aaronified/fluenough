/// "Say the words too?": asked once, before a lesson of a later day, of one
/// whose speaking is off (wiki/Plan-Onboarding.md, section 8; the mockup
/// `onboarding`).
library;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/browser_words.dart';
import '../../app/routes.dart';
import '../../app/session.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/snack.dart';

/// The offer, then [request]'s lesson in its place. Android back leaves both,
/// and no lesson starts.
class SpeakingOfferPage extends StatefulWidget {
  const SpeakingOfferPage({super.key, required this.request});

  final DrillRequest request;

  @override
  State<SpeakingOfferPage> createState() => _SpeakingOfferPageState();
}

class _SpeakingOfferPageState extends State<SpeakingOfferPage> {
  bool _busy = false;

  void _lesson() =>
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.drill, arguments: widget.request);

  /// "Continue": the phone asks for the microphone, and the lesson follows
  /// whatever it says.
  Future<void> _on() async {
    if (_busy) return;
    setState(() => _busy = true);
    final state = AppScope.read(context);
    state.haptics.confirm();
    final l10n = AppLocalizations.of(context)!;
    final setup = await state.setSpeaking(true);
    if (!mounted) return;
    final why = switch (setup) {
      SpeechSetup.ready => null,
      SpeechSetup.refused => l10n.settingsSpeakingRefused,
      SpeechSetup.noRecogniser => speakingNoRecogniserText(l10n),
    };
    if (why != null) showAppSnackBar(context, why);
    _lesson();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Container(
                          width: 96,
                          height: 96,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.mic_none_outlined,
                            size: 48,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Semantics(
                        header: true,
                        namesRoute: true,
                        child: Text(
                          l10n.speakingOfferTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.speakingOfferBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  FilledButton(
                    key: const ValueKey<String>('speak-yes'),
                    style: AppButtonStyles.tall(context),
                    onPressed: _busy ? null : _on,
                    child: Text(
                      l10n.todayDailyContinue,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  TextButton(
                    key: const ValueKey<String>('speak-no'),
                    onPressed: _busy
                        ? null
                        : () {
                            AppScope.read(context).haptics.tap();
                            _lesson();
                          },
                    child: Text(
                      l10n.todaySkillNotNow,
                      textAlign: TextAlign.center,
                    ),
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
