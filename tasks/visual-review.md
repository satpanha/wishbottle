# Responsive redesign visual evidence

Flutter widget goldens captured by `test/redesign/responsive_journey_test.dart`:

- `screenshots/home_390.png` — Home at 390×844, 1× text.
- `screenshots/review_390.png` — Plan Review at 390×844, 1× text.
- `screenshots/profile_320_2x.png` — Profile at 320×844, 2× text.
- `screenshots/visions_320_2x.png` — Visions at 320×844, 2× text.

The goldens verify layout bounds, tab geometry, and screen composition in the
Flutter widget renderer. They use Flutter's test font and are not substitutes
for screenshots from a running Android device. The combined journey exercises
Create → Review → Detail → completion → reflection → Profile → Visions with a
non-fixture vision title and target date, using fake repositories only.

Real browser screenshots were not captured: the available smoke scripts create
server-side account data, and no disposable QA backend was identified. An
Android emulator/device is also unavailable in this workspace. On a real phone,
check the app at default and largest supported text size, inspect keyboard
insets on Create and Reflection, verify Create/Log out icon actions at narrow
width, test talkback focus/labels and reduced motion, then compare visual colors
and Nunito rendering against the mock.
