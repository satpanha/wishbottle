# Responsive redesign visual review

All Flutter widget screenshots use the bundled Nunito TTF weights and the
bundled MaterialIcons font. The captures use fixture repositories and the
Flutter widget renderer; values shown are not live user data.

## Screenshot inventory

- `screenshots/home_390.png` — populated Home, 390×844, 1× text.
- `screenshots/home_empty_390.png` — empty Home, 390×844, 1× text.
- `screenshots/create_390.png` — Create Vision, 390×844, 1× text.
- `screenshots/review_390.png` — Plan Review, 390×844, 1× text.
- `screenshots/detail_390.png` — Vision Detail, 390×844, 1× text.
- `screenshots/profile_390.png` — Profile, 390×844, 1× text.
- `screenshots/visions_390.png` — Visions, 390×844, 1× text.
- `screenshots/profile_320.png` — Profile, 320×844, 1× text.
- `screenshots/visions_320.png` — Visions, 320×844, 1× text.
- `screenshots/profile_320_2x.png` — Profile, 320×844, 2× text.
- `screenshots/visions_320_2x.png` — Visions, 320×844, 2× text.
- `screenshots/login_390.png` — Login, 390×844, 1× text.
- `screenshots/signup_390.png` — Sign-up, 390×844, 1× text.

Golden tests load Nunito and MaterialIcons from app assets before capture. The
responsive journey covers a real-data-shaped fixture through Create, Review,
Detail, completion, reflection, Profile and Visions. It also checks 320×844 at
2× text and verifies that streak labels, tab names and the vision title do not
split mid-word. The auth layout tests check 390×844 button placement and the
small-screen keyboard case. These widget captures do not replace device
screenshots or assistive technology checks.

Card geometry tests separately exercise 320px, 360px and 390px at 1×/2× text
using bundled fonts. Streak cards and Visions bottle/summary pairs stay beside
each other at 360px/390px at 1×, and stack at 320px or large text. Badge tests
check three 64px circles per row at normal text, reduced columns at 2×,
whole-word labels, and one semantics node per badge with title/status/date.

The supplied Create and Sign-up mock CSS uses `text-transform:uppercase` for
primary and secondary actions. The app's uppercase buttons match that styling.

## Remaining differences from the supplied mocks

- Mock values are samples. The captures intentionally show fixture-backed
  `Kind`, `Learn`, XP, streaks, dates and progress instead of the mock's sample
  name, goal, date and counts. Production values come from app state.
- Empty Home uses the same purple first-bottle card and action, but its body copy
  adds “Your first bottle starts with a wish.” The mock only shows “A small goal
  is a lovely place to begin.” Home also retains its real Today section and
  bottom tabs; the mock's sample date/counts are not fixed in the app.
- Create Vision follows the mock's bottle intro, fields and suggestion chips;
  semantic field outlines are darker than the mock's pale decorative border
  for contrast.
- Profile keeps a back/title app bar and an outlined identity/XP card. The mock
  has no app bar or identity card border, places Level beside the avatar and XP
  labels above the bar; the app places Level and XP text below the name/bar.
  The paired streak cards use icons above 24px values, rather than the mock's
  icons beside 18px values; both app streak icons are flames, while the mock's
  longest-streak icon is a star. This increases vertical space and pushes the
  reminder settings further down the scrollable viewport. Logout remains
  available below the reminder controls and is absent from the mock.
- Profile's Badges heading, three normal-text columns and 64px round locked
  badges now follow the mock. The app adds visible earned dates/locked text,
  darker lock icons for contrast, and gold earned badges with catalog icons;
  the supplied mock shows all six locked with titles only. Badge title weight
  is 700 rather than the mock's 800. Large text reduces columns for readability.
- Sign-up keeps the neutral “Your name” placeholder rather than the mock's
  sample name. Field outlines are darker than the mock's pale decorative
  border for contrast.
- Shared bottle artwork is painted in Flutter, and icons/switches use Material
  widgets rather than the mock's inline SVGs/CSS; their shapes and spacing
  remain different. Flutter's font rasterization and control metrics also
  differ from the browser-rendered mock.
- Login has no separate supplied mock and reuses the Sign-up frame with the
  existing login fields and labels. Vision Detail, Plan Review, the Visions tab,
  celebration and reflection also have no direct screen mock; they use the
  shared theme and components.

The Home top bar was removed after verifying that empty Home still reaches
Create via “MAKE A WISH”, populated accounts reach Create from the Visions tab,
and Profile retains Logout. The Home screen therefore follows the mock's
top-edge stat chips without losing any action.

## Manual device checks

No Android emulator/device is available in this workspace. On a real phone,
check 320px/360px layouts, default and largest supported text, keyboard insets
on Login, Sign-up, Create and Reflection, and that footer actions remain
reachable while scrolling. Also verify TalkBack focus order/labels, focus return
after sheets/dialogs, reduced motion, and actual Nunito/icon rendering.

## Follow-up review evidence — 2026-12-08

DEFINE/PLAN: PM's four requested fixes are recorded in tasks/plan.md and
tasks/todo.md. Assumptions: the existing 360px threshold applies to viewport
width; large text means 14px scaled beyond 20px. Visions' horizontal layout
means bottle beside its summary. Native TalkBack remains a manual device gate.

BUILD: shared responsive presentation decisions; round badge layout and complete
semantics; smaller test helpers. No API, model, repository, ViewModel, package,
auth behavior or backend edits. Rollback: revert the local follow-up commits.

Files changed/created:
- `app/lib/core/theme/app_tokens.dart`
- `app/lib/core/widgets/responsive_layout.dart` (new)
- `app/lib/features/profile/presentation/widgets/profile_streaks.dart`
- `app/lib/features/profile/presentation/widgets/profile_badge_grid.dart`
- `app/lib/features/vision/presentation/views/visions_view.dart`
- `app/test/profile/badge_layout_test.dart`
- `app/test/theme/button_test.dart`
- `app/test/complete/reduced_motion_test.dart`
- `app/test/redesign/card_layout_test.dart` (new)
- `app/test/redesign/layout_test_helpers.dart` (new)
- `app/test/redesign/responsive_journey_test.dart`
- `app/test/redesign/review_screenshots_test.dart`
- `tasks/plan.md`, `tasks/todo.md`, `tasks/visual-review.md`
- `tasks/screenshots/profile_390.png` (regenerated)
- `tasks/screenshots/{profile_320,visions_320,visions_390}.png` (new)

All 13 screenshot artifacts were regenerated. The other nine existing PNGs
remain byte-identical. Profile/Visions at 390px/1×, 320px/1× and 320px/2× were
visually inspected. Their PNG dimensions match the inventory.

VERIFY commands, run from `app/` unless noted:
- `flutter test test/redesign/card_layout_test.dart`: original layout RED,
  4 passed / 2 failed (360px and 390px/1× incorrectly stacked).
- `flutter test test/profile/badge_layout_test.dart`: original badge RED,
  1 passed / 4 failed (heading, columns and semantics).
- `flutter test test/redesign/card_layout_test.dart test/profile/badge_layout_test.dart test/profile/profile_view_test.dart`:
  16 passed / 1 failed; semantics test exposed merged badge labels, repaired
  with separate semantics containers.
- `flutter test test/profile/badge_layout_test.dart test/theme/button_test.dart test/complete/reduced_motion_test.dart`:
  final 10 passed; an earlier run caught semantics handle cleanup in the test,
  repaired with `try/finally`.
- `flutter test --update-goldens test/redesign`: 15 passed; regenerated captures.
- `flutter test`: all 226 passed.
- `flutter analyze`: final no issues; initial run found three stale imports
  after helper extraction, removed before the clean run.
- `npm audit --json` (from `backend/`): zero vulnerabilities, 253 dependencies.
- `git diff --check` (root): clean.
- `git diff -- backend app/pubspec.yaml app/pubspec.lock SPEC.md` (root): empty.
- Inline `python3 -` checks (root): all changed Dart functions ≤25 lines and
  files ≤200; PNG header dimensions match 320×844 or 390×844.

Formatting used `dart format` on the twelve changed Dart files; the subsequent
check was:

```sh
dart format --output=none --set-exit-if-changed \
  lib/core/theme/app_tokens.dart lib/core/widgets/responsive_layout.dart \
  lib/features/profile/presentation/widgets/profile_streaks.dart \
  lib/features/profile/presentation/widgets/profile_badge_grid.dart \
  lib/features/vision/presentation/views/visions_view.dart \
  test/profile/badge_layout_test.dart test/theme/button_test.dart \
  test/complete/reduced_motion_test.dart test/redesign/layout_test_helpers.dart \
  test/redesign/card_layout_test.dart test/redesign/responsive_journey_test.dart \
  test/redesign/review_screenshots_test.dart
```

REVIEW: source, geometry, whole-word wrapping, semantics, contrast and scope
reviewed. Longest functions: `ProfileStreaks._cards` and reduced-motion test
`_complete`, 22 lines each. Longest changed Dart file: `badge_layout_test.dart`,
176 lines. Requested helpers: `_columns` 19, `_pumpLongProfile` 16, button `_pump`
10, reduced-motion `_tabs` 18, `_checkTabs` 6 and `ProfileBadgeGrid._tile` 7 lines.

OWASP self-check (project's A01–A10 numbering; scoped to this presentation diff):
- A01 — N/A: `visions_view.dart` preserves the existing route action and state source.
- A02 — Pass: `profile_badge_grid.dart` renders badge data; adds no secrets/storage.
- A03 — N/A: `responsive_layout.dart` reads layout state; no SQL or request inputs.
- A04 — N/A: `profile_streaks.dart` changes layout only; no server limit changes.
- A05 — N/A: `app_tokens.dart` adds layout constants; no security configuration changes.
- A06 — Pass: `backend/package-lock.json` unchanged; npm audit reports zero vulnerabilities.
- A07 — N/A: `visions_view.dart` retains existing navigation; no authentication changes.
- A08 — Pass: `profile_badge_grid.dart` renders existing immutable badge state; no writes.
- A09 — Pass: `responsive_layout.dart` and badge presentation add no logging.
- A10 — N/A: `profile_badge_grid.dart` adds no URL or network fetches.

No failing checks remain. Native device/TalkBack checks remain untested; use `cd app && flutter run`
on a connected Android device and inspect badge focus order and announcements.

Final review checks:
- `flutter test test/redesign/card_layout_test.dart --plain-name 'cards at 390.0px and 1.0x text'`:
  deliberately inverted Visions condition failed at `_vision`, as expected.
  Source restored exactly. An earlier Python-subprocess attempt was blocked by
  Snap process tracking; the direct escalated Flutter command produced this
  assertion failure and required no substitute toolchain.
- `flutter test test/redesign/card_layout_test.dart test/profile/badge_layout_test.dart`:
  all 11 passed after restoration and retaining the 320×568/2× badge regression.
- Branch-wide presentation/test length scan (`git diff main --name-only` plus
  new files): no additional function/file length violations.
- SHIP: local helper-refactor and responsive-presentation commits on
  `ui-redesign`; no push. Full suite: 226 passed; analysis: no issues.
