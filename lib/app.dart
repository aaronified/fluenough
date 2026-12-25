import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_log.dart';
import 'app/app_scope.dart';
import 'app/app_state.dart';
import 'app/interface_locale.dart';
import 'app/language_offer.dart';
import 'app/routes.dart';
import 'app/shell_tab.dart';
import 'app/storage_persist.dart';
import 'core/decks/script_fonts.dart';
import 'core/placement/declaration_options.dart' show builtA1;
import 'core/progress/streak.dart' show addDays, dateOnly;
import 'features/decks/decks_page.dart';
import 'features/downloads/deck_update_prompt.dart';
import 'features/fonts/font_check_prompt.dart';
import 'features/whats_new/whats_new_prompt.dart';
import 'features/downloads/download_page.dart';
import 'features/onboarding/languages_step.dart' show languagesStep;
import 'features/onboarding/onboarding_flow.dart';
import 'features/placement/language_picker_page.dart';
import 'features/placement/onboarding_placement.dart';
import 'features/settings/settings_page.dart';
import 'features/splash/splash_gate.dart';
import 'features/splash/splash_progress.dart';
import 'features/stats/stats_page.dart';
import 'features/words/words_page.dart';
import 'features/today/today_page.dart';
import 'l10n/app_localizations.dart';
import 'ui/theme.dart';
import 'ui/western_digits.dart';
import 'ui/widgets/nav_label_style.dart';
import 'ui/widgets/tab_pager.dart';

/// The app: [AppState] at the top, then [MaterialApp] with the interface
/// strings, the light and dark themes and the routes, opening on [AppShell].
///
/// Starts loading the catalog as it is first built, so a test only has to
/// pump it: `FluenoughApp(state: AppState.test())`. Then, for updates
/// (ADR-0017), deletes the download of one that has installed, and checks
/// for a newer one if the learner has switched that on and no check has
/// reached GitHub in the last day.
class FluenoughApp extends StatefulWidget {
  const FluenoughApp({
    super.key,
    required this.state,
    this.frame,
    this.splash = false,
  });

  final AppState state;

  /// Whether to cover the first moments of a cold start with the splash
  /// screen and its loading bar: at least two seconds, and until the review
  /// log, the catalog and Today's first numbers are ready. On for the real
  /// app (`main.dart`, `main_web.dart`); off in tests.
  final bool splash;

  /// Wraps everything under [MaterialApp], inside the text cap: the web
  /// build's phone-shaped frame (`webPhoneFrame`). Null on a phone.
  final TransitionBuilder? frame;

  @override
  State<FluenoughApp> createState() => _FluenoughAppState();
}

class _FluenoughAppState extends State<FluenoughApp>
    with WidgetsBindingObserver {
  /// Logs each screen opened (#162). Made once, as a navigator takes an
  /// observer only once.
  late final List<NavigatorObserver> _observers = <NavigatorObserver>[
    LogNavigatorObserver(widget.state.log),
  ];

  @override
  void initState() {
    super.initState();
    // Before anything is built, so before any date or number is formatted.
    useWesternDigits();
    WidgetsBinding.instance.addObserver(this);
    // The daily reminder is planned once the decks are read, as what is due
    // depends on them (#90).
    widget.state.load().whenComplete(widget.state.reminders.appResumed);
    widget.state.updates.atLaunch();
    // Android 12 and later give the wallpaper colour; nothing elsewhere.
    unawaited(widget.state.wallpaper.refresh());
    // The browser may keep the progress past Safari's 7 days; a no-op off
    // the web, and a refusal is not an error.
    // Then the Storage row of Your data is read again, so Chrome, which may
    // grant it, does not show 'may be cleared' for a moment (#1012).
    unawaited(
      requestPersistentStorage().whenComplete(widget.state.webInstall.load),
    );
    if (widget.splash) _watchStartUp(_splash);
    _watchDay();
  }

  /// Fires as the next day begins, so that a screen left open moves to it
  /// (#2408).
  Timer? _midnight;

  void _watchDay() {
    _midnight?.cancel();
    final now = widget.state.now();
    final next = addDays(dateOnly(now), 1);
    _midnight = Timer(next.difference(now) + const Duration(seconds: 1), () {
      widget.state.checkDay();
      unawaited(widget.state.homeWidget.flush());
      _watchDay();
    });
  }

  /// What the splash waits for: the review log read, the catalog read, and
  /// the first frame that shows it, which is where Today's numbers are first
  /// worked out (the same seams as `StartupMarks`, #857).
  final SplashProgress _splash = SplashProgress();
  bool _disposed = false;

  void _watchStartUp(SplashProgress splash) {
    final state = widget.state;
    // `ready` never throws; either way the wait is over.
    state.progress.ready.whenComplete(() {
      if (!_disposed) splash.complete(SplashStage.history);
    });
    void catalogReady() {
      if (state.status == CatalogStatus.loading) return;
      state.removeListener(catalogReady);
      splash.complete(SplashStage.catalog);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) splash.complete(SplashStage.today);
      });
      // A frame is certain even if nothing on screen listens to the catalog.
      WidgetsBinding.instance.scheduleFrame();
    }

    if (state.status != CatalogStatus.loading) {
      catalogReady();
    } else {
      state.addListener(catalogReady);
      _removeCatalogListener = () => state.removeListener(catalogReady);
    }
  }

  VoidCallback? _removeCatalogListener;

  /// Back was pressed on "What do you want to learn?": the languages known
  /// are asked again, with what was answered (#2431).
  bool _askLanguagesAgain = false;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    _removeCatalogListener?.call();
    _disposed = true;
    _splash.dispose();
    super.dispose();
  }

  /// The reminder is planned again whenever the app opens or is left, so
  /// that it follows what was answered and the phone's clock and time zone
  /// (#90); while the app is open, today's does not fire.
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final reminders = widget.state.reminders;
    switch (lifecycle) {
      case AppLifecycleState.resumed:
        reminders.appResumed();
        // A new day may have begun while the app was away. The timer that
        // waits for it stands still while the phone sleeps.
        widget.state.checkDay();
        _watchDay();
        unawaited(widget.state.homeWidget.flush());
        // Android's installer, if it was open, has been closed (#487).
        widget.state.updates.appResumed();
        // The wallpaper may have changed while the app was away.
        unawaited(widget.state.wallpaper.refresh());
        // A language still waiting for its download is tried again.
        unawaited(widget.state.retryWaiting());
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        reminders.appPaused();
        // The widget is brought up to date as the learner leaves.
        unawaited(widget.state.homeWidget.flush());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// The text cap, then the splash over the app (inside the web frame, so
  /// that it covers the phone and not the page), then the web frame. The app
  /// stays mounted under the splash.
  Widget _builder(BuildContext context, Widget? child) {
    final capped = capTextScale(context, child);
    final covered = widget.splash
        ? SplashGate(progress: _splash, child: capped)
        : capped;
    return widget.frame == null ? covered : widget.frame!(context, covered);
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.state.settings;
    // While the haptics service is on, Flutter's own long-press buzz on a
    // tooltip is off (the service plays its own); otherwise the platform
    // default stays. Read again whenever a setting changes.
    final own = widget.state.haptics.takesOverFeedback;
    // Behind the interface's Roboto and the braille font come the content
    // fonts that are loaded (Latin, Cyrillic, Greek), so that a deck word
    // quoted in an interface string, a reading or an IPA never falls to the
    // phone's own font; the interface itself stays in Roboto.
    ThemeData hapticTheme(ThemeData theme) {
      final contentFonts =
          widget.state.deckDownloads?.fonts.contentFamilies ?? const <String>[];
      var themed = theme;
      if (contentFonts.isNotEmpty) {
        final fallback = <String>[brailleFontFamily, ...contentFonts];
        themed = themed.copyWith(
          textTheme: themed.textTheme.apply(fontFamilyFallback: fallback),
        );
      }
      return own
          ? themed.copyWith(
              tooltipTheme: themed.tooltipTheme.copyWith(enableFeedback: false),
            )
          : themed;
    }

    return AppScope(
      state: widget.state,
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          settings,
          widget.state.wallpaper,
          ?widget.state.deckDownloads?.fonts,
        ]),
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // Null follows the phone, resolved against supportedLocales; so
          // does a stored language this build does not ship.
          locale: shippedLocale(settings.appLocale),
          supportedLocales: AppLocalizations.supportedLocales,
          theme: hapticTheme(
            AppTheme.light(
              seed: settings.seed,
              highContrast: settings.highContrast,
              wallpaper: widget.state.wallpaperInUse,
            ),
          ),
          darkTheme: hapticTheme(
            AppTheme.dark(
              seed: settings.seed,
              highContrast: settings.highContrast,
              pureBlack: settings.pureBlack,
              wallpaper: widget.state.wallpaperInUse,
            ),
          ),
          themeMode: settings.themeMode,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          navigatorObservers: _observers,
          builder: _builder,
          // The first launch: welcome, tour and the languages the learner
          // speaks (#118, #53), then which they want to learn, their first
          // decks downloaded (#210), and placement (#117). Each answer saved
          // rebuilds this on settings. An install from before #117 is asked
          // the second once.
          home: settings.spokenLanguages.isEmpty
              ? const OnboardingFlow()
              : !settings.learningChosen
              ? _askLanguagesAgain
                    ? OnboardingFlow(
                        startAt: languagesStep.id,
                        resumes: true,
                        onSaved: () =>
                            setState(() => _askLanguagesAgain = false),
                      )
                    : LanguagePickerPage(
                        firstRun: true,
                        onBack: () => setState(() => _askLanguagesAgain = true),
                      )
              : const _Home(),
        ),
      ),
    );
  }
}

/// Caps the phone's text size at [AppSizes.maxTextScale] for everything
/// under [MaterialApp]: every screen, sheet, dialog and the tab bar (#505).
/// [MaterialApp.builder] for the app, and for the tests' harness.
///
/// Also tells the haptics whether a screen reader is on, which already
/// vibrates for a touch (Plan-Haptics).
Widget capTextScale(BuildContext context, Widget? child) {
  AppScope.maybeRead(context)
      ?.haptics
      .screenReader = MediaQuery.accessibleNavigationOf(
    context,
  );
  return MediaQuery.withClampedTextScaling(
    maxScaleFactor: AppSizes.maxTextScale,
    child: child ?? const SizedBox.shrink(),
  );
}

/// The app once the first launch is done: [AppShell], or, while a language
/// the learner learns has none of its first decks on the phone, the page
/// that downloads them (#210), as after updating from a version that
/// bundled its decks. Decided once the catalog is read, so that it never
/// shows for a moment at launch.
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[
        state.settings,
        state.deckDownloads,
      ]),
      builder: (context, _) {
        final missing = state.missingLanguages;
        if (missing.isNotEmpty) {
          return DownloadPage(
            key: ValueKey<String>(missing.join()),
            languages: missing,
          );
        }
        // The languages chosen to Learn on the first launch are each offered
        // Find my level in turn before the app (owner, 2026-11-02): one still
        // learned, with a level to find. Its first decks are waited for; the
        // catalogue takes a moment more to read them, and the offer waits for
        // that too (#2425). Any other is dropped from the saved list, so that
        // a language that cannot be offered never holds the app back.
        final loading = state.status == CatalogStatus.loading;
        final downloads = state.deckDownloads;
        final spoken = state.settings.spokenLanguages;
        final saved = state.settings.placementOffers;
        final offers = <String>[];
        final waiting = <String>[];
        for (final code in saved) {
          if (loading) {
            offers.add(code);
            continue;
          }
          final listed = downloads?.index?.language(code);
          final known = state.languages.any((l) => l.code == code);
          if (!state.learningCodes.contains(code) ||
              (listed?.appTooOld ?? false) ||
              // Neither on the phone nor on its way to it.
              (!known &&
                  (downloads == null ||
                      (downloads.index != null && listed == null))) ||
              ((known || listed != null) &&
                  state.builtLevelOf(code) < builtA1)) {
            continue;
          }
          offers.add(code);
          if (downloads != null && !downloads.isReady(code, spoken)) {
            waiting.add(code);
          }
        }
        if (offers.length != saved.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            state.settings.placementOffers = <String>[
              for (final code in state.settings.placementOffers)
                if (offers.contains(code)) code,
            ];
          });
        }
        void drop(String code) {
          state.settings.placementOffers = <String>[
            for (final offered in state.settings.placementOffers)
              if (offered != code) offered,
          ];
        }

        if (waiting.isNotEmpty) {
          return DownloadPage(
            key: ValueKey<String>('offer-${waiting.join()}'),
            languages: waiting,
            onFailed: drop,
          );
        }
        return offers.isEmpty
            ? const AppShell()
            : OnboardingPlacementOffer(
                key: const ValueKey<String>('onboarding-placement'),
                languages: offers,
              );
      },
    );
  }
}

/// The five tabs and the navigation bar under them: Today, Decks, Words,
/// Progress, Settings.
///
/// Which tab shows is `AppState.shellTab`, so a page pushed over the shell
/// can switch it (`AppNavigator.selectTab`). Every tab stays built while
/// another shows, keeping its scroll position. Back on any tab but Today
/// returns to Today. Settings carries a dot while a newer version is out.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tab = AppScope.read(context).shellTab;
    return ValueListenableBuilder<ShellTab>(
      valueListenable: tab,
      builder: (context, current, _) => PopScope(
        canPop: current == ShellTab.today,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) tab.value = ShellTab.today;
        },
        // Asks whether to download a deck update the daily check found.
        child: DeckUpdatePrompt(
          child: FontCheckPrompt(
            // Shows what changed, once, on the first launch after an update
            // (#944).
            child: WhatsNewPrompt(
              child: Scaffold(
                body: TabPager(
                  tab: tab,
                  moving: AppScope.read(context).shellTabMoving,
                  children: const <Widget>[
                    TodayPage(),
                    DecksPage(),
                    WordsPage(),
                    StatsPage(),
                    SettingsPage(),
                  ],
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: current.index,
                  labelTextStyle: navLabelStyle(context, <String>[
                    l10n.navToday,
                    l10n.navDecks,
                    l10n.navWords,
                    l10n.navProgress,
                    l10n.navSettings,
                  ]),
                  onDestinationSelected: (i) {
                    final changed = tab.value.index != i;
                    tab.value = ShellTab.values[i];
                    if (changed) AppScope.read(context).haptics.select();
                  },
                  destinations: <Widget>[
                    _ShellDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: l10n.navToday,
                    ),
                    _ShellDestination(
                      icon: const Icon(Icons.layers_outlined),
                      selectedIcon: const Icon(Icons.layers),
                      label: l10n.navDecks,
                    ),
                    _ShellDestination(
                      icon: const Icon(Icons.book_outlined),
                      selectedIcon: const Icon(Icons.book),
                      label: l10n.navWords,
                    ),
                    _ShellDestination(
                      icon: const Icon(Icons.insert_chart_outlined),
                      selectedIcon: const Icon(Icons.insert_chart),
                      label: l10n.navProgress,
                    ),
                    _ShellDestination(
                      icon: const _SettingsIcon(Icons.settings_outlined),
                      selectedIcon: const _SettingsIcon(Icons.settings),
                      label: l10n.navSettings,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A tab of the bottom bar whose label keeps to one line: it is set smaller
/// where the word is wider than its fifth of the bar, as Tamil's are at any
/// size and "Progress" at large text (#2458).
class _ShellDestination extends StatelessWidget {
  const _ShellDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final Widget icon;
  final Widget selectedIcon;
  final String label;

  /// The largest text [NavigationDestination] draws its label at.
  static const double _largestLabel = 1.3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = NavigationBarTheme.of(context);
      final style = theme.labelTextStyle;
      // The theme's label style has a colour and no size: the size is the one
      // the label inherits from the bar's Material.
      final inherited = Theme.of(context).textTheme.bodyMedium!;
      var scale = 1.0;
      if (constraints.maxWidth.isFinite) {
        final painter = TextPainter(
          text: TextSpan(
            text: label,
            style: inherited.merge(
              style?.resolve(const <WidgetState>{WidgetState.selected}),
            ),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: _largestLabel),
          maxLines: 1,
        )..layout();
        // A little air, so that neighbours never touch.
        final room = constraints.maxWidth - 6;
        if (painter.width > room && room > 0) scale = room / painter.width;
        painter.dispose();
      }
      return NavigationBarTheme(
        data: theme.copyWith(
          labelTextStyle: scale == 1
              ? style
              : WidgetStateProperty.resolveWith(
                  (states) => inherited
                      .merge(style?.resolve(states))
                      .apply(fontSizeFactor: scale, letterSpacingFactor: scale),
                ),
        ),
        child: NavigationDestination(
          icon: icon,
          selectedIcon: selectedIcon,
          label: label,
        ),
      );
    },
  );
}

/// The Settings tab's [icon], with a dot while a newer version is out
/// (ADR-0017), which a screen reader hears with the tab's name.
class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    return ListenableBuilder(
      listenable: state.settings,
      builder: (context, _) {
        final available = state.updates.updateAvailable;
        return Semantics(
          label: available
              ? AppLocalizations.of(context)!.navSettingsUpdate
              : null,
          child: Badge(isLabelVisible: available, child: Icon(icon)),
        );
      },
    );
  }
}
