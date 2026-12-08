Source spec: SPEC-ui-redesign.md

# Implementation plan: finish the Wish Bottle redesign

Status: approved — implementation complete; PM authorized presentation-only auth work on 2026-12-08.

## Starting point and approach

Audit: tasks/audit.md. Branch `ui-redesign`, starting HEAD `0e88195`; the working
tree already contains uncommitted shared visual components, fonts and test-label
updates. No earlier spec/plan existed. Preserve those edits and adopt them in
their owning task; do not represent them as newly built by this mission.
Baseline: analysis clean, 160 Flutter tests pass, npm audit reports zero findings,
and backend/ matches local main (`d30f0e9`). Runtime visual quality is unverified.

Use existing Flutter/Riverpod MVVM, repository interfaces and DI exports. Reuse
the Home snapshot for Visions rather than creating another network/repository
path. Keep auth redirects, detail completion entry and plan-review navigation
observers intact. Reuse shared visual components instead of redesigning each
screen independently. Apply web-oriented skills to Flutter principles only.

## Order and dependencies

| Task | Outcome | Depends on |
| --- | --- | --- |
| R01 | Adopt and verify palette, typography and global theme | approval |
| R02 | Verify bundled Nunito and license registration | R01 |
| R03 | Verify shared buttons and existing label-test migration | R01 |
| R04 | Verify reusable fields/cards/pills/headers/navigation component | R01, R03 |
| R05 | Verify existing bottle artwork and completion animation | R01, R04 |
| R06 | Wire three tabs and a real Visions destination | R04 |
| R07 | Finish Home header and first-bottle state | R05, R06 |
| R08 | Finish populated Home bottles and Today rows | R07 |
| R09 | Finish Create Vision form | R04, R05 |
| R10 | Finish Plan Review and editing presentation | R09 |
| R11 | Finish Vision Detail and replan/share presentation | R05, R10 |
| R12 | Finish reflection and celebration presentation | R11 |
| R13 | Finish Profile identity, XP and streak layout | R06 |
| R14 | Finish badges and reminder grouping | R13 |
| R15 | Finish login/sign-up presentation within the explicit PM scope | R04, R05, PM authorization received |
| R16 | Unify loading, empty and safe error states | R06–R15 |
| R17 | Remediate shared semantics, contrast and focus | R16 |
| R18 | Honor reduced motion through completion and navigation | R12, R17 |
| R19 | Verify cross-screen responsive/data flows and runtime visuals | R18 |
| R20 | Final review, scoped fixes and debug APK evidence | R19 |

Tasks run sequentially; no delegation or separate worktrees are needed. The PM
has requested continuous execution after approval, so checkpoints record results
without asking for permission unless a mission stop condition occurs.

## Task mechanics

tasks/todo.md defines each task's May change paths, acceptance and focused tests.
Every task may also update its own checklist/evidence there. Every new Dart file
is formatted. Existing pure styling/assets can be adopted without inventing a
behavioral RED test; changed behavior requires a failing regression test first.
Run `flutter analyze` and `flutter test` from app/ for each task, then review its
diff, stage explicit task paths and commit locally once. No `git add .` or `-a`.
Do not include .abide/, backend/ or unrelated edits in UI task commits.

Keep normal implementation slices at about 3–5 source/test files. R02 includes
the existing six-file font asset bundle; R03 includes the existing mechanical
button-label test migration across features. These are adoption tasks, not
permission to bundle new unrelated behavior. Preserve their existing assertions.
For other tasks, split additional work into a named small subtask in todo before
editing if a verified finding needs more files; keep the approved scope intact.

Planning documents are currently uncommitted because BUILD is gated. Include
this spec, plan, todo and audit in the first approved task commit. Later evidence
goes in tasks/review.md. Do not modify existing approved text without PM consent;
append task evidence or clarify implementation details within its accepted scope.

## Checkpoints and evidence

- After R03/R05: local fonts, theme, component interaction and bottle regressions.
- After R06/R08: tabs, real lists, Today completion and Back lifecycle regressions.
- After R10/R12: create/review/edit/detail/reflection/celebration regressions.
- After R14/R16: Profile, reminders, auth scope decision and async state recovery.
- After R18/R20: semantics, responsive layouts, reduced motion, final review/APK.

Each screen task tests normal and long content at narrow widths and 2× text.
R19 checks the combined journey and captures runtime evidence, using existing
browser harnesses only when available; native phone checks remain manual.

## Risks and decisions

| Risk | Mitigation |
| --- | --- |
| Auth scope contradicts styling request | PM authorized presentation-only R15 on 2026-12-08; keep auth behavior and wiring untouched. |
| Working tree contains prior work | Stage by task; compare against starting diff and never discard edits. |
| Mock omits real populated states | Preserve SPEC bottles/Today; use state-backed Visions cards, no fake progression locks. |
| Pale mock colors miss contrast | Semantic darker control/icon/focus roles in core/theme; retain pale decoration. |
| Global uppercase buttons affect many tests | Existing migration is mechanical; retain all request/state assertions. |
| Tab route changes break completion lifecycle | Keep existing routes/observer identities and run navigation regression suites. |
| Large text or keyboard hides content | Scrollable forms/sheets, adaptive grids/Wrap, explicit viewport and inset tests. |
| Toolchain/network/device unavailable | Follow escalation rules; no substitute toolchains; record exact PM commands and untested gates. |
| Abide calibration cannot authenticate | Validation passed; calibration attempted and blocked by missing key; do not change secrets. |

## Approval and release boundaries

The PM approved SPEC-ui-redesign.md and tasks/todo.md, then authorized R15
presentation-only changes on 2026-12-08. No auth behavior/API/backend changes
were required.
Shipping here means local task commits and verified debug APK, not production
deployment. Phone checks and command evidence are listed in tasks/review.md at
R20. A PM can later revert a specific task commit; this agent never resets.

## PM follow-up: responsive cards and badge fidelity

Presentation/tests only on `ui-redesign`; local commits, no push.
1. Add failing geometry tests: Profile streaks and Visions bottle/summary beside
   each other at 390×844/1×, stacked at 320px or large text; whole-word wrapping.
2. Restore Badges heading and three round columns at normal text; fewer columns
   at large text with complete earned/locked semantics.
3. Split named helpers; inspect changed Dart functions (≤25 lines/files ≤200).
4. Regenerate/inspect screenshots, correct visual-review differences, run
   analysis/full tests/audit, review and commit locally.

Acceptance and file scope are recorded in the follow-up section of todo.md.
