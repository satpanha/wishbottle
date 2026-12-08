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

## Remaining differences from the supplied mocks

- Mock values are samples. The captures intentionally show fixture-backed
  `Kind`, `Learn`, XP, streaks, dates and progress instead of the mock's sample
  name, goal, date and counts. Production values come from app state.
- Empty Home uses the same purple first-bottle card and action, but its body copy
  adds “Your first bottle starts with a wish.” The mock only shows “A small goal
  is a lovely place to begin.” Home also retains its real Today section and
  bottom tabs; the mock's sample date/counts are not fixed in the app.
- Create Vision follows the mock's bottle intro, fields and suggestion chips.
  The shared primary action is uppercase (“MAKE MY PLAN”) while the mock uses
  title case, and the semantic field outlines are darker than the mock's pale
  decorative border for contrast.
- Profile follows the mock's identity, XP, streak and badge hierarchy. It keeps
  the app's back affordance and logout/reminder controls; the mock shows neither
  the back affordance nor all of the scrollable settings content in its viewport.
- Sign-up keeps the neutral “Your name” placeholder rather than the mock's
  sample name. Shared buttons use uppercase labels (including the secondary
  action) while the mock uses title case. Field outlines are darker than the
  mock's pale decorative border for contrast.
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
