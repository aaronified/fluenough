#!/usr/bin/env python3
"""Report mails from the app become issues (#160): which mails, what the
issue says, and what it never says. Stdlib `unittest`, like the tool."""

from __future__ import annotations

import base64
import contextlib
import email
import json
import email.message
import email.policy
import imaplib
import io
import re
import traceback
import unittest

import mail_to_issues

SENDER_DIFFERS = "sender does not match"
SENDER_UNCHECKED = "sender not checked"


def mail(subject: str, text: str = "It shows twice", *, sender: str =
         "learner@example.com", screenshot: bool = False,
         log: bool = False) -> email.message.EmailMessage:
    message = email.message.EmailMessage()
    message["Subject"] = subject
    message["From"] = f"A Learner <{sender}>"
    message["To"] = "fluenough@example.com"
    message.set_content(text)
    if screenshot:
        message.add_attachment(b"\x89PNG\r\n\x1a\n", maintype="image",
                               subtype="png", filename="screen.png")
    if log:
        message.add_attachment("2026-10-09T09:00:00.000Z EVENT Opened /deck",
                               filename="fluenough-app-log.txt")
    return message


# A body as the app writes it (lib/core/feedback/report.dart).
def body(kind: str, details: str = "It shows twice") -> str:
    return f"{details}\n\n---\nKind: {kind}\nScreen: /deck"


def delivered_bytes(subject: str, text: str, cte: str = "7bit") -> bytes:
    """A mail as IMAP gives it: every line ending in CRLF, the body's too,
    in 7bit or base64."""
    crlf = text.replace("\n", "\r\n").encode("utf-8")
    payload = base64.encodebytes(crlf) if cte == "base64" else crlf + b"\r\n"
    raw = (f"Subject: {subject}\r\n"
           "From: A Learner <learner@example.com>\r\n"
           "MIME-Version: 1.0\r\n"
           'Content-Type: text/plain; charset="utf-8"\r\n'
           f"Content-Transfer-Encoding: {cte}\r\n\r\n").encode() + payload
    return raw


def delivered(subject: str, text: str,
              cte: str = "7bit") -> email.message.EmailMessage:
    """[delivered_bytes], read as the tool reads it."""
    return email.message_from_bytes(delivered_bytes(subject, text, cte),
                                    policy=email.policy.default)


class IssueFrom(unittest.TestCase):
    def test_a_content_report_is_labelled_content(self) -> None:
        issue = mail_to_issues.issue_from(mail(
            "[Fluenough] Content: Reading or sound: The audio is wrong",
            "No sound\n\n---\nKind: Content\nCard: te-0384\n"
            "Languages: te from en"))
        self.assertEqual(
            issue["title"],
            "Content: Reading or sound: The audio is wrong")
        self.assertEqual(issue["labels"], ["content", "from-app"])
        self.assertIn("Card: te-0384", issue["body"])

    def _a_report_mail_becomes_a_labelled_issue(self) -> None:
        issue = mail_to_issues.issue_from(mail(
            "[Fluenough] Bug: The card shows twice",
            "After Check\n\n---\nApp: fluenough 0.2.0\nScreen: /drill"))
        self.assertEqual(issue["title"], "Bug: The card shows twice")
        self.assertEqual(issue["labels"], ["bug", "from-app"])
        self.assertIn("After Check", issue["body"])
        self.assertIn("Screen: /drill", issue["body"])
        self.assertNotIn("screenshot", issue["body"].lower())


    def _support_stays_private(self) -> None:
        self.assertIsNone(mail_to_issues.issue_from(
            mail("[Fluenough] Support: I can't hear anything",
                 body("Support", "My email is me@example.com"))))

    def _support_stays_private_whichever_of_subject_or_body_says_so(
            self) -> None:
        # The reporter edits the mail before sending it: either may change.
        for subject, text in (
            ("[Fluenough] Support: x", "No kind line left"),
            ("[Fluenough] Support: x", body("Bug")),
            ("[Fluenough] Bug: x", body("Support")),
            ("[Fluenough] Something else", body("Support")),
        ):
            with self.subTest(subject=subject, text=text):
                self.assertIsNone(
                    mail_to_issues.issue_from(mail(subject, text)))


    def _the_sender_is_never_in_the_issue(self) -> None:
        issue = mail_to_issues.issue_from(mail("[Fluenough] Bug: x",
                                               sender="secret@example.com"))
        self.assertNotIn("secret@example.com", str(issue))
        self.assertNotIn("A Learner", str(issue))


    def test_a_report_becomes_a_labelled_issue_and_support_stays_private(self) -> None:
        cases = (
            self._a_report_mail_becomes_a_labelled_issue,
            self._support_stays_private,
            self._support_stays_private_whichever_of_subject_or_body_says_so,
            self._the_sender_is_never_in_the_issue,
        )
        for case in cases:
            with self.subTest(case.__name__.lstrip("_")):
                # Each case on a test of its own: its own setUp, cleanups.
                fresh = type(self)(case.__name__)
                fresh.setUp()
                try:
                    getattr(fresh, case.__name__)()
                finally:
                    fresh.doCleanups()


CODE = "FL-7K3M-Q9TD-6"
OTHER = "FL-0000-0000-0"


def review_file(code: str | None = CODE, language: str = "te",
                deck: str = "te-family") -> dict:
    """A review file as the app writes it (lib/core/review/review_file.dart)."""
    data = {"format": "fluenough-review", "version": 1, "language": language,
            "deck": deck, "app_version": "0.3.4",
            "made": "2026-10-09T09:41:00.000Z", "signed_off": False,
            "cards": [{"card": "te-0384", "at": "2026-10-09T09:40:00.000Z",
                       "suggestion": {"part": "notes", "now": "Formally",
                                      "text": "SECRET SUGGESTION",
                                      "why": "As common"}}],
            "review_test": {"day": "2026-10-01", "native": "en",
                            "result": "read fluent 45-70%, 31 questions"}}
    if code is not None:
        data["rater_code"] = code
    return data


def review_mail(subject: str | None, files: list[dict], *,
                sender: str = "reviewer@example.com",
                text: str = "12 reviews of te-family.") -> email.message.EmailMessage:
    message = email.message.EmailMessage()
    if subject is not None:
        message["Subject"] = subject
    message["From"] = f"A Reviewer <{sender}>"
    message["To"] = "fluenough@example.com"
    message.set_content(text)
    for data in files:
        message.add_attachment(json.dumps(data).encode("utf-8"),
                               maintype="application", subtype="json",
                               filename=f"fluenough-review-{data['deck']}.json")
    return message


class Scrub(unittest.TestCase):
    def _a_signature_after_dash_dash_is_cut(self) -> None:
        for rule in ("-- ", "--"):
            with self.subTest(rule=rule):
                issue = mail_to_issues.issue_from(mail(
                    "[Fluenough] Bug: x",
                    f"It shows twice\n\n{rule}\nA Learner\n+91 98765 43210"))
                self.assertIn("It shows twice", issue["body"])
                self.assertNotIn("A Learner", issue["body"])
                self.assertNotIn("98765", issue["body"])

    def _a_mail_app_advert_line_is_cut(self) -> None:
        for advert in ("Sent from my iPhone", "Get Outlook for Android"):
            with self.subTest(advert=advert):
                issue = mail_to_issues.issue_from(mail(
                    "[Fluenough] Bug: x",
                    f"It shows twice\n\n---\nKind: Bug\nScreen: /deck\n\n{advert}"))
                self.assertNotIn(advert, issue["body"])
                self.assertIn("Screen: /deck", issue["body"])

    def _an_address_anywhere_is_redacted(self) -> None:
        issue = mail_to_issues.issue_from(mail(
            "[Fluenough] Bug: from me@example.com",
            "Mail me at me@example.com or Ann <ann.b+x@mail.example.org>.\n"
            "On Mon, 5 Oct, Ann <ann@example.org> wrote:\n> it shows twice"))
        text = str(issue)
        for address in ("me@example.com", "ann.b+x@mail.example.org",
                        "ann@example.org"):
            self.assertNotIn(address, text)
        self.assertIn("[address removed]", issue["body"])
        self.assertIn("[address removed]", issue["title"])
        self.assertIn("it shows twice", issue["body"])

    def _the_apps_own_lines_are_kept(self) -> None:
        text = ("It shows twice\n\n---\nKind: Bug\nScreen: /deck\n"
                "Showing: Telugu unit 3")
        issue = mail_to_issues.issue_from(mail("[Fluenough] Bug: x", text))
        for line in ("Kind: Bug", "Screen: /deck", "Showing: Telugu unit 3"):
            self.assertIn(line, issue["body"])

    def _an_address_on_an_app_line_is_redacted(self) -> None:
        for line in ("Screen: me@example.com",
                     "Showing: mail me at me@example.com",
                     "Kind: me@example.com"):
            with self.subTest(line=line):
                issue = mail_to_issues.issue_from(mail(
                    "[Fluenough] Bug: x", f"It shows twice\n\n---\n{line}"))
                self.assertNotIn("me@example.com", issue["body"])
                self.assertIn(line.split(":")[0] + ":", issue["body"])
                self.assertIn("[address removed]", issue["body"])

    def _an_address_in_a_screen_subject_is_redacted(self) -> None:
        issue = mail_to_issues.issue_from(mail(
            "[Fluenough] Screen: me@example.com"))
        self.assertNotIn("me@example.com", str(issue))
        self.assertIn("[address removed]", issue["title"])

    def _non_ascii_addresses_are_redacted(self) -> None:
        for address in ("josé@example.com", "é@example.com", "ann@bücher.de",
                        "o'brien@example.com", "a&b@x.com"):
            with self.subTest(address=address):
                text = mail_to_issues.scrub(f"Mail {address} please")
                self.assertNotIn(address, text)
                self.assertEqual(text, "Mail [address removed] please")

    def _prose_with_an_at_sign_is_not_an_address(self) -> None:
        for text in ("a @ b", "thanks @aaronified for this", "at 5 @ home"):
            with self.subTest(text=text):
                self.assertEqual(mail_to_issues.scrub(text), text)

    def _a_normal_report_is_unchanged(self) -> None:
        text = "After Check the card shows twice.\n\n---\nKind: Bug\nScreen: /drill"
        self.assertEqual(mail_to_issues.scrub(text), text)
        issue = mail_to_issues.issue_from(mail("[Fluenough] Bug: x", text))
        self.assertIn(text, issue["body"])

    def test_the_public_issue_has_no_address_and_no_signature(self) -> None:
        cases = (
            self._a_signature_after_dash_dash_is_cut,
            self._a_mail_app_advert_line_is_cut,
            self._an_address_anywhere_is_redacted,
            self._the_apps_own_lines_are_kept,
            self._an_address_on_an_app_line_is_redacted,
            self._an_address_in_a_screen_subject_is_redacted,
            self._non_ascii_addresses_are_redacted,
            self._prose_with_an_at_sign_is_not_an_address,
            self._a_normal_report_is_unchanged,
        )
        for case in cases:
            with self.subTest(case.__name__.lstrip("_")):
                fresh = type(self)(case.__name__)
                fresh.setUp()
                try:
                    getattr(fresh, case.__name__)()
                finally:
                    fresh.doCleanups()


class ReviewIssueFrom(unittest.TestCase):
    def _a_review_mail_names_only_the_code_and_languages(self) -> None:
        issue = mail_to_issues.review_issue_from(review_mail(
            f"[Fluenough review] {CODE} (te)", [review_file()]))
        self.assertEqual(issue["title"], f"Review: {CODE} (te)")
        self.assertEqual(issue["labels"], ["review", "from-app", "lang: te"])
        self.assertIn(f"Rater code: {CODE}", issue["body"])
        self.assertIn("Language: te", issue["body"])
        for private in ("SECRET SUGGESTION", "As common", "te-family",
                        "te-0384", "reviewer@example.com", "A Reviewer",
                        "12 reviews", "review_test", "45-70%",
                        "31 questions"):
            self.assertNotIn(private, str(issue))


    def test_a_review_mail_names_only_the_code_and_languages(self) -> None:
        cases = (
            self._a_review_mail_names_only_the_code_and_languages,
        )
        for case in cases:
            with self.subTest(case.__name__.lstrip("_")):
                # Each case on a test of its own: its own setUp, cleanups.
                fresh = type(self)(case.__name__)
                fresh.setUp()
                try:
                    getattr(fresh, case.__name__)()
                finally:
                    fresh.doCleanups()


def record(code: str, address: str) -> bytes:
    """A rater record as the owner might leave one in the label."""
    message = email.message.EmailMessage()
    message["Subject"] = code
    message.set_content(address)
    return message.as_bytes()


class FakeImap:
    """Gmail over IMAP, as far as the tool uses it: the inbox, and the
    label of rater records, which APPEND adds to.

    [append_fails] answers APPEND with NO, and [append_raises] with BAD,
    which imaplib raises; the connection stays good after either.
    [drops_on_append] and [drops_on_label] drop the connection there, as a
    reset socket does: every command after it raises, LOGOUT too, as
    imaplib's does."""

    def __init__(self,
                 mails: list[email.message.EmailMessage | bytes],
                 raters: list[bytes] | None = None, *,
                 label: bool = True, append_fails: bool = False,
                 append_raises: bool = False, drops_on_append: bool = False,
                 drops_on_label: bool = False,
                 outside: dict[str, list] | None = None) -> None:
        # Mail outside the inbox, by Gmail folder, as a filter or Spam leaves it.
        self.outside = outside or {}
        self.mails = {str(i + 1).encode(): m for i, m in enumerate(mails)}
        self.raters = list(raters or [])
        self.label = label
        self.append_fails = append_fails
        self.append_raises = append_raises
        self.drops_on_append = drops_on_append
        self.drops_on_label = drops_on_label
        self.dropped = False
        self.selected = ""
        self.created: list[str] = []
        self.appended: list[tuple] = []
        self.labelled: list[bytes] = []
        self.searched: tuple = ()
        self.queries: list[str] = []
        self.logged_out = False

    def __call__(self, host: str) -> "FakeImap":
        assert host == "imap.gmail.com"
        return self

    def _alive(self) -> None:
        if self.dropped:
            raise imaplib.IMAP4.abort("socket error: EOF")

    def _drop(self) -> None:
        self.dropped = True
        raise imaplib.IMAP4.abort("socket error: [Errno 104] Connection "
                                  "reset by peer")

    def login(self, user: str, password: str) -> None:
        assert (user, password) == ("inbox@example.com", "app-password")

    def create(self, box: str):
        self._alive()
        assert box == "fluenough/raters"
        self.created.append(box)
        if not self.label:
            return "NO", [b"[CANNOT] cannot create"]
        return "NO", [b"[ALREADYEXISTS] Duplicate folder name"]

    def select(self, box: str, readonly: bool = False):
        self._alive()
        if box == "fluenough/raters":
            assert readonly, "the records are only read"
            if self.drops_on_label:
                self._drop()
            if not self.label:
                return "NO", [b"[NONEXISTENT] Unknown Mailbox"]
        elif box.strip('"') in self.outside:
            box = box.strip('"')
        elif box != "INBOX":
            return "NO", [b"[NONEXISTENT] Unknown Mailbox"]
        self.selected = box
        return "OK", [str(len(self._box())).encode() if box != "fluenough/raters"
                      else b"1"]

    def _box(self) -> dict:
        if self.selected == "fluenough/raters":
            return {str(i + 1).encode(): r for i, r in enumerate(self.raters)}
        if self.selected in self.outside:
            return {str(i + 1).encode(): m
                    for i, m in enumerate(self.outside[self.selected])}
        assert self.selected == "INBOX"
        return self.mails

    def search(self, charset, *criteria):
        self._alive()
        if self.selected == "fluenough/raters":
            assert criteria == ("ALL",)
        else:
            self.searched = criteria
            self.queries.append(criteria[-1])
        return "OK", [b" ".join(self._box())]

    def fetch(self, number: bytes, what: str):
        self._alive()
        assert what == "(BODY.PEEK[])", "reading must not mark mail read"
        found = self._box()[number]
        raw = found if isinstance(found, bytes) else found.as_bytes()
        return "OK", [(b"1 (BODY[] {n}", raw), b")"]

    def append(self, box: str, flags, date_time, message: bytes):
        self._alive()
        assert box == "fluenough/raters"
        if self.drops_on_append:
            self._drop()
        if self.append_raises:
            raise imaplib.IMAP4.error("APPEND command error: BAD [b'no']")
        if self.append_fails:
            return "NO", [b"[OVERQUOTA] no"]
        self.appended.append((flags, message))
        self.raters.append(message)
        return "OK", [b"APPEND completed"]

    def store(self, number: bytes, command: str, label: str) -> None:
        self._alive()
        assert self.selected == "INBOX"
        assert (command, label) == ("+X-GM-LABELS", "fluenough-filed")
        self.labelled.append(number)

    def logout(self) -> None:
        self.logged_out = True
        self._alive()


ENV = {"FEEDBACK_GMAIL_ADDRESS": "inbox@example.com",
       "FEEDBACK_GMAIL_APP_PASSWORD": "app-password"}


class Run(unittest.TestCase):
    def _reports_are_filed_once_and_other_mail_is_untouched(self) -> None:
        imap = FakeImap([mail("[Fluenough] Bug: one"), mail("Newsletter"),
                         mail("[Fluenough] Feature: two")])
        filed: list[dict] = []
        self.assertEqual(mail_to_issues.run(ENV, imap, filed.append), 2)
        self.assertEqual([i["title"] for i in filed], ["Bug: one", "Feature: two"])
        self.assertEqual(imap.labelled, [b"1", b"3"])
        self.assertTrue(all("-label:fluenough-filed" in q for q in imap.queries[:3]))
        self.assertTrue(imap.logged_out)


    def _support_mail_is_left_unfiled_and_unlabelled(self) -> None:
        imap = FakeImap([mail("[Fluenough] Support: help", body("Support")),
                         mail("[Fluenough] Bug: one", body("Bug"))])
        filed: list[dict] = []
        self.assertEqual(mail_to_issues.run(ENV, imap, filed.append), 1)
        self.assertEqual([i["title"] for i in filed], ["Bug: one"])
        self.assertEqual(imap.labelled, [b"2"])


    def test_reports_are_filed_once_and_support_mail_is_left_unfiled(self) -> None:
        cases = (
            self._reports_are_filed_once_and_other_mail_is_untouched,
            self._support_mail_is_left_unfiled_and_unlabelled,
        )
        for case in cases:
            with self.subTest(case.__name__.lstrip("_")):
                # Each case on a test of its own: its own setUp, cleanups.
                fresh = type(self)(case.__name__)
                fresh.setUp()
                try:
                    getattr(fresh, case.__name__)()
                finally:
                    fresh.doCleanups()


def review_from(sender: str, code: str = CODE) -> email.message.EmailMessage:
    return review_mail(f"[Fluenough review] {code} (te)",
                       [review_file(code)], sender=sender)


ADDRESS = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)*")


def addresses_in(imap: FakeImap) -> set[str]:
    """Every address [imap] holds: the senders of its mails, and the
    addresses in its records, the ones it was given and the ones written."""
    texts = []
    for found in imap.mails.values():
        raw = found if isinstance(found, bytes) else found.as_bytes()
        message = email.message_from_bytes(raw, policy=email.policy.default)
        texts.append(str(message.get("From", "")))
    for written in imap.raters:
        texts.append(email.message_from_bytes(
            written, policy=email.policy.default).get_content())
    return {found for text in texts for found in ADDRESS.findall(text)}


def without_sender(from_: str | None) -> email.message.EmailMessage:
    """A review mail whose From is [from_], or which has none."""
    message = review_from("unused@example.com")
    del message["From"]
    if from_ is not None:
        message["From"] = from_
    return message


def app_review_mail() -> email.message.EmailMessage:
    """The mail app 0.12.0 sends: two review files and a questions file,
    with the newer fields (lib/core/review/review_file.dart,
    questions_file.dart), under `[Fluenough review] CODE (bn, hi)`."""
    code = "FL-NDH5-ERWD-Q"

    def review(language: str, deck: str, count: int) -> dict:
        data = review_file(code, language, deck)
        data["app_version"] = "0.12.0"
        data["passed_facets"] = []
        data["signed_off"] = language == "hi"
        data["cards"] = [data["cards"][0] | {"card": f"{language}-{n:04d}"}
                         for n in range(count)]
        return data

    message = review_mail(
        f"[Fluenough review] {code} (bn, hi)",
        [review("bn", "bn-en-phrasebook", 2), review("hi", "hi-en-slang", 9)],
        sender="Owner.Name+fl@gmail.com",
        text=f"Reviews from Fluenough 0.12.0, reviewer code {code}.")
    questions = {"format": "fluenough-questions", "version": 1,
                 "rater_code": code, "language": "hi",
                 "app_version": "0.12.0", "made": "2026-11-22T03:55:00.000Z",
                 "answers": [{"card": "hi-0001", "point": "gloss",
                              "kind": "word", "answer": "yes"}]}
    message.add_attachment(json.dumps(questions).encode("utf-8"),
                           maintype="application", subtype="json",
                           filename="fluenough-questions-hi.json")
    return message


class AppReviewMail(unittest.TestCase):
    """The review mail of app 0.12.0, run through the tool with no bot."""

    def _run(self, imap: FakeImap) -> tuple[list[dict], str]:
        filed: list[dict] = []
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            mail_to_issues.run(ENV, imap, filed.append)
        return filed, out.getvalue()

    def test_with_no_bot_the_mail_is_filed_without_the_sender(self) -> None:
        imap = FakeImap([app_review_mail()])
        filed, log = self._run(imap)
        self.assertEqual(len(filed), 1)
        self.assertEqual(filed[0]["title"], "Review: FL-NDH5-ERWD-Q (bn, hi)")
        self.assertEqual(imap.labelled, [b"1"])
        self.assertNotIn("subject changed", filed[0]["labels"])
        self.assertNotIn("check the files", filed[0]["labels"])
        self.assertIn("Question answers: 1", filed[0]["body"])
        for private in ("gmail.com", "Owner", "SECRET SUGGESTION"):
            self.assertNotIn(private, str(filed[0]))
        self.assertNotIn("gmail.com", log)

    def test_the_log_says_why_review_mail_waits_with_no_bot(self) -> None:
        _, log = self._run(FakeImap([app_review_mail()]))
        self.assertIn("1 Fluenough mail(s) not filed yet", log)
        self.assertIn("No review bot:", log)
        self.assertIn("left for the bot", log)
        self.assertIn("wiki/Review-Bot-Setup.md", log)

    def test_each_search_term_is_asked_on_its_own(self) -> None:
        imap = FakeImap([app_review_mail()])
        self._run(imap)
        for term in mail_to_issues.SEARCH_TERMS:
            self.assertIn(f'"{term} -label:fluenough-filed"', imap.queries)
        self.assertFalse(any("{" in q for q in imap.queries))

    def test_mail_outside_the_inbox_is_counted_and_warned_about(self) -> None:
        imap = FakeImap([], outside={"[Gmail]/All Mail": [app_review_mail()],
                                     "[Gmail]/Spam": []})
        filed, log = self._run(imap)
        self.assertEqual(filed, [])
        self.assertIn("0 Fluenough mail(s) not filed yet", log)
        self.assertIn("1 in All Mail", log)
        self.assertNotIn("in Spam", log)
        self.assertEqual(imap.labelled, [])


if __name__ == "__main__":
    unittest.main()
