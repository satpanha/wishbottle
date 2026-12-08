# Wish Bottle redesign tasks

Status: approved; BUILD complete. R15 presentation-only auth scope authorized and completed.
Source: SPEC-ui-redesign.md; order/dependencies: tasks/plan.md.
Every task below is PM-named under the mission. All boxes start unchecked.
Common gate G: from app/, `dart format <changed Dart files>`, `flutter analyze`,
`flutter test`; from root, `git diff --check`; inspect/stage only task paths and
commit once. Use RED→GREEN for behavioral changes. Record exact results here.
May change for every task also includes its own evidence/checklist in this file.
Paths below are repository-relative; brace groups name individual permitted files.

## PM follow-up: responsive cards, round badges and review accuracy
- [x] Cards: 390×844/1× stays horizontal; 320px or 2× stacks without word splits.
- [x] Badges: heading “Badges”, three round columns at normal text; fewer only
  at large text; earned/locked/date semantics remain readable.
- [x] Named helpers and changed Dart functions ≤25 lines; files ≤200 lines.
- [x] Screenshots regenerated/inspected; visual-review lists actual differences.
- [x] Analysis/full tests/review pass; commit locally without pushing.
- May change: `app/lib/core/theme/app_tokens.dart`,
  `app/lib/core/widgets/responsive_layout.dart`,
  `app/lib/features/profile/presentation/widgets/{profile_streaks,profile_badge_grid}.dart`,
  `app/lib/features/vision/presentation/views/visions_view.dart`,
  `app/test/profile/badge_layout_test.dart`, `app/test/theme/button_test.dart`,
  `app/test/complete/reduced_motion_test.dart`,
  `app/test/redesign/{card_layout_test,layout_test_helpers,responsive_journey_test,review_screenshots_test,runtime_helpers}.dart`,
  `tasks/{plan,todo,visual-review}.md`, `tasks/screenshots/`.
- Verify: failing focused layout tests, passing focused tests; G;
  `flutter test --update-goldens test/redesign`; backend `npm audit --json`.
- Assumption: retain 360px breakpoint using viewport width and the existing
  large-text threshold (14px scaled beyond 20px).
- Evidence: geometry/badge RED tests reproduced both defects; final focused
  card/badge tests 11 passed; full Flutter suite 226 passed; analysis clean;
  screenshot suite 15 passed; npm audit zero vulnerabilities. Inverted Visions
  condition was caught, restored and rechecked. All changed Dart functions
  ≤22 lines/files ≤176; broader branch presentation/test scan found no remaining
  function/file length violations. Screenshots and remaining differences reviewed.
  SHIP: local helper-refactor and responsive-presentation commits; no push.

## R01: Adopt the existing theme
- [x] Acceptance: review/reuse AppColors/AppTextStyles/AppShadows/AppTokens and appTheme; retain mock roles, no new dependencies, no rebuild of working styles.
- May change: `app/lib/core/theme/{app_colors,app_text_styles,app_shadows,app_tokens,app_theme}.dart`; planning files `SPEC-ui-redesign.md`, `tasks/{plan,todo,audit}.md` for the initial approved commit.
- Verify: G; existing `flutter test test/theme/app_theme_test.dart`; compare theme values with all four decoded mock styles.
- Depends: PM approval. Size: five existing source files plus planning artifacts.
- Evidence: formatter unchanged; `flutter analyze` clean; `flutter test` 160 passed; source review found no new logic/security risk. Commit: R01 theme adoption.

## R02: Verify local Nunito
- [x] Acceptance: validate five TTF family/weight entries and license; use bundled assets offline, register license at startup, no google_fonts runtime fetch.
- May change: `app/assets/fonts/{Nunito-Regular.ttf,Nunito-SemiBold.ttf,Nunito-Bold.ttf,Nunito-ExtraBold.ttf,Nunito-Black.ttf,OFL.txt}`, `app/pubspec.yaml`, `app/lib/core/theme/font_license.dart`, `app/lib/main.dart`, `app/test/theme/font_assets_test.dart`.
- Verify: G; `flutter test test/theme/font_assets_test.dart`; check loaded asset family/weights and license entry. Offline phone check at R20.
- Depends: R01. Size: three existing source/config files, one test and existing asset set.
- Evidence: 7 font/license tests passed; `flutter analyze` clean after two test lint fixes; `flutter test --reporter compact` 167 passed. Commit: R02 local Nunito adoption.

## R03: Adopt shared buttons and label migration
- [x] Acceptance: primary/secondary styling, disabled/busy semantics and one-tap actions work; retain existing request/state assertions while adopting uppercase selectors.
- May change: `app/lib/core/widgets/primary_button.dart`, `app/test/theme/button_test.dart`, `app/test/widget_test.dart` and the existing label-only test edits listed next.
- Exact existing test paths: `app/test/complete/completion_flow_test.dart`, `app/test/profile/profile_flow_test.dart`, `app/test/navigation/{home_bottle_navigation,today_completion_navigation,today_navigation_lifecycle}_test.dart`, `app/test/vision/{edit_draft,fractional_create_flow,looks_good,target_date_error,vision_flow}_test.dart`.
- Verify: G; `flutter test test/theme/button_test.dart`; full suite retains validation, completion, retry and session regressions. No changes to auth behavior.
- Depends: R01. Size exception: existing cross-feature label migration is one mechanical dependency of the shared button.
- Evidence: missing busy action name reproduced RED, 3 button tests GREEN; semantics handle cleanup fixed; `flutter analyze` clean; `flutter test` 170 passed. Commit: R03 accessible buttons and label migration.

## R04: Adopt reusable UI primitives
- [x] Acceptance: reuse outlined field/card, pills, section headers and tab component; fields expose labels and tabs selected semantics; no new duplicate UI system.
- May change: `app/lib/core/widgets/{app_text_field,app_card,app_pill,section_header,app_bottom_nav}.dart`, `app/test/theme/primitives_test.dart`.
- Verify: G; `flutter test test/theme/primitives_test.dart`; field validation/error/autofill behavior survives; tab callback reports selected destination; extract methods above 25 lines.
- Depends: R01, R03. Size: five source files and one component test.
- Evidence: tooltip regression RED→GREEN with 3 primitive tests; field renderer split; `flutter analyze` clean; `flutter test` 173 passed. Commit: R04 shared UI primitives.

## R05: Verify bottle art and completion regression
- [x] Acceptance: reuse BottleArt and existing wrappers; real fill/count/color/semantics remain accurate at 0, partial and full; decorative fill does not imply account progress.
- May change: `app/lib/core/widgets/bottle_art.dart`, `app/lib/features/home/presentation/widgets/bottle_widget.dart`, `app/lib/widgets/ball_drop_bottle.dart`, `app/test/theme/{bottle_art_test,app_theme_test}.dart`.
- Verify: G; `flutter test test/theme`; `flutter test test/complete/completion_flow_test.dart`; adopt original component test after its dependencies are tracked; split test bodies to the 25-line cap.
- Depends: R01, R04. Size: three existing source files and two tests.
- R05a quality subtask: may also create `app/test/theme/theme_harness.dart` to share the test scaffold between the two R05 test files and keep functions within 25 lines.
- Evidence: 6 bottle tests and all 25 component tests passed; original assertions retained in split test functions; `flutter analyze` clean; `flutter test` 179 passed. Commit: R05 bottle artwork adoption.

## R06: Wire Home, Visions and Profile tabs
- [x] Acceptance: all three tabs navigate and expose selected state; new `/visions` uses existing Home state/refresh with real cards, counts and detail links; existing Back/completion routes survive.
- May change: `app/lib/core/routing/app_router.dart` (route list only; authRedirect untouched), `app/lib/core/widgets/app_tab_navigation.dart`, `app/lib/features/vision/presentation/views/visions_view.dart`, `app/lib/features/home/presentation/views/home_view.dart`, `app/lib/features/profile/presentation/views/profile_view.dart`, `app/test/navigation/redesign_tabs_test.dart`.
- Verify: RED tab/list tests then G; `flutter test test/navigation`; loading/error/empty/populated Visions plus long titles at 320 width/2× text. No auth policy edits.
- Depends: R04. Size: route, tab wrapper, three views and navigation test; keep route refactor minimal.
- R06a verified repair: may also change `app/lib/core/widgets/app_bottom_nav.dart`; its content Column expands to the scaffold height and hides the new destination body.
- R06b regression coverage: may change `app/test/navigation/navigation_route_lifecycle_test.dart` to scroll a Today check into the reduced content viewport before its existing delayed-request test tap; preserve every request/lifecycle assertion.
- Evidence: missing tabs RED→GREEN; fixed nav height and viewport-aware test; all 18 navigation tests passed; `flutter analyze` clean; `flutter test` 182 passed; router auth code unchanged. Commit: R06 tabs and Visions.

## R07: Finish Home header and first-bottle state
- [x] Acceptance: real streak/level/XP pills and name; empty account shows purple mascot CTA; no sample name/date/stats, fake locks or duplicate controls; preserve refresh.
- May change: `app/lib/features/home/presentation/views/home_view.dart`, `app/lib/features/home/presentation/widgets/{home_header,first_bottle_card}.dart`, `app/test/home/home_view_test.dart`.
- Verify: RED actual-data/empty-CTA tests then G; `flutter test test/home`; verify CTA opens create; narrow and 2× layouts with long name.
- Depends: R05, R06. Size: three source files and existing test.
- R07a design constants: may also add the mock mascot width/height in `app/lib/core/theme/app_tokens.dart` for reuse by Home and Create.
- R07b verified repair: may also change `app/lib/core/widgets/app_pill.dart`; the 320px/2× text test reproduces unbounded stat-label overflow. Make text flexible without reducing text scale.
- R07c verified test repair: may update `app/test/navigation/navigation_route_lifecycle_test.dart` to build/scroll the lazily rendered Today row before the delayed-request tap; assertions unchanged.
- R07d verified viewport-test repair: may change `app/test/helpers/t7_widget_app.dart`, `app/test/navigation/{today_completion_navigation,today_navigation_lifecycle,vision_back_navigation}_test.dart`, `app/test/complete/completion_flow_test.dart`, `app/test/profile/profile_flow_test.dart`; scroll to each section before existing assertions, preserving API/session/progress assertions.
- Evidence: missing XP/start action and 320px/2× overflow reproduced and fixed; 7 Home tests pass; viewport repairs retain assertions; all 30 flow regressions pass; `flutter analyze` clean; `flutter test` 186 passed. Commit: R07 Home redesign.

## R08: Finish bottles and Today rows
- [x] Acceptance: retain horizontal real bottles, count semantics and detail taps; Today displays server date/completed/total/minutes; completion guard/refresh preserved, kind empty copy.
- May change: `app/lib/features/home/presentation/widgets/{bottle_list,today_list}.dart`, `app/test/home/populated_home_test.dart`, `app/test/navigation/today_completion_navigation_test.dart`.
- Verify: RED real-data/layout tests then G; `flutter test test/home`; `flutter test test/navigation`; long cards/activities at 320 width and 2× text.
- Depends: R07. Size: two source files and two tests.
- R08a responsive tokens: may add bottle-card width and scaled text allowance in `app/lib/core/theme/app_tokens.dart` to fix the reproduced large-text overflow.
- R08b verified viewport repair: may change `app/test/navigation/{navigation_route_lifecycle,vision_back_navigation}_test.dart` to show Home top before existing header/progress assertions after Back.
- Evidence: 90px large-text overflow RED→GREEN; 2 populated tests and 7 Back tests pass; `flutter analyze` clean; `flutter test` 188 passed. Commit: R08 populated bottles and Today.

## R09: Finish Create Vision
- [x] Acceptance: mascot/message intro, mock-style fields and explicit example-title chips fill an editable title only; target input and all existing validators/pending/error behavior remain; action reachable with keyboard.
- May change: `app/lib/features/vision/presentation/views/create_vision_view.dart`, `app/lib/features/vision/presentation/widgets/{plan_form_fields,vision_suggestions}.dart`, `app/test/vision/create_redesign_test.dart`.
- Verify: RED chip/draft tests then G; `flutter test test/vision`; test create/error/loading at 320 width, 2× text and keyboard insets; no hardcoded dates submitted.
- Depends: R04, R05. Size: three source files and one test.
- R09a reuse subtask: may add a decorative mascot factory to `app/lib/core/widgets/bottle_art.dart` and update `app/lib/features/home/presentation/widgets/first_bottle_card.dart` to call it; avoid duplicating the existing mascot setup in Create.
- R09b viewport tests: may update `app/test/vision/{fractional_create_flow,target_date_error}_test.dart` to scroll to Make my plan with existing tapT7; preserve request, fractional-score and inline-date-error assertions; split existing test setup to the function cap.
- Evidence: examples missing RED→GREEN; 3 create tests and 3 request/date tests pass; shared mascot reused; `flutter analyze` clean; `flutter test` 191 passed. Commit: R09 Create Vision redesign.

## R10: Finish Plan Review and editing surfaces
- [x] Acceptance: real feasibility/note/suggested date, outlined missions/tasks and consistent edit dialog; preserve expand/edit/delete confirmations, failed draft retry and Looks good behavior.
- May change: `app/lib/features/vision/presentation/views/plan_review_view.dart`, `app/lib/features/vision/presentation/widgets/{plan_tree,plan_entry_dialog}.dart`, `app/test/vision/review_redesign_test.dart`.
- Verify: RED layout/accessibility regression where needed then G; `flutter test test/vision`; verify long plan hierarchy at 320 width/2× text and draft after failure.
- Depends: R09. Size: three source files and one test.
- R10a shared dialog style: may also set the existing dialog theme in `app/lib/core/theme/app_theme.dart` so edit, delete and celebration dialogs share white surfaces and the approved radius/border.
- R10b verified test repair: may update `app/test/vision/vision_flow_test.dart` to use the existing settled-scroll tap helper; the relocated edit action was tapped outside the viewport before layout settled. Preserve every edit, validation and deletion assertion.
- Evidence: narrow title width RED 72px→GREEN ≥160px; 2 redesign and 3 edit/delete tests pass; settled-scroll helper repair preserves all assertions; `flutter analyze` clean; `flutter test` 193 passed. Commit: R10 Plan Review.

## R11: Finish Vision Detail
- [x] Acceptance: readable large real bottle/progress and plan, consistent replan/share actions; preserve eligible-only sharing, busy guards, completion and Back behavior. Extract celebration UI to keep file ≤200 lines.
- May change: `app/lib/features/vision/presentation/views/vision_detail_view.dart`, `app/lib/features/vision/presentation/widgets/{completable_plan,vision_actions}.dart`, `app/lib/features/complete/presentation/widgets/completion_celebration.dart`, `app/test/vision/detail_redesign_test.dart`.
- Verify: G; `flutter test test/vision/detail_redesign_test.dart`; `flutter test test/t9`; `flutter test test/navigation`; narrow/large-text plans and no eligible share/replan mismatch.
- Depends: R05, R10. Size: four source files and one test.
- Evidence: long-description bottle position RED 6817px→GREEN inside 568px viewport at 2×; focused completion/layout test passes; `flutter analyze` clean; `flutter test` 194 passed, including t9 and navigation. Celebration extracted; no eligibility/payload changes. Commit: R11 Vision Detail.

## R12: Finish reflection and celebration
- [x] Acceptance: shared styling, server encouragement/prompt and actual awarded badges; Save/Skip/Keep going and share work unchanged, failed text retained; sheet fits keyboard, dialog scrolls at 2×.
- May change: `app/lib/features/complete/presentation/widgets/{reflection_sheet,completion_celebration}.dart`, `app/lib/features/profile/presentation/widgets/celebration_badges.dart`, `app/test/complete/completion_redesign_test.dart`.
- Verify: RED sheet/dialog regression then G; `flutter test test/complete`; `flutter test test/navigation`; preserve XP/bottle/full/level and one completion request.
- Depends: R11. Size: three source files and one test.
- Evidence: missing encouragement live region RED→GREEN; 2 narrow/2×/keyboard/failure/badge tests passed; deprecated semantics assertion fixed; `flutter analyze` clean; `flutter test` 196 passed; `npm audit --json` zero vulnerabilities; backend/main diff empty. Commit: R12 reflection and celebration.

## R13: Finish Profile identity and progress
- [x] Acceptance: real initial/name/level, exact XP fraction including zero, paired real streak cards and Profile tab; no fake 6% fill; logout and refresh stay available.
- May change: `app/lib/features/profile/presentation/views/profile_view.dart`, `app/lib/features/profile/presentation/widgets/{profile_header,profile_streaks}.dart`, `app/test/profile/profile_view_test.dart`.
- Verify: RED long-name/zero-XP/layout test then G; `flutter test test/profile`; 320 width/2× text and post-completion shared state.
- R13a verified assertion repair: may update `app/test/profile/profile_flow_test.dart` to keep the live-XP and streak values checked against the ProfileStreaks cards; preserve all completion and refresh assertions.
- Depends: R06. Size: three source files and one test.
- Evidence: initial/profile layout RED→GREEN at 320×568/2×; exact XP fractions 0/35/99% pass; completion flow assertions adapted to streak cards and still pass; `flutter analyze` clean; `flutter test` 197 passed. Commit: R13 Profile progress.

## R14: Finish badges and reminder grouping
- [x] Acceptance: responsive mock-style badge grid with earned/locked text/dates and unknown badges preserved; grouped reminder/time reflects saved settings with pending/unavailable/retry states unchanged.
- May change: `app/lib/features/profile/presentation/widgets/profile_badge_grid.dart`, `app/lib/features/settings/presentation/widgets/reminder_tile.dart`, `app/test/profile/badge_layout_test.dart`, `app/test/settings/reminder_tile_test.dart`.
- Verify: RED large-text badge/reminder tests then G; `flutter test test/profile`; `flutter test test/settings`; permission and scheduling behavior remain existing ViewModel responsibilities.
- Depends: R13. Size: two source files and two tests.
- Evidence: 320px first-row regression RED→GREEN; 2× long/earned/locked/unknown badge states pass; saved 8:00 PM and grouped reminder card pass, including permission/unavailable tests; `flutter analyze` clean; `flutter test` 200 passed. Commit: R14 badges and reminders.

## R15: Style login/sign up
- [x] Acceptance: shared mascot/auth frame and secondary switch follow the Sign-up mock; Login uses the same components; validation/submission/autofill/password/error/session/redirect behavior unchanged.
- May change: `app/lib/features/auth/presentation/views/`, `app/lib/features/auth/presentation/widgets/`, auth widget tests, redesign tests, and `tasks/` as explicitly authorized by the PM on 2026-12-08. No auth state/ViewModel/data/domain/token-storage/interceptor/router/validation edits.
- Verify: G; existing auth tests unchanged; 320px/2× with keyboard; load bundled Nunito into golden tests and regenerate every screenshot, including Login and Sign-up; record all remaining mock differences.
- Depends: R04, R05; explicit presentation-only authorization received 2026-12-08. Stop if auth behavior must change.
- Evidence: new auth layout test was RED before implementation; focused auth layout, existing `widget_test.dart`, and `test/auth` passed unchanged (13 tests); 320px/2× with keyboard test passes; bundled Nunito is loaded for all redesign goldens and six screenshots regenerated, including Login/Sign-up; full `flutter analyze` clean, `flutter test` 211 passed, debug APK built. Remaining mock differences are recorded in `tasks/visual-review.md`. Commit: R15 auth presentation.

## R16: Unify async state presentation
- [x] Acceptance: reusable operation labels/loading and safe error/retry visuals; empty/error/loading states across all destinations remain readable/announced with drafts preserved; no API text leakage.
- May change: `app/lib/core/widgets/{async_value_view,app_status_view}.dart`, `app/lib/features/{home/presentation/views/home_view,profile/presentation/views/profile_view,vision/presentation/views/visions_view}.dart`, `app/test/redesign/async_states_test.dart`.
- Verify: RED loading/error/retry semantics tests then G; `flutter test test/redesign/async_states_test.dart`; cover common shared boundary, retain feature-specific pending/draft tests.
- R16a scope clarification: at the time, proceed with shared core status widgets for Home/Profile and feature presentation callers only; do not edit auth files. R15 was subsequently authorized by the PM on 2026-12-08 and completed as a presentation-only task.
- R16b operation labels: may update the existing Home, Profile and Visions calls to AsyncValueView with concise screen-specific loading messages.
- Depends: R06–R15. Size: two source files and one test.
- Evidence: missing operation announcement RED→GREEN; generic Home/Visions/Profile labels announced as live region; empty CTA and safe-error retry tested without backend text; `flutter analyze` clean; `flutter test` 203 passed. At R16 time, auth files remained untouched. Commit: R16 shared async states.

## R17: Review shared accessibility and contrast
- [x] Acceptance: labels/focus/selected state and ≥48 logical-pixel targets; non-decorative control/icon contrast passes while pale decoration stays; no information conveyed by color alone.
- May change: `app/lib/core/theme/app_colors.dart`, `app/lib/core/widgets/{app_bottom_nav,app_text_field,app_pill}.dart`, `app/test/redesign/accessibility_test.dart`.
- Verify: RED verified semantics/contrast regression then G; `flutter test test/redesign/accessibility_test.dart`; Flutter accessibility guidelines and focus activation, document any native-only checks.
- R17a input boundary repair: may also update `app/lib/core/theme/app_theme.dart` so default, enabled and disabled form-control borders use a semantic contrast color while focus keeps its existing high-contrast color.
- Depends: R16. Size: four source files and one test.
- Evidence: field boundary RED 1.18:1→GREEN >3:1; selected control text contrast passes 4.5:1; tab target geometry ≥48px and semantics/keyboard activation pass; field label/error regressions pass; `flutter analyze` clean; `flutter test` 205 passed. Commit: R17 shared accessibility.

## R18: Respect reduced motion
- [x] Acceptance: MediaQuery.disableAnimations avoids nonessential drop/scroll/tab motion but still presents real completion/XP/reflection/celebration once; no pending transition hangs.
- May change: `app/lib/features/vision/presentation/views/vision_detail_view.dart`, `app/lib/core/widgets/app_bottom_nav.dart`, `app/lib/widgets/ball_drop_bottle.dart`, `app/test/complete/reduced_motion_test.dart`.
- Verify: RED reduced-motion completion test then G; `flutter test test/complete`; explicit regular-motion regression and tab motion test.
- Depends: R12, R17. Size: three source files and one test.
- Evidence: reduced-motion falling-ball RED→GREEN with completion XP/reflection still shown; regular tab motion stays 200ms and reduced motion is zero; existing normal drop animation tests pass; `flutter analyze` clean; `flutter test` 207 passed. Commit: R18 reduced motion.

## R19: Verify combined layouts and real-data journey
- [x] Acceptance: all mocked and inferred screens fit specified viewports/text scales and keyboard; different account names/dates/counts render correctly; create→review→complete→reflect→Profile→Visions remains connected.
- May change: `app/test/redesign/{responsive_journey_test,runtime_helpers}.dart`, existing `app/test/browser/{browser_actions,integration_browser_smoke}.mjs` only if needed for changed UI selectors, `tasks/visual-review.md` and `tasks/screenshots/`.
- Verify: G; `flutter test test/redesign`; runtime mock/app screenshots at 390×844 plus narrow/2× evidence; existing browser flow against disposable QA backend if available, never alter backend source.
- Depends: R18. Size: up to four test/helper files plus evidence; screen fixes stay in their owning task/subtask with explicit file list.
- Evidence: combined real-data fake-repository journey passes across Create→Review→Detail→complete→reflect→Profile→Visions; target date and bottle count asserted. Goldens captured at 390×844/1× and 320×844/2× and visually inspected; test renderer font limits these to geometry/composition evidence. `flutter test test/redesign` passes; `flutter analyze` clean; full `flutter test` 208 passed. Browser and phone runtime checks remain unavailable and are listed in `tasks/visual-review.md`. Commit: R19 responsive journey and screenshots.

### R19a: Keep Home actions reachable at narrow large-text widths
- [x] Acceptance: Home app-bar actions fit at 320px/2x text, retain accessible names and invoke the same create/logout actions.
- May change: `app/lib/features/home/presentation/views/home_view.dart`, `app/test/redesign/responsive_journey_test.dart`.
- Verify: failing combined R19 journey, then focused journey and G.
- Evidence: RED reproduced 270px Home app-bar Row overflow; compact tooltipped actions fix it. Journey passes; `flutter analyze` clean; full `flutter test` 208 passed. Commit: R19a responsive Home actions.

## R20: Final review and debug APK
- [x] Acceptance: @code-review-and-quality, @accessibility-engineering, @security-and-hardening applied; Critical/High in-scope findings fixed and rechecked, otherwise STOP; final analysis/tests/debug APK and backend diff evidenced.
- May change: `tasks/review.md`, `tasks/todo.md`, `SPEC-ui-redesign.md` Status line after gates pass; record concrete files for any scoped repair subtask before editing, never backend/API/auth behavior.
- Verify: G; from app/, `flutter build apk --debug`; from root, `git diff main -- backend/`; from backend/, `npm audit --json`. Report exact outputs and longest function/file; do not call blocked/failing checks passed.
- Depends: R19. Size: report/status only unless a separately scoped repair is required.
- Evidence: no Critical/High findings remain. Review, OWASP A01–A10, accessibility limits, commands and phone checklist are in `tasks/review.md` and `tasks/visual-review.md`. Final `flutter analyze` clean; 208 Flutter tests pass; debug APK built; backend diff empty; npm audit has zero vulnerabilities. Commit: R20 final review and APK evidence.

### R20a: Keep responsive journey helpers within the function-size limit
- [x] Acceptance: journey orchestration and fixture helpers each remain within 25 physical lines without changing assertions or screenshots.
- May change: `app/test/redesign/responsive_journey_test.dart`, `tasks/todo.md`.
- Verify: focused responsive journey, `flutter analyze`, full `flutter test`.
- Evidence: split the fixture construction into `_journeyVision` and `_journeyHome`; the largest function is now `_createAndReview` at 14 lines. Formatter and `flutter analyze` clean; focused journey passes; full `flutter test` 208 passed. Commit: R20a concise responsive journey.

## Checkpoints (record without pausing after approval)
- [x] After R03/R05: font/theme/components/bottle regression evidence recorded.
- [x] After R06/R08: tabs, populated/empty Home and Today lifecycle evidence recorded.
- [x] After R10/R12: plan edits, completion, reflection/celebration evidence recorded.
- [x] After R14/R16: Profile/reminders, auth decision, async recovery evidence recorded.
- [x] After R18/R20: accessibility/motion, final checks, APK and manual gates recorded.
