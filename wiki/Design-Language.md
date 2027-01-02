# Design language

The look of the new language page, carried across the whole app. Written and
built 2026-12-25; section 7 says where the build differs.

> "Language selection is good to go now. The gradient looks great, but now we
> also need to introduce that visual language everywhere on the app. For now use
> solid colours. Will consider gradients etc later. No more mockups, build."
>
> Owner, 2026-12-25

The source was the approved mockup `language-selection.html` (`.cc`, `.cch`,
`.ccs`, `.set`, `.pair`, `.g`, `.r`, `.c`, `.st`, `.sheet`, `.btn`), removed
once the setup was built (git history). The values are copied here.

Colours are solid: the mockup's header gradient is a solid `secondaryContainer`
band.

The next day the drill card, Today's skill card and the pinned chevrons took the
same look, from a mockup whose design A was approved and then removed (git
history, `two-tone-cards.html` at `7bade7633`):

> "Can we make the chevrons sync up with the positioning and size of the central
> band? That would look more polished."
>
> "I will go with A. Looks cleaner. Build and then release once merged."
>
> Owner, 2026-12-26

## 1. Tokens

Colours are `ColorScheme` roles, corners `AppRadii`, text `TextTheme` styles.

| Part | Colour | Shape and size | Text |
|---|---|---|---|
| Page | `surface` | side padding `gutter` (16) | |
| Card | `surfaceContainerLow`, 1 px `outlineVariant` | `card` (24); 12 between cards | |
| Header band | `secondaryContainer`; all on it `onSecondaryContainer` | min height 64; padding 14 sides, 12 top and bottom; gap 12 | title `titleMedium`, line under it `bodySmall`, 2 apart |
| Badge | `primary` with `onPrimary` | 48 x 48, `field` (16) | a glyph or an icon |
| Tile grid | | 2 columns, gap 8, padding 10 | |
| Tile | `surface`, no outline | `field`; min height 60; padding 10 sides, 8 top and bottom; gap 2 | |
| Tile label | `onSurfaceVariant`; icon 16 in `primary`, gap 6 | | `labelSmall`, w400 |
| Tile value | `onSurface`; drop arrow 18 in `onSurfaceVariant` | | `titleSmall` |
| Value chip | `secondaryContainer` with `onSecondaryContainer` | `control` (8); padding 8 sides, 1 top and bottom; gap 6 | `labelMedium`, w500 |
| Group of rows | `surfaceContainerLow`, no outline | outer `group` (24), inner square, gap 2, row at least 56 | as `GroupedTile` |
| Status line in a card | `ModeColors.pillLearn` | `chip` (12); padding 12 sides, 10 top and bottom; margin 10 | `bodySmall` |
| Outlined button | `outline` border, `primary` label | stadium | |
| Sheet | `surface`; pure black: `surfaceContainerLow` | top corners `sheet` (32) | |
| Drill card | as Card | as Card; under the band, padding 20 sides and top, 24 bottom; 16 all round at large text (over 1.25x); 16 sides, 10 top, 12 bottom with the keyboard open | |
| Drill band | as Header band; badge in the skill's mode colour, 48, `field` | min height 64; padding 14 sides, 12 top and bottom; gap 12 | the skill, "New word" or "Rule" `titleMedium`, the deck `bodySmall`, 2 apart |
| Slim drill band | as Drill band; badge 28, `control`, icon 18 | min height 40; padding 14 sides, 6 top and bottom; gap 8. With the keyboard open, and on a card with answers to choose from under it at large text | title `titleSmall`, then "· deck" in `bodySmall` on the same line, which breaks between words where it does not fit |
| Due card tile | `surface`, no outline | `field`; min height 60; padding 10 sides, 8 top and bottom; 8 apart; dimmed to 55% with nothing due | as today |
| Pinned chevron | `secondaryContainer` | 48 wide, 8 from the banner; its top, bottom and height the answer banner's (the buttons' where there is no banner); `card` corners on the inner side | |
| Chips, filled and tonal buttons, dialogs, snackbars | as today | | |

The skill cards of a language's page, its sheet and setup (`SkillSliders`,
`lib/features/languages/skill_sliders.dart`) are header cards in the same two
tones, 12 between, with no card around them. The band holds the badge
(`CardBadge`, or the script's letter on the same `primary` square), the title
("Understand · Speak", or "{script} letters") and, on a letters card, the line
about the letters. The track, the lock marks, the Practise switches and the
Practise block, under an `outlineVariant` divider, are in the body. A locked
card keeps its band and greys its body. A course card's skill pills: a level's
colour and icon for Understand, Speak and a script's letters;
`secondaryContainer` for a practised Read or Write; a dashed `outline` pill for
a skill switched off.

The mockup `skills-practise` drew these cards without a band. The owner asked
for the two tones (and the mockup was removed once built, git history):

> "B. But use the dual tone aesthetics. Build."
>
> Owner, 2026-12-27

Not taken from the mockup: its 22 and 28 corners (not on the app's scale; use
24) and its drawing of the app and navigation bars (the app's own stay).

## 2. Theme (`lib/ui/theme.dart`)

These reach screens with no code of their own.

| What | Change |
|---|---|
| `outlinedButtonTheme` | remove the `foregroundColor` override, so the label is Material's `primary`; keep the side |
| `cardTheme` | add `side: BorderSide(color: scheme.outlineVariant)` to the shape |
| `bottomSheetTheme` | `backgroundColor: scheme.surface == Colors.black ? scheme.surfaceContainerLow : scheme.surface` |
| new `AppCards` | `decoration(scheme, {color, radius = AppRadii.card})` returns a `BoxDecoration`, and `shape(scheme, {radius})` a `RoundedRectangleBorder`: the card above, for cards drawn by hand. A `Material` takes the shape in place of `borderRadius` |

## 3. Shared widgets

| Widget | Change |
|---|---|
| `GroupedList` | the defaults become gap 2 and square inner corners. Remove the `outerRadius`, `gap: 4` and `gap: 2` overrides where they are passed |
| `GroupedTile` | none |
| `DeckGlyph` | add `bool filled = false`: `primary` with `onPrimary`, for a header band. In rows it stays `secondaryContainer` |
| `StatTile` | `compact` and `large` add the outline and keep their corners |
| `DrillCard` | a header card: `surfaceContainerLow`, the outline, `card` corners, a `DrillBand` across the top |
| `DrillBand` | new, in `lib/ui/widgets/drill_frame.dart`: the skill (or "New word", "Rule") and the deck, in place of the pill row above the card. A screen reader still hears the skill |
| `TeachSwipe`, `TeachFoot`, `TeachSlide` | a chevron that stays beside a foot is as tall as what is in it, and stays still while the card follows the finger |
| `ProfileAvatar` | add `bool filled = false`, as `DeckGlyph` |
| `HeaderCard`, `HeaderBand`, `CardBadge` | new, in `lib/ui/widgets/header_card.dart` |

```dart
class HeaderCard extends StatelessWidget {
  const HeaderCard({
    super.key,
    required this.badge,  // DeckGlyph(size: 48, filled: true) or CardBadge
    required this.title,  // Widget, drawn in titleMedium
    this.subtitle,        // Widget?, bodySmall
    this.trailing,        // Widget?: a chevron or one icon button
    this.onTap,           // the whole band
    this.child,           // Widget?, under the band; pads itself
  });
}

class HeaderBand extends StatelessWidget { // the band alone, in a Material
  const HeaderBand({
    super.key,
    required this.badge,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
}

class CardBadge extends StatelessWidget {
  const CardBadge({super.key, required this.icon});
  final IconData icon;
}
```

- The card is a `Material` with `AppCards.shape` and `Clip.antiAlias`; the band
  is an `Ink`, so a tap ripples on it.
- `title`, `subtitle` and `trailing` get `onSecondaryContainer` from a
  `DefaultTextStyle` and an `IconTheme`. An `IconButton` or a `TargetText` there
  is given the colour by its caller.
- It adds no `Semantics`. The caller keeps its own.
- Used by `CourseCard`, `WordsSummary`, the dictionary download card,
  `StreakCard`, Today's culture card and the skill cards.
- `HeaderBand` alone tops the two cards that are one tap target as a whole and
  keep their own ink: Mastery by skill and the Settings profile card.

Slice 4 of [Plan-Language-Selection](Plan-Language-Selection.md) adds the tiles
to the same file, for the course cards of Languages; setup (slice 6) is their
second user.

```dart
class CardTiles extends StatelessWidget { // the grid, in HeaderCard.child
  const CardTiles({super.key, required this.tiles});
  final List<CardTile> tiles;
}

class CardTile {
  const CardTile({
    required this.icon,
    required this.label,
    required this.value,          // Widget: a Text, or a Wrap of CardChip
    required this.semanticsLabel, // the course, the setting and its value
    this.onTap,
    this.wide = false,            // spans both columns
  });
}

class CardChip extends StatelessWidget {
  const CardChip(this.label, {super.key});
  final String label;
}
```

A row of two tiles is an `IntrinsicHeight` row of `Expanded` tiles, so both are
as tall.

## 4. Screens and sheets

Every screen also follows the theme and `GroupedList`. "Lists" means it drops
its `GroupedList` overrides. "Outline" means its hand-drawn cards use
`AppCards`, and a card standing on the page takes corners `card`. Files are
under `lib/features/`; one not named holds parts of a screen here and gets the
theme only.

| Screen or sheet | Files | Change |
|---|---|---|
| Today | `today/today_page.dart` | fact cards: outline |
| Due card | `today/due_card.dart` | `HeaderCard` with a `touch_app` `CardBadge`: the hint is the title, the info dot ends the band, the tiles are on `surface` |
| Daily ring | `today/daily_card.dart` | none: already a solid fill |
| Streak card | `today/streak_card.dart` | `HeaderCard` with `CardBadge`; the week and the counts under it |
| Culture card on Today | `culture/culture_cards.dart` | `HeaderCard` with no child |
| Finished works, situations | `culture/completed_works_card.dart`, `today/situations_card.dart` | works: outline; situation buttons: theme only |
| Install, speech and not-saved notices | `today/install_hint_card.dart`, `speech_online_card.dart`, `today_page.dart` | none: notices keep their fill |
| Today's dialogs and sheet | `today/due_card.dart`, `speech_online_card.dart`, `fact_languages_sheet.dart` | theme only |
| Decks | `decks/decks_page.dart`, `course_card.dart` | `CourseCard` becomes a `HeaderCard` (filled `DeckGlyph`, sync button trailing); lists |
| Path | `decks/path_view.dart`, `path_parts.dart` | none: a unit is already filled (done, up next) or outlined, and level headers are filled |
| Script offers | `decks/script_offers.dart` | outline |
| Deck page and practice dialog | `decks/deck_detail_page.dart` | the words are one group, drawn as `GroupedList` draws one; dialog: theme only |
| Unit page | `decks/unit_page.dart` | lists; rule card: outline; stat tiles follow `StatTile` |
| Card facts, passage preview | `decks/card_facts.dart`, `passage_preview.dart` | facts: outline; preview: lists |
| Deck search | `decks/deck_search_bar.dart`, `search_tabs.dart`, `unit_search.dart`, `search_item_rows.dart` | lists; the search pill is a field and stays |
| Why closed, word sheet | `decks/why_closed_sheet.dart`, `word_sheet.dart` | theme only |
| Import a deck | `decks/import_page.dart` | checked deck: outline |
| IPA symbols | `decks/ipa_symbols.dart` | theme only |
| Words and its sheet | `words/words_page.dart`, `words_summary.dart`, `word_card.dart` | summary and dictionary download card: `HeaderCard`; word cards: outline |
| Dictionary entry | `words/dictionary_entry_page.dart` | theme only |
| Progress | `stats/stats_page.dart`, `stats_section.dart`, `practice_week_card.dart`, `skill_star.dart`, `progress_tiles.dart`, `hours_tiles.dart` | panels and tiles: outline; Mastery by skill: a `HeaderBand` over the star, "Over time" under the overall number; level medals: none |
| Over time, leeches | `stats/over_time_page.dart`, `leeches_page.dart`, `lib/ui/widgets/pace_parts.dart` | cards and the How you learn entry: outline |
| How you learn | `stats/how_you_learn_page.dart` | lists |
| All tags | `stats/all_tags_page.dart` | theme only |
| Achievements | `achievements/achievements_page.dart`, `achievements_view.dart`, `badge_tile.dart`, `recent_badge_line.dart`, `achievement_announcement.dart` | badge, recent and past cards: outline |
| Badge and levels sheets | `achievements/badge_sheet.dart` | theme only |
| Summary | `summary/summary_page.dart` | unlocked card: outline |
| Drill | `drill/drill_page.dart`, `lib/ui/widgets/drill_frame.dart` | `DrillCard` with its `DrillBand`; every screen in the drill frame, teaching cards, set cards, walkthrough and Find my level included |
| Drill types, walkthrough, drill sheets and dialogs | the rest of `drill/` | theme only: answers are outlined already, and their colours mean right or wrong |
| Settings | `settings/settings_page.dart` | profile card: outline, the name on a `HeaderBand` with a filled `ProfileAvatar` |
| Look and language | `settings/appearance_page.dart` | blocks and preview: outline |
| Other settings pages and sheets | the rest of `settings/` | theme only: they are lists and controls |
| Culture pages and creator sheet | `culture/culture_deck_page.dart`, `culture_item_page.dart`, `culture_timeline.dart`, `work_page.dart`, `work_questions_page.dart`, `creator_sheet.dart` | deck page: lists; the rest theme only |
| Picture viewer | `culture/culture_picture.dart` | none: a photo viewer with its own scrim |
| Situations | `situations/situation_page.dart`, `situation_inspect_page.dart`, `situations_editor.dart` | page: lists; the rest theme only |
| Topic and its drill sheet | `topics/topic_page.dart`, `topic_drill_sheet.dart` | page: lists; sheet: theme only |
| Review, offensive review | `review/review_page.dart`, `offensive_review_page.dart` | lists |
| Review flow | `review/review_flow_page.dart`, `review_card_view.dart`, `review_sheets.dart` and its parts (`review_sheets_*.dart`), `proposal_card.dart`, `second_speaker_views.dart`, `review_queue_page.dart` | card face and proposal: outline; sheets theme only |
| Waiting, to send, sent | `review/waiting_page.dart`, `reviews_to_send_page.dart`, `reviewed_sent_page.dart` | group cards: outline |
| Other review pages, sheets and dialogs | the rest of `review/` | theme only |
| Private decks | `private/private_decks_section.dart`, `private_import_page.dart`, `private_update_page.dart`, `private_download_page.dart` | cards: outline |
| Private deck sheets | `private/private_cap_sheet.dart`, `private_notes.dart` | theme only |
| Profiles, new profile, PIN | `profiles/` | theme only |
| Report | `report/`, `lib/ui/widgets/content_report.dart`, `report_button.dart` | theme only |
| Fonts | `fonts/` | theme only |
| Downloads and update prompts | `downloads/download_page.dart`, `language_download_row.dart`, `update_escape.dart`, `deck_update_prompt.dart`, `app_update_needed.dart` | theme only |
| Download note under the language bar | `downloads/course_download_note.dart` | none: a bar, not a card |
| Script guide, What's new | `script/script_guide_page.dart`, `whats_new/whats_new_prompt.dart` | theme only |
| Speaking offer, setup's script sheet, hearing check | `onboarding/speaking_offer_page.dart`, `setup_sheets.dart`, `drill/hearing_check.dart` | theme only |
| Find my level | `placement/find_level_*.dart`, `placement_page.dart`, `v3_*.dart`, `placed_review_choice.dart`, `onboarding_placement.dart`, `online_speech_ask.dart` | theme only; its questions are drill cards, and have no band where there is no deck or skill |
| Splash | `splash/splash_gate.dart` | none: the mark alone |
| Gallery | `gallery/` | none: debug builds only |

These are rebuilt by Plan-Language-Selection and are not restyled now. Their
slices use the widgets above.

| Screen or sheet | Files | Slice |
|---|---|---|
| Languages page and its menus | `languages/languages_page.dart`, `languages_menu.dart`, `downloads/deck_update_controls.dart`, `lib/ui/widgets/language_bar.dart` | 4 |
| Language page and its sheets | `languages/language_skills_sheet.dart`, `skill_widgets.dart`, `language_views.dart`, `verification_mark.dart`, `delete_language_data_dialog.dart`, `decks/skipped_script_section.dart`, `placement/language_row.dart`, `course_line.dart`, `skill_labels_line.dart` | 3 |
| Adding a language | `languages/add_language_page.dart`, `language_pick_list.dart` | 3 and 5 |
| Language steps of setup | `onboarding/onboarding_flow.dart`, `languages_step.dart`, `languages_intro_step.dart`; `placement/language_picker_page.dart`, `language_sheet.dart`, `language_card.dart`, `script_test_page.dart` | 6 |
| "Learn X from" | `placement/native_choice.dart` | 4 deletes it |

## 5. Rules

- **Light and dark, every colour seed, wallpaper colours:** roles only, no new
  `Color(` value. `ModeColors`, the level medals and the picture viewer's scrim
  stay.
- **High contrast:** the same roles.
- **Pure black:** cards and sheets keep `surfaceContainerLow`, so they stand
  out.
- **Text 1.0x to 1.4x:** minimum heights only, never fixed; titles and values
  wrap and are not cut; badges do not scale.
- **Right-to-left:** directional padding and alignment.
- **Screen readers:** the same labels, headings and order. Do not swap a
  `Container` for a `Card`: it regroups what is read.
- **Contrast 4.5:1:** text on a fill takes that role's `on` colour, with no
  opacity. That includes a text or outlined button on a coloured container.
  `test/accessibility_contrast_test.dart` and
  `test/wallpaper_colours_test.dart` check it.
- **Corners:** `AppRadii` only (`test/corner_radii_test.dart`).

## 6. Order

1. Theme, `AppCards`, `GroupedList`, `DeckGlyph`, `HeaderCard`, `CardBadge`.
2. The screens of section 4, with one CHANGELOG line for the new look.

## 7. Where the build differs

- **Screen readers:** a `HeaderCard` with no tap reads its title and the line
  under it as one, as the cards it replaced did. A band with a tap is one node
  with its tap already.
- **Streak card:** the lines about a restart and about today's counts stay in
  the band, under the streak, so that the three are still read as one. The week
  is under the band.
- **Culture card:** the unit page draws the same card as Today, so it has the
  band there too.
- **Review flow:** a card under review is a list of its parts on the page, with
  no face of its own to outline. The outlined ones are the proposal, the second
  speaker's two boxes (which keep `chip` corners) and the queue's unit card.
- **Waiting and sent:** those pages draw groups of rows, which take no outline.
  The outlined cards are on the page of reviews still to send.
- **Private decks:** the count tiles of the import and update pages take the
  outline and keep `field` corners, as `StatTile` does.
- **Spacing:** each page keeps the gaps it had between its cards.
- **Deck words:** the rows are not a `GroupedList`, which builds every row at
  once: a deck of hundreds of words still builds only the rows in view.
- **Seen on screen (2026-12-25):** the web build was looked at, 390 x 844,
  light and dark. It led to the bands on the dictionary download card, Mastery
  by skill and the profile card, the group of a deck's words, the outline of
  the How you learn entry, and a fix to the Words bar, whose Known and New
  parts had no height.
- **Due card reading order (2026-12-26):** the info dot is drawn at the end of
  the band, and a screen reader still reads it before the hint, as before.
- **Match pairs:** an open tile takes `surface`, so that it shows on the card,
  whose fill it had.
- **Full-screen teach and rule cards:** `TeachCard` and `RuleCard` outside the
  drill frame are not used by the app and keep their pill row.
- **Not restyled:** `decks/skipped_script_section.dart` still passes its own
  `GroupedList` gap, and `CardTiles` is not added: both come with
  [Plan-Language-Selection](Plan-Language-Selection.md).

