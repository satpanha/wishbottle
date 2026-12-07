# Redesign audit and baseline

Status: DEFINE and PLAN complete for PM review; BUILD not started.
Date: 2026-12-07. Checkout: ui-redesign, HEAD 0e88195, local main d30f0e9.
This evidence describes the existing dirty working tree, not a clean commit.

## Sources inspected

Read AGENTS.md, SPEC.md fully, T10_REPORT.md fully, TASKS.md, README.md,
app/pubspec.yaml, app/analysis_options.yaml, backend/package.json/tsconfig.json/
vitest.config.ts and docs/design/unpacked/template.html. Decoded all four screen
HTML templates from the JSON bundler scripts to inspect layout, CSS and content;
no assets or executable scripts from the mock were run.
Instruction-file search found only root AGENTS.md, no nested overrides,
CLAUDE.md, .cursorrules or CONTRIBUTING.md. No existing SPEC-ui-redesign.md or
tasks/ plan was present. No project instruction file was modified.

Applied @using-agent-skills, @abide-compile, @spec-driven-development,
@planning-and-task-breakdown and @test-driven-development for baseline checks;
@code-review-and-quality, @accessibility-engineering and @security-and-hardening
for source/test review and risk identification. Remaining BUILD skills are
installed and must be loaded when BUILD starts; this audit is not final review.

## Existing work preserved

Modified production paths at entry:
- app/lib/core/theme/app_theme.dart
- app/lib/core/widgets/{app_text_field,primary_button}.dart
- app/lib/features/home/presentation/widgets/bottle_widget.dart
- app/lib/main.dart, app/lib/widgets/ball_drop_bottle.dart, app/pubspec.yaml

Modified tests at entry (uppercase PrimaryButton selectors; assertions retained):
- app/test/widget_test.dart
- app/test/complete/completion_flow_test.dart
- app/test/profile/profile_flow_test.dart
- app/test/navigation/{home_bottle_navigation,today_completion_navigation,
  today_navigation_lifecycle}_test.dart
- app/test/vision/{edit_draft,fractional_create_flow,looks_good,target_date_error,
  vision_flow}_test.dart

Untracked app paths at entry:
- app/assets/fonts/: five Nunito TTFs plus OFL.txt
- app/lib/core/theme/{app_colors,app_shadows,app_text_styles,app_tokens,font_license}.dart
- app/lib/core/widgets/{app_bottom_nav,app_card,app_pill,bottle_art,section_header}.dart
- app/test/theme/app_theme_test.dart

.abide/ was already untracked with compile-skill.md and events.jsonl. The mandatory
rubric was generated there; never fold that directory into a UI task commit.
No app source or existing test was edited in this planning turn.

## Findings and decisions

1. Shared draft components exist but screens still mostly use previous layouts.
   Home/Profile lack bottom tabs; AppBottomNav only has component-test usage.
   Router has no Visions list destination. Reuse Home snapshot rather than add API.
2. Local fonts already exist: pubspec declares 400/600/700/800/900; main registers
   OFL via font_license.dart. `file` identifies five TrueType files. Font name/
   weight metadata and offline runtime rendering still need R02 verification.
3. `rg` found no GoogleFonts/google_fonts references in app/lib or pubspec files,
   no sample Sat Panha/2026-12-04 in app/lib, and color constructors only in theme.
   No broad color replacement or font package migration is justified.
4. Preserve existing create/review/edit/completion/reflection/replan/share and
   reminder behavior and tests. The six screens absent from mocks need matching
   presentation, not new business logic. Home's fake locked path cannot become a
   progression rule because SPEC.md permits independent activity completion.
5. AuthForm presentation edits conflict with the mission's auth stop rule unless
   PM explicitly permits them. A clarification was requested; R15 remains gated.
6. Static mock color calculations: white/purple 5.44:1; muted ink/white 5.33:1;
   sky/white 2.44:1; pale border/field fill 1.18:1; disabled gray/pale gray 2.74:1.
   Low decorative/disabled contrast is not automatically an accessibility defect.
   Essential icons and control boundaries need semantic darker roles and testing.
7. AppBottomNav always uses a 200ms animation and detail explicitly animates
   scrolling/drop; no MediaQuery.disableAnimations check is present there.
   R18 must prove a complete reduced-motion flow, not merely shorten one timer.
8. Existing shared-widget methods need a line-cap check during adoption (e.g.
   AppTextField.build is visibly larger than 25 lines). Flutter analyze does not
   enforce the project's 25-line function cap. Extract focused helpers in scope.

## Commands actually run and observed

| Working directory | Exact command | Result |
| --- | --- | --- |
| root | `git status --short --branch` | ui-redesign; existing changes listed above |
| root | `git log -5 --oneline` | latest commit 0e88195; no git writes |
| root | `git rev-parse --short HEAD` | 0e88195 |
| root | `git rev-parse --short main` | d30f0e9 |
| root | `git diff --check` | exit 0; no whitespace findings |
| root | `git diff --name-only main -- backend/` | exit 0; no output, backend matches local main |
| app | `flutter analyze` | exit 0; No issues found; dependencies resolved without lockfile changes |
| app | `flutter test` | exit 0; 160 tests passed |
| backend | `npm audit --json` | exit 0; zero vulnerabilities across all severities |
| root | `file app/assets/fonts/*.ttf` | five TrueType font files |

Also used read-only cat/nl/rg/wc/git diff/source searches to inspect the paths
above; decoded templates and calculated sRGB contrast with inline Python.
No APK build, screenshot run, phone test, live HTTP journey or screen-reader
audit was run during DEFINE/PLAN. T10's historic results were not re-claimed.

## Mandatory Abide compilation

Read .abide/compile-skill.md and root AGENTS.md. Generated 89 rules in
.abide/rubric.json: 40 model, 12 lint, 22 deferred, 15 unenforceable/process.
Ran `node "/home/panha/.nvm/versions/node/v24.22.2/lib/node_modules/@coldtea/abide/dist/bin.js" rubric validate`:
exit 0; schema accepted and source hashes written.
Ran the same executable with `calibrate --help`: exit 1, unknown option; no state
change. Then ran `node "/home/panha/.nvm/versions/node/v24.22.2/lib/node_modules/@coldtea/abide/dist/bin.js" calibrate`:
exit 1, NO_API_KEY. No TYPESAFE_AI_API_KEY is configured for Abide. Calibration
could not score any model rule; weak/noisy status is unknown, not certified clean.
Do not configure auth or secrets as part of this mission. PM can configure Abide
through its supported login flow separately and rerun the exact calibrate command.

## Security assessment for this planning change only

Trust boundaries for BUILD: existing form inputs and API responses enter existing
validators/repositories; session tokens remain in secure storage. UI documents
introduce no executable data path, telemetry, external fetch or sensitive fields.
The following N/A results apply to documents/rubric, not to full app certification.

- A01 N/A: no route/ownership code changed; SPEC-ui-redesign.md Boundaries.
- A02 N/A: no credential or crypto changes; SPEC-ui-redesign.md Boundaries.
- A03 N/A: no SQL or request handling changes; tasks/plan.md Starting point.
- A04 N/A: no business limits changed; SPEC-ui-redesign.md Data contract.
- A05 N/A: no server/deployment configuration changed; tasks/plan.md Boundaries.
- A06 PASS for performed audit: npm audit zero; no package edits by this turn.
- A07 N/A: auth files unchanged; SPEC-ui-redesign.md Open question.
- A08 N/A: no schema/planner changes; SPEC-ui-redesign.md Scope.
- A09 N/A: no application logging changes; tasks/plan.md Boundaries.
- A10 N/A: no application fetch added; SPEC-ui-redesign.md Visual system.

## Review, assumptions and next gate

Planning review covered correctness against SPEC, reuse/layering, test intent,
scope/security and rendering/layout risks. No new executable condition was added,
so mutation testing does not apply to these documents. Existing runtime behavior
is supported by the baseline tests, not by screenshots or device evidence.
Assumptions: one presentation delta; local main comparison; preserve dirty work;
reuse existing state; mock names/numbers are samples; no new packages/backend.
No runtime function was written. Longest new file: tasks/todo.md, 158 lines;
SPEC-ui-redesign.md has 154, tasks/plan.md 106, and the rubric 97. Rubric records
were compacted to one rule per line after validation; parsed JSON equality was
verified, preserving source hashes and every rule. An inline Python check also
verified the required Status/source headers, 20 unique task IDs and ≤200 lines
per document. Final `git diff --check` and `git diff main -- backend/` both exited
0 with no output. No git-writing command was run.
Next: PM approval of the spec/plan and resolution of the auth presentation scope.

Planned real-phone gates (not yet run): offline font rendering/license display;
TalkBack on Android and VoiceOver on iOS for labels, errors, tabs and focus;
small display/largest text with keyboard during creation/edit/reflection;
normal/reduced-motion completion, XP, badges and refresh; native sharing and
reminder permission/time change/delivery/resume/reboot/logout. Use the README's
`flutter run -d <device-id> --dart-define=API_BASE_URL=https://<qa-api>` command
with a disposable QA account and reachable HTTPS backend.
