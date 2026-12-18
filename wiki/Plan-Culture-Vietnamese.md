# Plan: Vietnamese culture decks

Status: built 2026-12-18 on branch `decks/vi-c-culture` (PR #2244 to `decks-live`). Rules: [Plan-Culture-In-Decks](Plan-Culture-In-Decks.md), [Deck-Format](Deck-Format.md) (culture cards), [Plan-Deck-Kinds-And-Topics](Plan-Deck-Kinds-And-Topics.md) (D4, D5).

## What was built

After review: 71 culture cards and 55 proverbs (one culture card dropped because its English is a published translation).

| Deck | Cards | Content |
|---|---|---|
| `vi-culture-1` | 18 | 15 lines or couplets of Truyện Kiều (Nguyễn Du, 1820), Nguyễn Gia Thiều, Lê Thánh Tông, Nguyễn Trãi |
| `vi-culture-2` | 17 | Nôm-era poems (Lục Vân Tiên, Hồ Xuân Hương, Trần Nhân Tông), Tản Đà, short stories of Thạch Lam and Nam Cao |
| `vi-culture-3` | 18 | Số đỏ (Vũ Trọng Phụng), Tắt đèn and other prose (Ngô Tất Tố), Nam Cao |
| `vi-culture-4` | 18 | Việt Nam sử lược, Nho giáo (Trần Trọng Kim), Việt Nam phong tục (Phan Kế Bính), Phan Châu Trinh, Phạm Quỳnh |
| `vi-proverbs-1..3` | 55 (20, 21, 14) | English Wiktionary's Vietnamese proverb entries, basis `oral-tradition` |

Ids: culture `vi-12000` to `vi-12071`, proverbs `vi-13000` to `vi-13056`. Creators: 16 added to `decks/creators/vi.yaml`.

## Sources and rights basis

- **Text:** English Wiktionary quotations (kaikki.org extract of 2026-10-30) of works whose authors died before 1955 (Vietnam, 70-year floor of the validator, so `public-domain` with `author_died`, jurisdiction VN). Truyện Kiều lines were matched against the quốc ngữ text on Vietnamese Wikisource and the Wiktionary Nôm quotation (readings of its `ruby`); 22 cards in all were found word for word (tone marks set aside) on Wikisource: Truyện Kiều, Chí Phèo, Hai đứa trẻ, Tắt đèn (chapters II, IV, XII, XXII, XXVI).
- **English:** the translation given in the Wiktionary quotation (CC BY-SA); never written by the builder.
- **Authors' details:** English Wikipedia leads, and Wikidata for Thạch Lam, Ngô Tất Tố and Phan Kế Bính (no English article).
- **Proverbs:** the entry's own gloss and Hà Nội IPA.

## Checks

Public-domain floor (death year plus 70 before 2026), author name equals a creator name, each word has a base only where a sense fits the line: a course card by `ref` where its sense fits, otherwise a Wiktionary sense of the word or of the compound it belongs to (verbatim gloss); words with no fitting sourced sense carry no base. Layer meanings for all inline bases, ids unique.

## Blocked or left out

- **Living or recent authors** (Hồ Chí Minh d. 1969, Văn Cao, Tố Hữu, Nguyễn Ngọc Tư, Chu Lai, Tô Hoài and others quoted in Wiktionary): not public domain under the validator's 70-year floor; quoted lines would be `quotation` cards capped at five per deck, and none was built.
- **Translations of foreign works** (Ngô Tất Tố's and Phan Kế Bính's translations, Trương Vĩnh Ký's dictionary): left out.
- **Chữ Nôm and Hán text**: the app's culture cards are in Latin script; Nôm lines are used only through the quốc ngữ reading.
- **Lines where a word has no Wiktionary sense** (Hán-Việt syllables such as kỷ, quốc, sự, bọn; archaic spellings): the card is dropped, because a base must not be invented.
- **Wikisource**: Số đỏ, Nho giáo, Việt Nam sử lược pages and most other works are not there in a form that could be matched in the rate limits (HTTP 429 with Retry-After, honoured), so 50 culture cards are marked as quoted by Wiktionary only.
- **Proverbs**: of 83 Latin-script proverb entries 55 were kept (two dropped in review: a "synonym of" gloss and a usage note) that have a gloss, a Hà Nội IPA and a meaning for every syllable.

Review questions are in `docs/review-queue/vi.md` on `decks-live`.
