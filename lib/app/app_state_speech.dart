part of 'app_state.dart';

/// A language the learner can choose to learn: from the decks on GitHub's
/// index (#210), or the catalog's where nothing downloads. [taughtFrom] is
/// the name of the language its decks teach from when the learner speaks
/// none of those it is taught from ("Taught from English"); [size] what
/// choosing it downloads, 0 when it is on the phone.
typedef OfferedLanguage = ({
  String code,
  String name,
  String? icon,
  String? taughtFrom,
  int size,
});

/// Where the deck catalog is in loading.
enum CatalogStatus { loading, ready, failed }

/// Whether the phone can speak a language.
enum VoiceStatus {
  /// Not asked yet, or the answer is not back. Treated as no voice, except
  /// in the counts of what is left to do, which expect one (#857).
  checking,
  available,
  missing,
}

/// What came of switching speaking on (#89, ADR-0014).
enum SpeechSetup {
  /// The recogniser is ready.
  ready,

  /// The microphone permission was refused.
  refused,

  /// The microphone is allowed, but the phone has no speech recogniser.
  noRecogniser,
}

/// Whether the phone can recognise speech in a language (#89, ADR-0014).
enum SpeechStatus {
  /// The recogniser has not been readied: speaking has not been switched
  /// on since launch, the microphone was refused, or the phone has no
  /// recogniser. Says nothing of the Settings switch.
  off,

  /// The recogniser has not answered yet.
  checking,

  /// Recognised on the phone, as far as is known: listens ask to stay on
  /// it.
  onDevice,

  /// Recognised only online, which the learner has not allowed.
  onlineOnly,

  /// Recognised only online, and the learner has allowed it.
  online,

  /// Not recognised on this phone, on the device or online.
  missing,
}

/// A deck's numbers, as its row and its detail screen show them.
///
/// [due] is the reviews waiting right now, in every skill the learner has on:
/// what a deck's badge counts.
typedef DeckCounts = ({int due, int learned});

/// The recognisers, their packs and the voices.
extension AppStateSpeech on AppState {
  /// The languages that have an on-device listener to install (Telugu only
  /// for now).
  Set<String> get asrLanguages => _asrPacks.languages;

  /// Where [code]'s on-device listener stands: not installed, downloading,
  /// installed or failed.
  AsrInstallState asrState(String code) => _asrPacks.stateOf(code);

  /// What [code]'s listener downloads, in bytes, once the manifest has
  /// said; null before that or when it could not be fetched.
  int? asrSize(String code) => _asrSizes[code];

  /// Whether the recogniser is ready: null until speaking has been switched
  /// on, false if the microphone was refused or the phone has none.
  bool? get speechReady => _speechReady;

  /// Whether this build has a recogniser at all, asked or not: without one
  /// there is no speaking to offer.
  bool get hasRecogniser => _speech is! NullSpeechEngine;

  /// Whether this build speaks at all: without an engine there is no voice
  /// missing from the phone to tell of.
  bool get hasSpeaker => _tts is! NullTtsEngine;

  /// Asks the recogniser again which languages it knows, and forgets what
  /// listens found, for after installing a language pack. Does nothing
  /// unless speaking has been set up, so it never asks for the microphone.
  Future<void> recheckSpeech() async {
    if (_speechReady != true) return;
    settings.forgetFoundSpeech();
    await startSpeech();
  }

  /// Whether the phone can recognise [language], and where.
  ///
  /// Android 13 and later list only the on-device recogniser's languages,
  /// so one it does not list may still be heard online. A phone that lists
  /// none, because it cannot say, is tried on the device. Either way the
  /// first listen settles it, and is remembered in [settings].
  SpeechStatus speechStatus(LanguageInfo language) {
    if (_speechChecking) return SpeechStatus.checking;
    if (_speechReady != true) return SpeechStatus.off;
    final code = language.code;
    if (settings.speechUnsupported.contains(code)) return SpeechStatus.missing;
    // A browser recognises online only: the learner is asked first.
    final listed =
        _speech is! OnlineOnlySpeech &&
        (_speechLanguages.isEmpty || _speechLanguages.contains(code));
    if (listed && !settings.speechNotOnDevice.contains(code)) {
      return SpeechStatus.onDevice;
    }
    return settings.allowsOnlineSpeech(code)
        ? SpeechStatus.online
        : SpeechStatus.onlineOnly;
  }

  /// The shown language, when it is one the profile learns, speaking is on
  /// for it and the phone can recognise it only online, which the learner
  /// has not allowed: what Today says, and alerts once, so that its speaking
  /// questions are not skipped without a word (#233). Null otherwise,
  /// including in a browser, whose recogniser always listens online and asks
  /// first.
  LanguageInfo? get speechOnlineOnlyShown {
    final code = shownLanguage;
    if (code == null || _speech is OnlineOnlySpeech) return null;
    if (!settings.isEnabled(Skill.speaking) ||
        settings.isOffFor(Skill.speaking, code) ||
        !currentProfile.learns(code)) {
      return null;
    }
    final language = languageByCode(code);
    if (language == null || language.isNotation) return null;
    return speechStatus(language) == SpeechStatus.onlineOnly ? language : null;
  }

  /// Whether a speaking drill in [language] can be graded now.
  bool canHear(LanguageInfo language) =>
      // A private language with no voice has its speaking drills hidden
      // (#1017, task 14).
      !privateNoVoice(language) &&
      switch (speechStatus(language)) {
        SpeechStatus.onDevice || SpeechStatus.online => true,
        _ => false,
      };

  /// Whether a speaking question in [language] can be asked now, or asked
  /// after the learner is asked to allow listening online: a browser's
  /// recogniser, which only ever listens online. Find my level and placement
  /// plan Say on it, and a refused ask leaves Say not tested.
  bool canHearAfterAsking(LanguageInfo language) =>
      canHear(language) ||
      (_speech is OnlineOnlySpeech &&
          speechStatus(language) == SpeechStatus.onlineOnly);

  /// Whether the phone has a voice for [language], by its `ttsTag`.
  ///
  /// A notation has none, and nothing to check: the IPA's examples are said
  /// in their own languages' voices (ADR-0041), and braille is read, not
  /// heard (ADR-0043).
  VoiceStatus voiceStatus(LanguageInfo language) => language.isNotation
      ? VoiceStatus.missing
      : switch (_voices[language.ttsTag]) {
          true => VoiceStatus.available,
          false => VoiceStatus.missing,
          null => VoiceStatus.checking,
        };

  /// The course's other voice that says [language]'s cards while the
  /// deck's own is missing from the phone, or null (#641): another voice
  /// tag of the same course that the phone has, in a script that
  /// [language]'s decks also give each card in (`target_scripts`). The
  /// Perso-Arabic decks are voiced `ur-PK`; with only the Hindi voice,
  /// `hi-IN`, installed, it says each card's Devanagari spelling.
  LanguageInfo? backupVoice(LanguageInfo language) => derived<LanguageInfo?>((
    'backupVoice',
    language.ttsTag,
    language.code,
    language.script,
    _unitStamp(language.code),
  ), () => _backupVoice(language));

  LanguageInfo? _backupVoice(LanguageInfo language) {
    // Only once the phone has said the deck's own voice is missing.
    if (language.isNotation || _voices[language.ttsTag] != false) return null;
    for (final other in voiceLanguages) {
      if (other.code == language.code &&
          other.ttsTag != language.ttsTag &&
          other.script != language.script &&
          _voices[other.ttsTag] == true &&
          _spelledIn(language, other.script)) {
        return other;
      }
    }
    return null;
  }

  /// Whether a deck voiced as [language] gives its cards in [script] too,
  /// not only names the script among the language's. Read one language at a
  /// time, the loaded decks are asked and the answer is kept against the
  /// language's unit, so that it is worked out again once the unit is read.
  bool _spelledIn(LanguageInfo language, String script) => derived<bool>(
    ('spelledIn', language.ttsTag, script, _unitStamp(language.code)),
    () => decks.any(
      (d) =>
          d.language.ttsTag == language.ttsTag &&
          d.deck.cards.any((c) => c.targetScripts.containsKey(script)),
    ),
  );

  /// Every voice the course of [code] uses, one language block per voice
  /// tag, in the order its decks name them: `hi-IN` and `ur-PK` for
  /// Hindustani.
  List<LanguageInfo> voiceBlocksOf(String code) => <LanguageInfo>[
    for (final language in voiceLanguages)
      if (language.code == code) language,
  ];

  /// Whether a voice can exist for [code]: its decks on the phone declare one
  /// (a `tts` tag), or none are on the phone to say. A language whose decks
  /// declare none, as a constructed language's often do, has no voice to
  /// test or install.
  bool hasDeclaredVoice(String code) {
    final blocks = voiceBlocksOf(code);
    return blocks.isEmpty || blocks.any((language) => language.tts != null);
  }

  /// Whether [language] can be heard now: the phone has a voice for it, and
  /// sound is on in Settings. What decides whether listening is drilled;
  /// with sound off it is skipped, as on a phone with no voice at all.
  /// [voiceStatus] stays the phone's own, for the Voices page; [hasVoice] is
  /// what decides whether a speaker shows.
  bool canSpeak(LanguageInfo language) =>
      settings.soundOn && hasVoice(language);

  /// [canSpeak], but a phone still being asked counts as having the voice:
  /// what the counts use, so that Listening is not dropped and then added
  /// back when the check answers (#857). Almost every phone has the voice,
  /// so the counts rarely move. A drill that needs the sound to play can
  /// still find it missing and says so then.
  bool _countsAsSpoken(LanguageInfo language) =>
      canSpeak(language) ||
      (settings.soundOn && voiceStatus(language) == VoiceStatus.checking);

  /// [canHear] for the counts, with the recogniser still being readied
  /// counted as able to (#857).
  bool _countsAsHeard(LanguageInfo language) =>
      canHear(language) || speechStatus(language) == SpeechStatus.checking;

  /// Every voice the app can say a word in: for each language the decks
  /// teach, one block per distinct voice tag its decks name (`hi-IN` and
  /// `ur-PK` for Hindustani, #641), then the languages they teach from,
  /// one per code, where no deck teaches them. The notations, which have
  /// no voice, left out. An IPA card's examples are said in these (ADR-0041).
  List<LanguageInfo> get voiceLanguages {
    // Asked for by every deck's voice check, so kept until the catalog
    // changes, or until the directory does when it is read one language at a
    // time.
    final epoch = _perLanguage
        ? deckCatalog.catalogSet.summaries?.epoch ?? 0
        : 0;
    if (identical(_voiceCatalog, _catalog) && _voiceEpoch == epoch) {
      return _voiceList;
    }
    final found = <String, LanguageInfo>{};
    for (final entry in _catalog.decks) {
      final language = entry.language;
      if (!language.isNotation) {
        found.putIfAbsent(
          '${language.code}/${language.ttsTag}',
          () => language,
        );
      }
    }
    // A language whose unit is not read has its voice asked about as well,
    // as its summary names it (ADR-0062, P-C5).
    final known = _perLanguage
        ? deckCatalog.catalogSet.knownSummaries
        : const <LanguageSummary>[];
    for (final summary in known) {
      final language = summary.info;
      if (!language.isNotation) {
        found.putIfAbsent(
          '${language.code}/${language.ttsTag}',
          () => language,
        );
      }
    }
    final codes = <String>{for (final language in found.values) language.code};
    for (final entry in _catalog.decks) {
      final native = entry.deck.native;
      if (codes.add(native.code)) {
        found['${native.code}/${native.ttsTag}'] = native;
      }
    }
    for (final summary in known) {
      for (final course in summary.courses) {
        final native = course.nativeLanguage;
        if (codes.add(native.code)) {
          found['${native.code}/${native.ttsTag}'] = native;
        }
      }
    }
    _voiceCatalog = _catalog;
    _voiceEpoch = epoch;
    return _voiceList = List<LanguageInfo>.unmodifiable(found.values);
  }

  /// Asks the engine about every catalog language again, for when the
  /// learner has been off to install a voice.
  ///
  /// With [tags], only those voices: the others keep their last answer.
  Future<void> refreshVoices({Set<String>? tags}) async {
    // Every language is asked at once, and this notifies once, when the
    // last has answered (#857).
    final all = <String>{for (final l in voiceLanguages) l.ttsTag};
    final asked = tags == null ? all : all.intersection(tags);
    if (asked.isEmpty && tags != null) return;
    final answers = await _span(
      'refreshVoices',
      () => Future.wait(<Future<bool>>[
        for (final tag in asked) _voiceAvailable(tag),
      ]),
      extra: <String, Object?>{'tags': asked.length},
    );
    // A language read after the first screens asks without being waited for.
    if (_disposed) return;
    final before = _queueInputs();
    for (final (index, tag) in asked.indexed) {
      _voices[tag] = answers[index];
    }
    // The answers move the queues only if the counts see a difference: a
    // phone that has the voice, as nearly all do, changes nothing (#857).
    _notifyVoiceChange(before);
  }

  /// Asks the engine about the voices of [languages] not asked about yet:
  /// setup reads its questions aloud in languages no deck may name.
  Future<void> checkVoices(Iterable<LanguageInfo> languages) async {
    final asked = <String>{
      for (final language in languages)
        if (!_voices.containsKey(language.ttsTag)) language.ttsTag,
    }.toList();
    if (asked.isEmpty) return;
    final answers = await Future.wait(<Future<bool>>[
      for (final tag in asked) _voiceAvailable(tag),
    ]);
    if (_disposed) return;
    final before = _queueInputs();
    for (final (index, tag) in asked.indexed) {
      _voices[tag] = answers[index];
    }
    _notifyVoiceChange(before);
  }

  Future<void> stopSpeaking() async {
    await _clips.stop();
    await _tts.stop();
  }
}
