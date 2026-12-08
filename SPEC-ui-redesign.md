# Spec Delta: Wish Bottle UI Redesign — V1

Status: implementation complete; auth presentation-only scope approved 2026-12-08; final Flutter verification passed

## Objective and authority

Finish the Flutter redesign on `ui-redesign` by reusing the existing implementation.
The audience and encouraging, non-judgmental tone come from SPEC.md §1.
AGENTS.md and SPEC.md remain authoritative; this delta changes presentation only.
Read alongside tasks/audit.md, which records the actual starting tree and checks.
No existing redesign spec or tasks directory was present at audit time.

## Scope and assumptions

- Work is limited to app/, tasks/ and this file. The mandatory Abide rubric is
  generated separately in .abide/rubric.json and excluded from UI task commits.
- Preserve the existing uncommitted redesign work; review and commit it only in
  the task that owns it. Never discard changes, rebuild functioning flows or push.
- Four supplied mocks define visual direction, not new game rules or sample data.
- Nunito is already local in this working tree. Do not add google_fonts or replace
  the font assets merely because the mission mentions an earlier implementation.
- Keep existing repositories, ViewModels, dependency injection and route/session
  behavior. The Visions tab can use the existing Home snapshot and ViewModel.
- Login and Sign-up presentation is in scope following PM authorization on 2026-12-08; auth behavior and wiring remain unchanged.

## Screen comparison and required delta

Mock files are under docs/design/unpacked/; template.html lists their names.
The following comparison is based on decoded HTML and app source inspection,
not a completed screenshot comparison or phone run.

| Screen / reference | Current implementation | Required outcome |
| --- | --- | --- |
| Home / a468900d-e6b1-4fc5-80f1-9ba808c3c3eb.html | Real greeting, streak/level chips, horizontal bottles, Today rows, retry and refresh exist. Old AppBar/layout; no XP pill, purple empty hero or bottom tabs. | Mock hierarchy: stat pills, heavy greeting, purple first-bottle CTA when empty, Today section and shared tabs. Retain real bottles and completable Today items. |
| Create / e15e5935-551b-4360-affb-45bc0c32b090.html | Validated title/description/ISO date, pending/error states and navigation to saved review work. Shared fields/button inherit draft theme. | Bottle-and-message introduction, outlined form, example-title chips and prominent plan CTA; scrolling remains usable with keyboard. |
| Profile / 9588d3c9-a7c3-434b-9ecd-18009547e065.html | Real user/XP/streaks, badge catalog, reminder controls and logout exist in a plain list. | Initial avatar, real name/level, gold XP bar, paired streak cards, compact responsive badge grid, grouped reminders and Profile-selected tabs. Keep logout reachable. |
| Sign up / 1df70996-06d2-4468-a297-13b154d81a89.html | Shared AuthForm validates and submits correctly; plain drop icon and text switch. | Shared bottle mascot/auth frame, heavy heading, existing three fields, primary create and outlined login switch. Implemented without auth behavior changes; residual copy/casing and border contrast differences are listed in `tasks/visual-review.md`. |

Screens without mocks inherit the same typography, surfaces, controls and spacing:

| Screen / widget | Existing behavior to preserve | Presentation delta |
| --- | --- | --- |
| Login / shared AuthForm | Validation, password concealment, autofill, generic errors, busy guard and login/register switching | Same auth frame as Sign-up using the shared mascot, theme typography, and primary/secondary controls. |
| Visions tab / currently absent | Existing HomeState lists authoritative VisionSummary records | Add `/visions` list with create CTA, real titles/status/counts, detail navigation, refresh, loading/error/empty states. No new endpoint or fabricated progress. |
| Plan review / PlanReviewView, PlanTree, PlanEntryDialog | Feasibility, suggested dates, expand/edit/delete, saved drafts/retry, Looks good and existing Back behavior | Outlined feasibility/mission cards, clear hierarchy, themed edit dialogs and consistent actions. |
| Vision detail / VisionDetailView, CompletablePlan, VisionActions | Bottle progress, completion, replan conditions/conflicts and full-bottle sharing | Large bottle with legible progress, outlined mission/activity cards and kind replan treatment. |
| Celebration / current AlertDialog and CelebrationBadges | Existing level/full/badge triggers and sharing eligibility | Reusable themed celebration content with accessible title, earned badges and clear dismissal. |
| Reflection / ReflectionSheet | Server encouragement/prompt, optional 1–1000 characters, Save/Skip, failure retention and pending guards | Rounded sheet, consistent fields/buttons, readable errors and keyboard-safe scrolling. |

## Visual system

- Reuse AppColors, AppTextStyles, AppSpacing/AppRadii/AppSizes, AppShadows,
  AppCard, AppPill, SectionHeader, PrimaryButton, AppTextField and BottleArt.
- Nunito weights 400/600/700/800/900 load entirely from bundled TTFs. Preserve
  assets/fonts/OFL.txt and LicenseRegistry registration; verify family/weights.
- White surfaces, purple primary (#6B4EE6), darker purple (#4B32B8), rounded
  outlined cards, bold type and hard offset shadows follow the supplied CSS.
- All literal UI colors and color parsing remain in core/theme. Use data-supplied
  bottle colors through the existing parser; tests may contain fixture colors.
- Keep pale borders for decoration. Provide stronger semantic control boundaries,
  focus and informative icon colors where the mock colors fail contrast.
- Keep button minimum height 52 and at least 48 logical pixels for interactive
  targets on Flutter phones. Let controls grow vertically with text.
- No new packages, image generation, illustration downloads or runtime font fetches.

## Data and interaction contract

- Greeting/name/initial, XP/level, streaks, dates, counts, badges, bottle fill,
  reminder setting and plan text come from existing app state and API responses.
- Never ship the mock's Sat Panha, 2026-12-04, 0/100 or fake progress as real data.
  Example-title chips are explicit suggestions and only fill editable title text.
- Empty Home's Make a wish and decorative Start here treatment lead to creation.
  Locked path nodes are decorative only: no new gating, ordered completion rule
  or fake locked activities. They must not appear as unlabeled controls.
- Home keeps SPEC.md's horizontal bottles and Today check controls for populated
  accounts; the empty mock does not replace these with an invented game map.
- Preserve completion ordering and authoritative XP/bottle/streak updates. Saving
  or skipping reflection and celebration must still return to refreshed state.
- Tabs identify Home, Visions and Profile, expose selected semantics and stay
  available on those three destinations. Existing detail/review paths and Back
  lifecycle tests remain valid. Do not modify authRedirect/session rules.

## State, layout and accessibility acceptance

- Loading states identify the operation; pending actions cannot submit twice.
- Errors are safe, readable and announced; retry preserves drafts where it does
  today. Empty collections use kind copy and an applicable next action.
- Verify 320×568, 360×800 and mock-sized 390×844 logical viewports, plus a wider
  layout; test 1.0× and 2.0× text with long names/titles, empty and populated data.
- No overflow, clipped actions or lost content; use scrolling, Wrap/Flexible and
  adaptive grids. Keep form actions reachable with the software keyboard open.
- Text contrast ≥4.5:1, large text ≥3:1, essential UI/focus indicators ≥3:1.
  Do not use color alone for earned/locked/completed/error/selected state.
- Fields have associated semantics; buttons expose action names, busy/disabled
  state; decorative mascots are excluded and real bottles expose ball counts.
- Check focus order, keyboard activation, sheet/dialog dismissal and focus return.
  Respect MediaQuery.disableAnimations without suppressing completion results.
- TalkBack/VoiceOver and native keyboard/share/notification checks are manual
  release gates; automated widget checks alone do not certify accessibility.

## Structure, style and testing

Production code stays in app/lib/core/{theme,widgets,routing} and existing feature
presentation folders. Use existing app/test helpers/fake repositories; new tests
belong beside their feature or under app/test/redesign/. No new data/API layer.
Functions remain ≤25 lines; code files target ≤200 and never exceed 250 lines.
Extract focused UI widgets when needed; keep business decisions in ViewModels.

Representative existing style:

```dart
PrimaryButton(
  label: 'Make my plan',
  isLoading: state.isLoading,
  onPressed: _submit,
)
```

Commands from app/: `dart format <task Dart files>`, `flutter analyze`,
`flutter test <focused_test.dart>`, `flutter test`, `flutter build apk --debug`.
From root: `git diff --check`, `git diff main -- backend/`;
from backend/: `npm audit --json` (read-only audit; do not fix dependencies).
Run the failing focused test before changing behavior, then the passing test;
analysis and the full suite gate every task commit. Keep existing behavioral
assertions when adapting labels/layout. Add semantics/layout/reduced-motion tests
where relevant and compare runtime screenshots with all four mock references.

## Boundaries and ship gate

Always: audit before changing, reuse components, stage only the task's files,
tick its acceptance checklist only after evidence, and commit once per task.
Ask/stop: unresolved specification, changes to auth behavior/secrets/API/backend,
or failure without a clear fix after @debugging-and-error-recovery.
Never: modify SPEC.md, change game rules, push, merge, rebase, reset, weaken checks
or replace blocked tooling with temporary toolchains.

Final review uses @code-review-and-quality, @accessibility-engineering and
@security-and-hardening with the AGENTS.md A01–A10 mapping. Fix Critical/High
findings in scope; stop on prohibited areas. Record `flutter analyze`,
`flutter test`, `flutter build apk --debug`, backend diff and audit output.
Document phone checks and remaining limitations in tasks/review.md.
Rollback is a PM-operated revert of the affected local task commit after approval;
this agent never resets, rebases or pushes. No feature flag is necessary for a
presentation-only change preserving the existing contract.

## Open question and deferred scope

PM authorized presentation-only edits to Login and Sign-up on 2026-12-08; R15 is complete.
Auth state, ViewModel, data/domain, token storage, interceptor, router, and
validation rules remain out of scope.

Deferred: new game-map progression, new APIs, auth changes, backend fixes, new
settings/features, production signing/deployment and live paid AI verification.
