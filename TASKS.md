# Wish Bottle: Codex task briefs

Run one task at a time. Start Codex in the repo root and paste:
`Read AGENTS.md and SPEC.md, then do task T<n> from TASKS.md only.`

Every task ends with the final message required by AGENTS.md (files changed, commands run, OWASP A01-A10 self-check, longest function/file, assumptions, anything skipped).

| Task | What                                                                        | Needs                           | Priority |
| ---- | --------------------------------------------------------------------------- | ------------------------------- | -------- |
| T0   | Repo setup and skeleton                                                     | nothing                         | P0       |
| T1   | Backend: database + auth                                                    | T0                              | P0       |
| T2   | Backend: visions, plan CRUD, MockPlanner                                    | T1                              | P0       |
| T3   | Backend: complete activity, XP, streak, level, bottle, reflection, `/today` | T2                              | P0       |
| T4   | Backend: badges, replan, ClaudePlanner, share                               | T3                              | P1       |
| T5   | App: scaffold, API client, login/register                                   | T0 (contract only)              | P0       |
| T6   | App: home + create vision + plan review                                     | T5 and T3 (home needs `/today`) | P0       |
| T7   | App: vision detail, complete flow, ball drop, reflection                    | T6 and T3                       | P0       |
| T8   | App: profile, XP, streak, badges                                            | T7 and T4                       | P1       |
| T9   | App: daily reminder, share achievement, replan banner                       | T8                              | P1       |
| T10  | Integration pass and bug fixing                                             | all                             | P0       |

**Parallel option:** after T2 is merged, open a second WSL terminal and run T5 there at the same time as T3 (use `git worktree add ../wishbottle-app` so the two agents never touch the same files). T5 only needs the API contract, not a finished backend.

**Path conventions used below** (they match AGENTS.md):

- Backend features live in `backend/src/modules/<feature>/`. Shared code is in `backend/src/shared/`, wiring is in `backend/src/container.ts` and `backend/src/app.ts`.
- App features live in `app/lib/features/<feature>/{data,domain,presentation}`. Shared code is in `app/lib/core/`. All wiring is in `app/lib/core/di/providers.dart`.

---

## T0: Repo setup and skeleton

**Goal:** empty but runnable project structure that already follows the AGENTS.md layout.
**May change:** everything at repo root, `backend/`, `app/`.
**Do:**

- Do NOT run git commands. Add `.gitignore` (node_modules, .env, build, .dart_tool, `*.db`). The PM runs `git init` and commits.
- `backend/`: `package.json`, `tsconfig.json` (strict), scripts `dev`, `build`, `test`.
  - `src/index.ts` (starts the server on `PORT`, default 3000), `src/app.ts` (`buildApp(container)`), `src/container.ts` (composition root, empty for now), `src/config.ts` (zod env validation, fails fast on a missing or short `JWT_SECRET`).
  - `src/plugins/security.ts` (helmet, CORS allowlist from env, global rate limit, 100 KB body limit) and `src/plugins/errorHandler.ts`.
  - `src/shared/errors.ts` (`AppError` + codes) and `src/shared/constants.ts`.
  - `GET /health` returning `{ ok: true }`.
  - One vitest test for `/health`, built with `buildApp` and a test container.
- `app/`: run `flutter create --org com.wishbottle --project-name wish_bottle app`. Remove the demo counter code but keep it compiling. Create the empty folders `lib/core/{di,network,storage,widgets,theme,utils}` and `lib/features`, with `lib/main.dart` running `ProviderScope(child: App())`.
- `backend/.env.example` with `PORT`, `JWT_SECRET`, `DATABASE_FILE`, `CORS_ORIGINS`, `ANTHROPIC_API_KEY` (optional, leave empty), `ANTHROPIC_MODEL`.

**Acceptance:** `cd backend && npm test` passes; `npm run dev` serves `/health`; the server refuses to start with a missing or short `JWT_SECRET`; `cd app && flutter analyze` has no errors.

## T1: Backend: database and auth

**Goal:** users can register and log in.
**May change:** `backend/src/modules/auth/`, `backend/src/modules/users/`, `backend/src/plugins/auth.ts`, `backend/src/db/` (or `backend/src/shared/db.ts`), `backend/src/shared/`, `backend/src/container.ts`, `backend/src/app.ts`, `backend/src/config.ts`, tests.
**Do:**

- Database: open SQLite from `DATABASE_FILE` (support `:memory:` for tests) and run `schema.sql` containing ALL tables from SPEC section 5 (create them all now, with foreign keys on and cascade deletes). Only `container.ts` opens the database.
- `modules/auth/`: register and login (`bcryptjs` cost 12, configurable lower in tests; JWT via `@fastify/jwt` with expiry). `plugins/auth.ts` provides the `authenticate` hook that sets `request.user.id` and protects every route except `/auth/*` and `/health`.
- `modules/users/`: `GET /me` and `PATCH /me` returning the `User` type (badges empty for now, `xpIntoLevel` and `xpForNextLevel` computed with a pure function).
- Layers per AGENTS.md: routes, service, repository, schemas, mapper. zod `.strict()` on every body. Errors in the contract's format; duplicate email returns 409; login errors are generic. Stricter rate limit on `/auth/*`. Never log passwords or tokens.

**Acceptance:** tests cover register, duplicate email, login success, wrong password (401), `/me` with and without token, and unknown body fields rejected (400). All pass.

## T2: Backend: visions, plan CRUD, MockPlanner

**Goal:** create a vision and get a saved, editable plan.
**May change:** `backend/src/modules/visions/`, `backend/src/modules/activities/` (activity create/update/delete only), `backend/src/modules/planner/`, `backend/src/shared/`, `backend/src/container.ts`, `backend/src/app.ts`, tests.
**Do:**

- `modules/planner/`: the `AiPlanner` interface (port) and `MockPlanner` exactly per SPEC section 7 (deterministic, obeys all planner rules, caps at 60 activities, one task per day). Validate planner output with zod before saving it.
- `modules/visions/`: `POST/GET /visions`, `GET/PATCH/DELETE /visions/:id`, plus mission and task CRUD from the contract (missions and tasks belong to the visions module as part of the plan). `modules/activities/`: `POST /tasks/:id/activities`, `PATCH` and `DELETE /activities/:id`.
- ONE shared ownership helper in `shared/` used by every `:id` route. Users can only access their own data (404 otherwise). Never read `userId` from the body.
- `Vision` and `VisionSummary` shapes with `bottle` and `overdueTaskCount` computed. Size limits: title 200, description 2000.

**Acceptance:** tests cover: create vision returns a plan within the planner rules; list only returns own visions; editing and deleting at each level; another user gets 404; bottle capacity equals activity count; oversized title is rejected. All pass.

## T3: Backend: complete activity and game rules

**Goal:** the core loop works end to end on the server.
**May change:** `backend/src/modules/game/`, `backend/src/modules/activities/`, `backend/src/modules/today/`, `backend/src/modules/users/` (xp, level and streak updates only), `backend/src/shared/`, `backend/src/container.ts`, `backend/src/app.ts`, tests.
**Do:**

- Pure functions in `modules/game/` for XP, level, streak (given `lastActiveDate`, today, timezone), task completion and bottle state. No database inside them. XP values and limits live in `shared/constants.ts`.
- `POST /activities/:id/complete`, `POST /activities/:id/reflection` (text 1-1000), `GET /today`, returning exactly the contract shapes. Run the completion in one DB transaction.
- Random encouragement and prompt from the lists in SPEC section 4, with the random source injected so tests are deterministic.

**Acceptance:** unit tests for: +10 XP, task bonus +20, bottle-full bonus +100 and `justFilled`, level up at 100 XP, streak (same day, next day, gap), 409 on double completion, 404 for another user's activity, `/today` ordering and counts. All pass.

## T4: Backend: badges, replan, ClaudePlanner, share

**Goal:** the P1 server features.
**May change:** `backend/src/modules/game/` (badge rules), `backend/src/modules/users/` (badge persistence and `/me` badges), `backend/src/modules/activities/`, `backend/src/modules/planner/`, `backend/src/modules/visions/`, `backend/src/shared/`, `backend/src/config.ts`, `backend/src/container.ts`, `backend/src/app.ts`, tests.
**Do:**

- Badge rules as pure functions in `modules/game/`. Award badges inside the completion transaction, return them in `newBadges` and in `/me`. Add the `reflector` check on reflection save.
- `POST /visions/:id/replan` per SPEC section 4 (keeps completed work, regenerates the rest, applies the 3-day target date rule).
- `ClaudePlanner` using the Anthropic SDK, created in `container.ts` only when `ANTHROPIC_API_KEY` is set; otherwise `MockPlanner`. Model name from env `ANTHROPIC_MODEL`. JSON-only output, zod validation, one retry, then fall back to `MockPlanner`. Never crash the request if the AI fails. Never fetch a URL that comes from user input.
- `GET /visions/:id/share`.

**Acceptance:** tests (using a fake planner, never the real API) cover each badge, replan keeping completed activities and moving dates to the future, the target-date rule, and the planner fallback. All pass.

## T5: App: scaffold, API client, login/register

**Goal:** the user can sign up and log in from the app.
**May change:** `app/lib/core/`, `app/lib/features/auth/`, `app/lib/main.dart`, `app/pubspec.yaml`, tests.
**Do:**

- `core/di/providers.dart` (the only place that wires Dio, data sources and repositories), `core/network/` (`api_client.dart`, `auth_interceptor.dart`, `api_exception.dart`), `core/storage/` (abstract `token_storage.dart` + `flutter_secure_storage` implementation), `core/theme/`, `core/widgets/` (`AppTextField`, `PrimaryButton`, `AsyncValueView`).
- `features/auth/` with `data/` (remote data source, repository impl), `domain/` (abstract repository, `User` and `AuthSession` models with `fromJson`), `presentation/` (state with `copyWith`, view model, views). Put the shared Dart models for all SPEC section 6 types in `features/<feature>/domain/` of their owning feature (Activity, Task, Mission, Vision, Bottle in `features/vision/domain/`; created now with `fromJson`, no code generation).
- `dio` client with the Bearer token interceptor; the token is stored only in secure storage and never logged. `go_router` with a redirect: logged out goes to login. API base URL comes from a config constant; non-local URLs must use HTTPS.
- Login and Register screens with validation and error messages from the API. A simple calm theme (soft blue/purple, rounded corners).

**Acceptance:** `flutter analyze` clean; at least 3 tests (model parsing, login form validation, auth redirect) plus a view model unit test with a fake repository. With the backend running, register + login works on `flutter run -d chrome`.

## T6: App: home, create vision, plan review

**Goal:** the user can create a vision and review the AI plan.
**May change:** `app/lib/features/home/`, `app/lib/features/vision/`, `app/lib/core/` (including `core/di/providers.dart` and `core/widgets/`), tests.
**Do:**

- Home: streak and level chip, horizontal bottle list (a reusable `BottleWidget` in `core/widgets/` drawn with `CustomPainter`, showing ball count), "Today" list from `GET /today`, empty states with a kind message.
- Create Vision screen, then loading, then Plan Review screen: feasibility score and note, expandable missions/tasks/activities, edit and delete using the PATCH/DELETE endpoints, "Looks good" returns home.
- Follow View -> ViewModel -> Repository interface -> Data source. Views contain no Dio and no JSON.

**Acceptance:** analyze clean; ViewModel unit tests (home and vision) with fake repositories; the flow works against the real backend.

## T7: App: vision detail, complete flow, ball drop, reflection

**Goal:** the heart of the product feels good.
**May change:** `app/lib/features/vision/`, `app/lib/features/complete/`, `app/lib/features/home/` (refresh after completion), `app/lib/core/` (including `core/di/providers.dart` and `core/widgets/`), tests.
**Do:**

- Vision Detail screen: big bottle, progress text, plan list with check buttons.
- Tapping a check calls `/activities/:id/complete`, then plays a ball-drop animation into the bottle (`AnimationController`, ball falls and settles at the right position), shows an XP toast, the encouragement text, and opens a bottom sheet with the reflection prompt, text field, "Save" (POST reflection) and "Skip".
- If `leveledUp` or `isFull`, show a small celebration dialog.
- Update Home and Today state after completion.

**Acceptance:** analyze clean; a widget test (fake repository) that completing an activity updates the ball count and shows the reflection sheet; a ViewModel unit test for the complete flow; manual run shows the animation.

## T8: App: profile, XP, streak, badges

**Goal:** the user can see their progress.
**May change:** `app/lib/features/profile/`, `app/lib/features/complete/` (show new badges), `app/lib/core/di/providers.dart`, tests.
**Do:** Profile screen with XP bar (`xpIntoLevel / 100`), level, current and longest streak, badge grid (earned vs locked, from the six codes in SPEC), logout (clears secure storage). Show new badges in the complete flow.
**Acceptance:** analyze clean; widget test for the XP bar and badge grid; ViewModel unit test with a fake repository.

## T9: App: daily reminder, share, replan banner

**Goal:** the P1 app features.
**May change:** `app/lib/features/settings/`, `app/lib/features/profile/` (reminder time setting), `app/lib/features/vision/`, `app/lib/core/di/providers.dart`, `app/pubspec.yaml`, tests.
**Do:**

- Daily local notification with `flutter_local_notifications`, time chosen in Profile (default 20:00, stored behind an abstract storage interface), skipped on web without error.
- Share: when the bottle is full, render the bottle widget to an image and share with `share_plus` together with the text from `/visions/:id/share`.
- Vision Detail shows an overdue banner when `overdueTaskCount > 0` with a kind message and a "Re-plan with AI" button calling `/replan`.

**Acceptance:** analyze clean; tests for the banner visibility and the reminder time storage (fake storage).

## T10: Integration pass and bug fixing

**Goal:** the whole product works end to end.
**May change:** anything, but fix only bugs found by the checklist. Do not change the API contract in SPEC.md.
**Do:** run the full demo script below by hand against the real backend and fix every failure. Update a `README.md` with setup and run commands for backend and app (including `.env` setup and `CORS_ORIGINS` for Flutter web).
**Demo script:** register, create vision "Learn basic English in 30 days", review plan and edit one activity, complete 3 activities (see balls, XP, streak, reflection), complete a whole task (bonus), check profile, delete the vision.
**Acceptance:** the demo script runs with no errors; `npm test`, `flutter test` and `flutter analyze` all pass; `npm audit` result is reported.

---

## PM checklist (do this after every task)

1. Run the verify commands yourself (`npm test`, `flutter analyze`, `flutter test`). Do not trust "done".
2. `git diff --stat`: did it touch only the allowed files?
3. Read its "assumptions" and "skipped" lines. Decide: accept, or send a fix prompt.
4. Run the thing: `curl` for backend tasks, `flutter run -d chrome` for app tasks.
5. If it failed, give a fix prompt with: what you did, what you expected, what happened (paste the error). Do not just say "it doesn't work".
6. Merge only when acceptance criteria are all met. Then commit yourself (the agent never runs git write commands).

## Fix-prompt template

```
Task T<n> is not accepted yet.
Expected: <acceptance criterion>
Actual: <what you saw / paste error>
Fix only this. Do not change the API contract or other files.
Re-run <verify command> and report the output.
```
