/// The first screen: the language the app is in, joined with the welcome
/// (wiki/Plan-Onboarding.md, section 5; the mockup `onboarding`).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_state.dart';
import '../../app/features.dart';
import '../../app/setup.dart';
import '../../core/languages/setup_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../../ui/language_name.dart';
import '../../ui/widgets/whole_words.dart';
import '../settings/backup_section.dart';
import 'onboarding_step.dart';
import 'step_widgets.dart';

final OnboardingStep appLanguageStep = OnboardingStep(
  id: SetupSteps.app,
  content: (context, at) => AppLanguageContent(setup: at.setup, lead: at.lead),
);

/// The phone's language, where the app is written in it: what the first
/// screen picks before anything is tapped.
String? phoneAppLanguage() {
  final phones = WidgetsBinding.instance.platformDispatcher.locales;
  final phone = phones.isEmpty ? null : phones.first.languageCode;
  return AppLocalizations.supportedLocales.any(
        (locale) => locale.languageCode == phone,
      )
      ? phone
      : null;
}

/// A tile for each language the app is written in, the phone's first. A
/// phone language the app lacks is shown first, crossed out. On the first
/// run the welcome comes under them, and the way back in for one who has a
/// backup.
class AppLanguageContent extends StatelessWidget {
  const AppLanguageContent({super.key, required this.setup, this.lead});

  final SetupAnswers setup;
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final phones = WidgetsBinding.instance.platformDispatcher.locales;
    final phone = phones.isEmpty ? null : phones.first.languageCode;
    final offered = <String>[
      for (final locale in AppLocalizations.supportedLocales)
        locale.languageCode,
    ];
    final codes = <String>[
      if (offered.contains(phone)) phone!,
      for (final code in offered)
        if (code != phone) code,
    ];
    final missing = phone != null && !offered.contains(phone) ? phone : null;
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: 16),
      children: <Widget>[
        ?lead,
        StepHeading(l10n.setupAppLanguage, leading: Icons.translate),
        if (missing != null) _NoApp(code: missing, setup: setup),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (final code in codes)
                    SizedBox(
                      width: width,
                      child: _Tile(
                        code: code,
                        selected: setup.draft.app == code,
                        onTap: () {
                          state.haptics.select();
                          setup.chooseApp(code);
                        },
                        setup: setup,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (!setup.redo) _Welcome(setup: setup),
      ],
    );
  }
}

/// What the app is, small, and "I have a backup file".
class _Welcome extends StatefulWidget {
  const _Welcome({required this.setup});

  final SetupAnswers setup;

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  bool _restoring = false;

  Future<void> _restore(AppState state) async {
    if (_restoring) return;
    _restoring = true;
    final setup = widget.setup;
    try {
      // A backup of a learner who has set up ends setup.
      if (await BackupSection.restoreFromFile(context, state) &&
          state.settings.learningChosen) {
        setup.finish();
      }
    } finally {
      _restoring = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.cloud_off_outlined, size: 20, color: muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.onboardingWelcomeNote,
                  style: theme.textTheme.bodyMedium!.copyWith(color: muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: l10n.appTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const TextSpan(text: ' · '),
                TextSpan(text: l10n.onboardingWelcomeTagline),
              ],
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          if (state.features.isAvailable(Feature.localRestore))
            TextButton(
              key: const ValueKey<String>('setup-backup'),
              onPressed: () {
                state.haptics.tap();
                unawaited(_restore(state));
              },
              child: Text(l10n.setupHaveBackup, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

/// The phone's language, which the app is not written in.
class _NoApp extends StatelessWidget {
  const _NoApp({required this.code, required this.setup});

  final String code;
  final SetupAnswers setup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = setup.language(code);
    final own = language == null || language.ownName.isEmpty
        ? code
        : language.ownName;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
      child: Semantics(
        label: l10n.setupNoApp(
          l10n.languageNameOf(code, language?.name ?? code),
        ),
        excludeSemantics: true,
        child: Container(
          key: const ValueKey<String>('setup-no-app'),
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.block, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  own,
                  style: theme.textTheme.titleMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One language in its own name, with its own speaker.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.code,
    required this.selected,
    required this.onTap,
    required this.setup,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;
  final SetupAnswers setup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final name = lookupAppLocalizations(Locale(code)).localeOwnName;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.card),
      side: selected
          ? BorderSide(color: scheme.primary, width: 2)
          : BorderSide(color: scheme.outlineVariant),
    );
    return Column(
      children: <Widget>[
        Semantics(
          container: true,
          inMutuallyExclusiveGroup: true,
          checked: selected,
          child: Material(
            color: selected
                ? scheme.secondaryContainer
                : scheme.surfaceContainerLow,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            // hint-ok: shows text
            child: InkWell(
              key: ValueKey<String>('setup-app-$code'),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 104,
                  minWidth: double.infinity,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: WholeWords(
                      child: Text(
                        name,
                        locale: Locale(code),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge!.copyWith(
                          color: selected ? scheme.onSecondaryContainer : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        HearButton(text: name, voice: voiceFor(state, setup.all, code)),
      ],
    );
  }
}
