# Responsive redesign visual evidence

Flutter widget goldens captured by the redesign tests:

- `screenshots/home_390.png` — Home at 390×844, 1× text.
- `screenshots/review_390.png` — Plan Review at 390×844, 1× text.
- `screenshots/profile_320_2x.png` — Profile at 320×844, 2× text.
- `screenshots/visions_320_2x.png` — Visions at 320×844, 2× text.
- `screenshots/login_390.png` — Login at 390×844, 1× text.
- `screenshots/signup_390.png` — Sign-up at 390×844, 1× text.

The redesign goldens load bundled Nunito TTF weights through `FontLoader`. They
verify layout bounds, tab geometry, typography and screen composition in the
Flutter widget renderer, but are not substitutes for screenshots from a
running Android device. The combined journey exercises
Create → Review → Detail → completion → reflection → Profile → Visions with a
non-fixture vision title and target date, using fake repositories only.

Real browser screenshots were not captured: the available smoke scripts create
server-side account data, and no disposable QA backend was identified. An
Android emulator/device is also unavailable in this workspace. On a real phone,
check the app at default and largest supported text size, inspect keyboard
insets on Create and Reflection, verify Create/Log out icon actions at narrow
width, test talkback focus/labels and reduced motion, then compare visual colors
and Nunito rendering against the mock.

## Auth comparison with the Sign-up mock

- The shared mascot, heading/subtitle hierarchy, three fields, actions and
  spacing follow the mock. Login reuses the same frame and fields appropriate
  to its existing login flow; no separate Login mock is present.
- Remaining differences: Sign-up uses the neutral `Your name` placeholder
  instead of the mock's sample name; the shared primary button renders its
  label in uppercase (`CREATE ACCOUNT`) rather than title case; the field
  outline is the accessible dark control border rather than the mock's pale
  decorative `#E5E5E5` border. These preserve sample-data policy and R17's
  measured control contrast.
- The auth widget test exercises 320px width, 2× text and a 220px keyboard
  inset, then verifies the forms remain reachable without render exceptions.
