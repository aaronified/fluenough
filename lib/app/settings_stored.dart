part of 'settings.dart';

/// The settings as the store keeps them, and two renames made on reading.
extension SettingsStored on SettingsNotifier {
  /// Urdu is part of Hindustani since #623: a learner who said they know
  /// `ur` knows `hi` with its Perso-Arabic script read, at the rank Urdu
  /// had (or Hindustani's own, if that is better). Their answer for Urdu
  /// is dropped. Reading the stored `ur` again after this is a no-op.
  void _foldUrduIntoHindustani() {
    final urdu = _spokenLanguages.indexOf('ur');
    final answered = _scriptsRead.containsKey('ur');
    if (urdu < 0 && !answered) return;
    if (urdu >= 0) {
      final hindustani = _spokenLanguages.indexOf('hi');
      final next = List<String>.of(_spokenLanguages);
      if (hindustani < 0) {
        next[urdu] = 'hi';
      } else {
        next.removeAt(urdu);
        if (urdu < hindustani) {
          next.remove('hi');
          next.insert(urdu, 'hi');
        }
      }
      spokenLanguages = next;
    }
    final answers = Map<String, bool>.of(_scriptsRead);
    // Urdu's answer becomes the Perso-Arabic one; someone who knew Urdu has
    // not said they read Devanagari.
    final readUrdu = answers.remove('ur');
    answers.putIfAbsent('hi', () => false);
    if (readUrdu != null) answers['hi:perso_arabic'] = readUrdu;
    scriptsRead = answers;
  }

  /// Kashmiri and Sindhi name their script `perso_arabic`, not `arabic`
  /// (#959), which is their own, first script, so its answer is kept under
  /// the bare code (`SpokenLanguage.readKey`). An answer saved as `ks:arabic`
  /// or `sd:arabic` is read as that answer, unless one is kept already.
  /// Reading the stored answers again after this is a no-op.
  void _renameArabicOfKashmiriAndSindhi() {
    const codes = <String>['ks', 'sd'];
    if (!codes.any((code) => _scriptsRead.containsKey('$code:arabic'))) return;
    final answers = Map<String, bool>.of(_scriptsRead);
    for (final code in codes) {
      final old = answers.remove('$code:arabic');
      if (old != null) answers.putIfAbsent(code, () => old);
    }
    scriptsRead = answers;
  }

  /// Every setting as text, by its stored name. The names are permanent:
  /// renaming one resets it for everyone.
  Map<String, String> toStored() => <String, String>{
    // Every skill, a switched-off one marked with a !, so that a skill
    // added later can tell it was not known here (#98).
    // + says every skill this version knows is listed, on or marked !, so
    // that a skill added later reads as absent and keeps its default.
    'enabled_skills': [
      '+',
      for (final s in Skill.values) isEnabled(s) ? s.name : '!${s.name}',
    ].join(','),
    'show_romanisation': '$_showRomanisation',
    'show_ipa': '$_showIpa',
    'ipa_replaces_reading': '$_ipaReplacesReading',
    'sound_on': '$_soundOn',
    'autoplay': '$_autoplay',
    'match_tap_to_hear': '$_matchTapToHear',
    'speaker_taps': '$_speakerTaps',
    'speech_rate': '$_speechRate',
    'theme_mode': _themeMode.name,
    // Empty follows the phone.
    'app_locale': _appLocale?.languageCode ?? '',
    'seed': _seed.name,
    'dynamic_colour': '$_dynamicColour',
    'high_contrast': '$_highContrast',
    'pure_black': '$_pureBlack',
    'haptics': '$_haptics',
    'card_text_scale': '$_cardTextScale',
    'reminder': '$_reminder',
    'reminder_time': '${_reminderTime.hour}:${_reminderTime.minute}',
    'auto_update_check': '$_autoUpdateCheck',
    'auto_adjust': '$_autoAdjust',
    'last_update_check': '${_lastUpdateCheck?.millisecondsSinceEpoch ?? ''}',
    'latest_release': _latestRelease ?? '',
    'pending_update': _pendingUpdate ?? '',
    'last_seen_version': _lastSeenVersion ?? '',
    'spoken_languages': _spokenLanguages.join(','),
    'learning_languages': _learningLanguages.join(','),
    // Not chosen yet is empty, which an older version never wrote and
    // reads as All languages.
    'language_choice': _languageChoice ?? '',
    'progress_all': '$_progressAll',
    'placed_decks': (_placedDecks.toList()..sort()).join(','),
    'learning_chosen': '$_learningChosen',
    'speech_online': (_speechOnline.toList()..sort()).join(','),
    'no_alphabet': (_noAlphabet.toList()..sort()).join(','),
    'font_choices': jsonEncode(<String, String>{
      for (final MapEntry(:key, :value) in _fontChoices.entries)
        key: value.stored,
    }),
    'scripts_learned': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _scriptsLearned.entries)
        key: value.toList()..sort(),
    }),
    'speech_not_on_device': (_speechNotOnDevice.toList()..sort()).join(','),
    'speech_unsupported': (_speechUnsupported.toList()..sort()).join(','),
    'speech_alerted': (_speechAlerted.toList()..sort()).join(','),
    'script_guides_seen': (_scriptGuidesSeen.toList()..sort()).join(','),
    'resources_hidden': (_resourcesHidden.toList()..sort()).join(','),
    'placed_review': jsonEncode(<String, String>{
      for (final MapEntry(:key, :value) in _placedReview.entries)
        key: value.name,
    }),
    'placed_at': jsonEncode(<String, List<int>>{
      for (final MapEntry(:key, :value) in _placedAt.entries)
        key: value.toList()..sort(),
    }),
    'placed_by': jsonEncode(<String, Map<String, int>>{
      for (final MapEntry(:key, :value) in _placedBy.entries)
        key: <String, int>{
          for (final MapEntry(key: second, value: model) in value.entries)
            '$second': model,
        },
    }),
    'placement_kept': jsonEncode(<String, List<int>>{
      for (final MapEntry(:key, :value) in _placementKept.entries)
        key: value.toList()..sort(),
    }),
    'verified_skills': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _verifiedSkills.entries)
        key: value.toList()..sort(),
    }),
    'skill_labels': jsonEncode(_skillLabels),
    'placement_profile': jsonEncode(_placementProfiles),
    'placement_outcomes': jsonEncode(<String, Object?>{
      for (final e in _placementOutcomes.entries)
        e.key: <Object?>[for (final o in e.value) o.toJson()],
    }),
    'placement_correction': jsonEncode(_placementCorrection),
    'skill_ranges': jsonEncode(<String, Map<String, Object?>>{
      for (final MapEntry(:key, :value) in _placementRanges.entries)
        key: <String, Object?>{
          for (final MapEntry(key: skill, value: range) in value.entries)
            skill: range.toJson(),
        },
    }),
    'placement_runs': jsonEncode(_placementRuns),
    'review_runs': jsonEncode(_reviewTestRuns),
    'collapsed_levels': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _collapsedLevels.entries)
        key: value.toList()..sort(),
    }),
    'situations_shown': jsonEncode(_situationsShown),
    'achievements_earned': jsonEncode(<String, Map<String, String>>{
      for (final MapEntry(:key, :value) in _achievementsEarned.entries)
        key: <String, String>{
          for (final MapEntry(key: id, value: at) in value.entries)
            id: at.toUtc().toIso8601String(),
        },
    }),
    'achievements_seen': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _achievementsSeen.entries)
        key: value.toList()..sort(),
    }),
    'waiting_open': (_waitingOpen.toList()..sort()).join(','),
    'paused_until': jsonEncode(<String, int>{
      for (final MapEntry(:key, :value) in _pausedUntil.entries)
        key.name: value.millisecondsSinceEpoch,
    }),
    'off_for': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _offFor.entries)
        if (value.isNotEmpty) key.name: value.toList()..sort(),
    }),
    'facts_shown': jsonEncode(<String, int>{
      for (final MapEntry(:key, :value) in _factsShown.entries)
        key: value.millisecondsSinceEpoch,
    }),
    'lessons_done': jsonEncode(<String, int>{
      for (final MapEntry(:key, :value) in _lessonsDone.entries)
        key: value.millisecondsSinceEpoch,
    }),
    'daily_minutes': jsonEncode(_dailyMinutes),
    'daily_extra': jsonEncode(<String, List<int>>{
      for (final MapEntry(:key, :value) in _dailyExtra.entries)
        key: <int>[value.day.millisecondsSinceEpoch, value.minutes],
    }),
    'teach_time': jsonEncode(_teachTime),
    'clock_time': jsonEncode(_clockTime),
    'finished_days': jsonEncode(_finishedDays),
    'opened_days': jsonEncode(_openedDays),
    'review_decks': '$_reviewDecks',
    'adult_content': '$_adultContent',
    'catalog_mode': _catalogMode ?? '',
    'culture_by_language': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _culture.entries)
        key: value.toJson(),
    }),
    'tts_voices': jsonEncode(_voices),
    'rater_code': _raterCode ?? '',
    'reviewer_key': _reviewerKey ?? '',
    'review_intro_shown': '$_reviewIntroShown',
    'review_wish': '$_reviewWish',
    'review_tests': reviewTestsToStored(_reviewTests),
    'intros': _intros.toStored(),
    'review_run': _reviewRun ?? '',
    'reviewer_checks': _reviewerChecks ?? '',
    'reviews': _reviews.toJson(),
    'review_questions_per_day': '$_questionsPerDay',
    'review_questions': _questions.toJson(),
    // Not chosen yet is "default"; chosen, the codes, which may be none.
    'review_languages': switch (_reviewLanguages) {
      null => 'default',
      final codes => (codes.toList()..sort()).join(','),
    },
    // Not chosen yet is "default", like review_languages.
    'review_pairs': switch (_reviewPairs) {
      null => 'default',
      final keys => (keys.toList()..sort()).join(','),
    },
    // Not chosen yet is "default", like review_pairs.
    'fact_languages': switch (_factLanguages) {
      null => 'default',
      final codes => (codes.toList()..sort()).join(','),
    },
    'scripts_read': jsonEncode(_scriptsRead),
    'language_skills': jsonEncode(_languageSkills),
    'language_levels': jsonEncode(_languageLevels),
    'stopped_courses': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _stoppedCourses.entries)
        key: value.toList()..sort(),
    }),
    'auto_off': jsonEncode(<String, List<String>>{
      for (final MapEntry(:key, :value) in _autoOff.entries)
        key: value.toList()..sort(),
    }),
    'level_clash': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _levelClashes.entries)
        key: <String, Object>{
          'skill': value.skill,
          'said': value.said,
          'found': value.found,
        },
    }),
    'latin_known_done': '$_latinKnownDone',
    'placement_offers': _placementOffers.join(','),
    'course_natives': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _courseNatives.entries)
        key: <String, Object>{
          'native': value.native,
          'offered': value.offered.toList()..sort(),
        },
    }),
    'explaining_language': _explainingLanguage,
    'course_explaining': jsonEncode(<String, Object>{
      for (final MapEntry(:key, :value) in _courseUses.entries)
        key: <String, Object>{
          'use': value.use,
          'next': ?value.next,
          'offered': value.offered.toList()..sort(),
        },
    }),
    'language_model': _languageModel,
    'explaining_app_asked': _explainingAppAsked,
  };
}
