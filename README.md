# teller-cash-reconciliation

Reconciles a branch's teller drawers at the end of a shift: what the system says
should be in the drawer, what the teller counted, and whether the two agree
closely enough to sign the day off.

## Status

The rules are covered by 16 unit tests that pass with the plain Dart SDK, and
the Flutter app on top of them is built and runs: the drawers screen and the
count screen below were built and opened in a browser from this source.

## What works now

- The expected figure of a drawer: the float it started with, plus every receipt
  and less every payment posted to it
- The counted figure from a count entered against the branch's denominations,
  each line count times value, to two places
- The difference, counted less expected: positive is over, negative is short
- A tolerance per branch: inside it a drawer signs off as it stands, outside it
  the drawer cannot be signed off until a note explains the difference
- A signed off drawer cannot be signed off a second time, so the count that was
  accepted stays the one on the record
- A signed off drawer can be reopened with a reason, which clears the sign-off
  and keeps the reason on the drawer for an auditor
- The day as a CSV for the cash office: one line per drawer with the expected
  figure, the count, the difference and who signed it off, then the branch total
- The day closes only when every drawer is counted and signed off, and the
  drawers still open are named, because a drawer left open is cash nobody has
  vouched for
- The branch day: the drawers still open, those signed off, how many are counted,
  the differences added up with over and short cancelling, and the drawers that
  still need a note

## The app

Three screens so far:

- **Drawers** lists the tellers of the day with the figure the system expects,
  whether the drawer has been counted, and its difference once it has, plus the
  line that says how many drawers are still open and whether the day can close.
- **Count** is the count of one drawer: a line for each note and coin, the
  count stepping up and down, the total building as it goes, the difference
  against the expected figure in red when it is outside the tolerance, a note
  for that difference, and the sign off held back until the drawer can take it.

- The day is kept in the browser, so a count entered before a reload or a
  closed tab is still there when the app is opened again. A saved day that
  cannot be read is dropped rather than half loaded.
- **Day close** gathers the day: every drawer with its difference, the
  differences added up, the day as a CSV with a copy button, and the close
  button held back until every drawer is signed off.

## Run the app

```
flutter pub get
flutter create --platforms=web .
flutter run -d chrome
```

## What is planned

- The screens: drawers, the denomination count grid, the differences list and the
  day close
- Keeping the day between sessions, and a CSV of the day for the cash office

## Run the tests

```
dart pub get
dart test
```
