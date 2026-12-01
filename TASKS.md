# Wish Bottle: Codex task briefs

Run one task at a time. Start Codex in the repo root and paste:
`Read AGENTS.md and SPEC.md, then do task T<n> from TASKS.md only.`

**Universal acceptance (applies to every task, on top of the task's own list):** the architecture rules in AGENTS.md are followed (backend Nest modules + DI; Flutter MVVM + DI), the OWASP self-check A01-A10 is in the final report with no failures, no function is over 25 lines, no file over 250 lines, no duplicated logic, and tests pass.

| Task | What | Needs | Priority |
|---|---|---|---|
| T0 | Repo setup and skeleton | nothing | P0 |
| T1 | Backend: database + auth | T0 | P0 |
| T2 | Backend: visions, plan CRUD, MockPlanner | T1 | P0 |
| T2R | Backend: refactor to the layered architecture + OWASP hardening (no behavior change) | T2 | P0 |
| T3 | Backend: complete activity, XP, streak, level, bottle, reflection, `/today` | T2R | P0 |
| T4 | Backend: badges, replan, ClaudePlanner, share | T3 | P1 |
| T5 | App: scaffold, API client, login/register | T0 (contract only) | P0 |
| T6 | App: home + create vision + plan review | T5 and T3 (home needs `/today`) | P0 |
| T7 | App: vision detail, complete flow, ball drop, reflection | T6 and T3 | P0 |
| T8 | App: profile, XP, streak, badges | T7 and T4 | P1 |
| T9 | App: daily reminder, share achievement, replan banner | T8 | P1 |
| T10 | Integration pass and bug fixing | all | P0 |

**Parallel option:** after T2 is merged, open a second WSL terminal and run T5 there at the same time as T3 (use `git worktree add ../wishbottle-app` so the two agents never touch the same files). T5 only needs the API contract, not a finished backend.

---

## T0: Repo setup and skeleton
**Goal:** empty but runnable project structure.
**May change:** everything at repo root, `backend/`, `app/`.
**Do:**
- `git init` if needed. Add `.gitignore` (node_modules, .env, build, .dart_tool, `*.db`).
- `backend/`: `package.json`, `tsconfig.json`, `src/main.ts` bootstrapping Nest with the Fastify adapter and CORS, `src/app.module.ts`, and `src/health.controller.ts` returning `{ ok: true }` from `GET /health`. Scripts: `dev`, `build`, `test`. One vitest test in `backend/test/health.test.ts` for `/health`.
- `app/`: run `flutter create --org com.wishbottle --project-name wish_bottle app`. Remove the demo counter code but keep it compiling.
- Add `backend/.env.example` with `PORT`, `JWT_SECRET`, `ANTHROPIC_API_KEY`, `DATABASE_FILE`.
**Acceptance:** `cd backend && npm test` passes; `npm run dev` serves `/health`; `cd app && flutter analyze` has no errors.

## T1: Backend: database and auth
**Goal:** users can register and log in.
**May change:** `backend/`.
**Do:**
- `backend/src/db.ts`: open SQLite from `DATABASE_FILE`, run `backend/schema.sql` containing ALL tables from SPEC section 5 (create them all now). `backend/src/database/database.module.ts` owns the database provider and shutdown.
- `backend/src/modules/auth/`: register and login with bcryptjs and Nest JwtModule. `backend/src/common/jwt-auth.guard.ts` sets `request.user.id`; register it globally in `backend/src/app.module.ts`.
- `GET /me` and `PATCH /me` returning the `User` type (badges empty for now, `xpIntoLevel` and `xpForNextLevel` computed).
- zod validation; errors in the contract's format; duplicate email returns 409.
**Acceptance:** tests cover register, duplicate email, login success, wrong password (401), `/me` with and without token. All pass.

## T2: Backend: visions, plan CRUD, MockPlanner
**Goal:** create a vision and get a saved, editable plan.
**May change:** `backend/src/modules/visions/`, `backend/src/modules/planner/`, `backend/src/modules/activities/`, `backend/src/app.module.ts`, `backend/test/`.
**Do:**
- `AiPlanner` interface and `MockPlanner` exactly per SPEC section 7 (deterministic, obeys all planner rules, caps at 60 activities, one task per day).
- Endpoints: `POST/GET /visions`, `GET/PATCH/DELETE /visions/:id`, mission/task/activity CRUD from the contract. Users can only access their own data (404 otherwise).
- `Vision` and `VisionSummary` shapes with `bottle` and `overdueTaskCount` computed.
**Acceptance:** tests cover: create vision returns a plan within the planner rules; list only returns own visions; editing and deleting at each level; another user gets 404; bottle capacity equals activity count. All pass.

## T2R: Backend: refactor and security hardening
**Goal:** bring the existing T0-T2 backend in line with AGENTS.md WITHOUT changing behavior or the API contract.
**May change:** `backend/` only.
**Do:**
1. Use the Nest layout in AGENTS.md: `backend/src/main.ts` for bootstrap; `backend/src/app.module.ts` for feature imports and global guards/filter/interceptor; `backend/src/config.ts` and `backend/src/config/config.module.ts` for zod-validated env and APP_CONFIG; `backend/src/database/` for DATABASE, shutdown and the transaction runner; `backend/src/common/` for tokens, guards, pipes and decorators; `backend/src/shared/` for reusable helpers; and `backend/src/modules/<feature>/` with module, controller, service, repository, schemas and mapper. Retain `backend/src/plugins/security.ts` as the logger helper and `backend/test/helpers/app.ts` as the Nest testing bootstrap. Fail fast on a JWT_SECRET shorter than 32 chars.
2. Remove duplication: one ownership helper used by every `:id` route (returns 404 when the row is not the user's), one central error handler and `AppError`, one mapper per entity, shared date helpers, constants file. Split any function over 25 lines and any file over 200 lines.
3. Security fixes (AGENTS.md A01-A10): parameterized SQL only (remove any string-built SQL); zod `.strict()` on every body, param and query; helmet; CORS allowlist from env; global rate limit plus a stricter one on `/auth/*`; bcrypt cost 12 (config-driven lower value in tests); JWT with expiry; generic login errors; never return `password_hash`; no stack traces in responses; logger redacts passwords, tokens and `Authorization`; body limit 100 KB; length limits (title 200, description 2000); `targetDate` must be a valid date not before today.
4. Add tests: every protected route returns 401 without a token; every `:id` route returns 404 for another user's data; unknown fields return 400; injection-looking strings (`'; DROP TABLE users;--`) are stored as plain text; the login rate limit triggers.
5. Run `npm audit` and report the result.
**Acceptance:** all previous tests still pass unchanged in behavior; the new security tests pass; the largest function and file sizes are reported and within the limits; a search for SQL built with `+` or template literals finds nothing; the final report includes the OWASP self-check.
**Verify (PM):** `cd backend && npm test && npm run build`, then `grep -rnE "(SELECT|INSERT|UPDATE|DELETE).*(\\$\\{|\" \\+)" src` must print nothing.

## T3: Backend: complete activity and game rules
**Goal:** the core loop works end to end on the server.
**May change:** `backend/src/modules/game/`, `backend/src/modules/activities/`, `backend/src/modules/today/`, `backend/src/modules/users/` (progress persistence), `backend/src/app.module.ts`, `backend/src/common/common.module.ts`, `backend/src/common/tokens.ts`, `backend/src/database/`, `backend/src/shared/`, `backend/test/`.
**Do:**
- Pure functions in `backend/src/modules/game/` for XP, level, streak (given `lastActiveDate`, today, timezone), task completion and bottle state. No database inside them.
- `POST /activities/:id/complete` and `POST /activities/:id/reflection` use the completion controller, service, repository and schemas in `backend/src/modules/activities/`; `GET /today` uses the module, controller, service, repository, mapper and schemas in `backend/src/modules/today/`. Return exactly the contract shapes. Run completion through TRANSACTION_RUNNER from `backend/src/database/transaction-runner.ts` in one DB transaction.
- Random encouragement and prompt from the lists in SPEC section 4, using the injected RANDOM provider in `backend/src/common/common.module.ts` and constants in `backend/src/shared/constants.ts`. Wire feature imports in `backend/src/app.module.ts`; persist user progress through `backend/src/modules/users/`.
**Acceptance:** unit tests for: +10 XP, task bonus +20, bottle-full bonus +100 and `justFilled`, level up at 100 XP, streak (same day, next day, gap), 409 on double completion, `/today` ordering and counts. All pass.

## T4: Backend: badges, replan, ClaudePlanner, share
**Goal:** the P1 server features.
**May change:** `backend/src/modules/activities/`, `backend/src/modules/users/`, `backend/src/modules/planner/`, `backend/src/modules/visions/`, `backend/src/modules/game/`, `backend/src/config.ts`, `backend/src/config/config.module.ts`, `backend/src/app.module.ts`, `backend/src/shared/constants.ts`, `backend/test/`.
**Do:**
- Badge awarding inside the completion transaction in `backend/src/modules/activities/`, returned in `newBadges` and in `/me`. Keep badge persistence and user mapping in `backend/src/modules/users/`, with pure badge rules in `backend/src/modules/game/`. Add the `reflector` check on reflection save.
- `POST /visions/:id/replan` in the controller/service/repository layers of `backend/src/modules/visions/`, per SPEC section 4 (keeps completed work, regenerates the rest).
- `ClaudePlanner` in `backend/src/modules/planner/` using the Anthropic SDK, only active when `ANTHROPIC_API_KEY` is set. Validate ANTHROPIC_API_KEY and ANTHROPIC_MODEL configuration in `backend/src/config.ts`; inject APP_CONFIG into the AI_PLANNER factory in `backend/src/modules/planner/planner.module.ts`. JSON-only output, zod validation, one retry, then fall back to `MockPlanner`. Never crash the request if the AI fails.
- `GET /visions/:id/share` in `backend/src/modules/visions/`. Update feature provider exports/imports in their Nest modules and `backend/src/app.module.ts` as needed.
**Acceptance:** tests (using a fake planner, never the real API) cover each badge, replan keeping completed activities and moving dates to the future, target-date rule, and the planner fallback. All pass.

## T5: App: scaffold, API client, login/register
**Goal:** the user can sign up and log in from the app.
**May change:** `app/`.
**Do:**
- Use the MVVM + DI layout from AGENTS.md. `core/di/providers.dart` is the composition root (Dio, data sources, repositories). `core/network/` has the API client, auth interceptor and `ApiException`. `core/storage/token_storage.dart` is an abstract interface with a secure implementation (`flutter_secure_storage`, or `shared_preferences` only if secure storage fails on web).
- Dart models for all types in SPEC section 6 with `fromJson`, placed in each feature's `domain/` (immutable, `copyWith` where needed).
- Auth feature: `data/` (remote data source, repository impl), `domain/` (`AuthRepository` interface, `User`), `presentation/` (`AuthState`, `AuthViewModel`, `LoginView`, `RegisterView`).
- Shared reusable widgets in `core/widgets/` (`AppTextField`, `PrimaryButton`, `AsyncValueView` for loading and error states) so later screens do not repeat UI code.
- `go_router` with a redirect: logged out → login.
- Login and Register screens with validation and error messages from the API.
- A simple calm theme (soft blue/purple, rounded corners).
**Acceptance:** `flutter analyze` clean; tests for model parsing, `AuthViewModel` with a fake `AuthRepository` (provider override), login form validation, and the auth redirect. A search for `dio` or `http` imports in any `presentation/` folder finds nothing. With the backend running, register + login works on `flutter run -d chrome`.

## T6: App: home, create vision, plan review
**Goal:** the user can create a vision and review the AI plan.
**May change:** `app/lib/features/home/`, `app/lib/features/vision/`, `app/lib/core/`, tests.
**Do:**
- Home: streak and level chip, horizontal bottle list (simple bottle widget drawn with `CustomPainter`, showing ball count), "Today" list from `GET /today`, empty states with a kind message.
- Create Vision screen → loading → Plan Review screen: feasibility score and note, expandable missions/tasks/activities, edit and delete using the PATCH/DELETE endpoints, "Looks good" returns home.
**Acceptance:** analyze clean; tests for the vision providers with a fake API; the flow works against the real backend.

## T7: App: vision detail, complete flow, ball drop, reflection
**Goal:** the heart of the product feels good.
**May change:** `app/lib/features/vision/`, `app/lib/features/complete/`, `app/lib/widgets/`, tests.
**Do:**
- Vision Detail screen: big bottle, progress text, plan list with check buttons.
- Tapping a check calls `/activities/:id/complete`, then plays a ball-drop animation into the bottle (`AnimationController`, ball falls and settles at the right position), shows an XP toast, the encouragement text, and opens a bottom sheet with the reflection prompt, text field, "Save" (POST reflection) and "Skip".
- If `leveledUp` or `isFull`, show a small celebration dialog.
- Update Home and Today state after completion.
**Acceptance:** analyze clean; a widget test that completing an activity updates ball count and shows the reflection sheet (fake API); manual run shows the animation.

## T8: App: profile, XP, streak, badges
**May change:** `app/lib/features/profile/`, tests.
**Do:** Profile screen with XP bar (`xpIntoLevel / 100`), level, current and longest streak, badge grid (earned vs locked, from the six codes in SPEC), logout. Show new badges in the complete flow.
**Acceptance:** analyze clean; widget test for the XP bar and badge grid.

## T9: App: daily reminder, share, replan banner
**May change:** `app/lib/features/settings/`, `app/lib/features/vision/`, `app/pubspec.yaml`, tests.
**Do:**
- Daily local notification with `flutter_local_notifications`, time chosen in Profile (default 20:00), skipped on web without error.
- Share: when the bottle is full, render the bottle widget to an image and share with `share_plus` together with the text from `/visions/:id/share`.
- Vision Detail shows an overdue banner when `overdueTaskCount > 0` with a kind message and a "Re-plan with AI" button calling `/replan`.
**Acceptance:** analyze clean; tests for the banner visibility and the reminder time storage.

## T10: Integration pass and bug fixing
**May change:** anything, but fix only bugs found by the checklist.
**Do:** run the full demo script below by hand against the real backend and fix every failure. Update a `README.md` with setup and run commands for backend and app.
**Demo script:** register → create vision "Learn basic English in 30 days" → review plan, edit one activity → complete 3 activities (see balls, XP, streak, reflection) → complete a whole task (bonus) → check profile → delete the vision.
**Acceptance:** the demo script runs with no errors; `npm test` and `flutter test` and `flutter analyze` all pass.

---

## PM checklist (do this after every task)
1. Run the verify commands yourself (`npm test`, `flutter analyze`, `flutter test`). Do not trust "done".
2. `git diff --stat`: did it touch only the allowed files?
3. Read its "assumptions" and "skipped" lines. Decide: accept, or send a fix prompt.
4. Run the thing: `curl` for backend tasks, `flutter run -d chrome` for app tasks.
5. If it failed, give a fix prompt with: what you did, what you expected, what happened (paste the error). Do not just say "it doesn't work".
6. Merge only when acceptance criteria are all met.

## Review prompt (run in a FRESH Codex session after every task, before you accept it)
```
Do not change any files. Review the changes for task T<n> as a strict reviewer, using AGENTS.md and SPEC.md.
1. OWASP A01-A10: pass or fail for each, with file:line evidence.
2. Architecture: layer violations and dependency injection (backend Nest modules and providers; Flutter providers and MVVM).
3. Code quality: functions over 25 lines, files over 200 lines, duplicated blocks, dead code.
4. Contract: any mismatch with SPEC.md.
List findings by severity (Critical, High, Medium, Low), each with a suggested fix. Do not fix them.
```
Then fix in a second prompt: `Fix only findings #1, #2 and #4 from the review. Change nothing else. Re-run the tests and report the output.`

## Fix-prompt template
```
Task T<n> is not accepted yet.
Expected: <acceptance criterion>
Actual: <what you saw / paste error>
Fix only this. Do not change the API contract or other files.
Re-run <verify command> and report the output.
```
