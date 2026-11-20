# Wish Bottle: Codex task briefs

Run one task at a time. Start Codex in the repo root and paste:
`Read AGENTS.md and SPEC.md, then do task T<n> from TASKS.md only.`

| Task | What | Needs | Priority |
|---|---|---|---|
| T0 | Repo setup and skeleton | nothing | P0 |
| T1 | Backend: database + auth | T0 | P0 |
| T2 | Backend: visions, plan CRUD, MockPlanner | T1 | P0 |
| T3 | Backend: complete activity, XP, streak, level, bottle, reflection, `/today` | T2 | P0 |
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
- `backend/`: `package.json`, `tsconfig.json`, `src/server.ts` with Fastify, CORS enabled, `GET /health` returning `{ ok: true }`. Scripts: `dev`, `build`, `test`. One vitest test for `/health`.
- `app/`: run `flutter create --org com.wishbottle --project-name wish_bottle app`. Remove the demo counter code but keep it compiling.
- Add `backend/.env.example` with `PORT`, `JWT_SECRET`, `ANTHROPIC_API_KEY`, `DATABASE_FILE`.
**Acceptance:** `cd backend && npm test` passes; `npm run dev` serves `/health`; `cd app && flutter analyze` has no errors.

## T1: Backend: database and auth
**Goal:** users can register and log in.
**May change:** `backend/`.
**Do:**
- `src/db.ts`: open SQLite from `DATABASE_FILE`, run `schema.sql` containing ALL tables from SPEC section 5 (create them all now).
- `src/auth/`: register, login (bcryptjs, JWT via `@fastify/jwt`), an `authenticate` hook that sets `request.user.id`.
- `GET /me` and `PATCH /me` returning the `User` type (badges empty for now, `xpIntoLevel` and `xpForNextLevel` computed).
- zod validation; errors in the contract's format; duplicate email returns 409.
**Acceptance:** tests cover register, duplicate email, login success, wrong password (401), `/me` with and without token. All pass.

## T2: Backend: visions, plan CRUD, MockPlanner
**Goal:** create a vision and get a saved, editable plan.
**May change:** `backend/src/visions/`, `backend/src/planner/`, `backend/src/server.ts`, tests.
**Do:**
- `AiPlanner` interface and `MockPlanner` exactly per SPEC section 7 (deterministic, obeys all planner rules, caps at 60 activities, one task per day).
- Endpoints: `POST/GET /visions`, `GET/PATCH/DELETE /visions/:id`, mission/task/activity CRUD from the contract. Users can only access their own data (404 otherwise).
- `Vision` and `VisionSummary` shapes with `bottle` and `overdueTaskCount` computed.
**Acceptance:** tests cover: create vision returns a plan within the planner rules; list only returns own visions; editing and deleting at each level; another user gets 404; bottle capacity equals activity count. All pass.

## T3: Backend: complete activity and game rules
**Goal:** the core loop works end to end on the server.
**May change:** `backend/src/game/`, `backend/src/activities/`, `backend/src/today/`, `backend/src/server.ts`, tests.
**Do:**
- Pure functions in `src/game/` for XP, level, streak (given `lastActiveDate`, today, timezone), task completion and bottle state. No database inside them.
- `POST /activities/:id/complete`, `POST /activities/:id/reflection`, `GET /today`, returning exactly the contract shapes. Run the completion in one DB transaction.
- Random encouragement and prompt from the lists in SPEC section 4.
**Acceptance:** unit tests for: +10 XP, task bonus +20, bottle-full bonus +100 and `justFilled`, level up at 100 XP, streak (same day, next day, gap), 409 on double completion, `/today` ordering and counts. All pass.

## T4: Backend: badges, replan, ClaudePlanner, share
**Goal:** the P1 server features.
**May change:** `backend/src/badges/`, `backend/src/planner/`, `backend/src/visions/`, `backend/src/game/`, tests.
**Do:**
- Badge awarding inside the completion transaction, returned in `newBadges` and in `/me`. Add the `reflector` check on reflection save.
- `POST /visions/:id/replan` per SPEC section 4 (keeps completed work, regenerates the rest).
- `ClaudePlanner` using the Anthropic SDK, only active when `ANTHROPIC_API_KEY` is set. Model name from env `ANTHROPIC_MODEL`. JSON-only output, zod validation, one retry, then fall back to `MockPlanner`. Never crash the request if the AI fails.
- `GET /visions/:id/share`.
**Acceptance:** tests (using a fake planner, never the real API) cover each badge, replan keeping completed activities and moving dates to the future, target-date rule, and the planner fallback. All pass.

## T5: App: scaffold, API client, login/register
**Goal:** the user can sign up and log in from the app.
**May change:** `app/`.
**Do:**
- Folders: `lib/core` (api client, config, theme), `lib/features/auth`, `lib/features/...` per feature, `lib/models`. Dart models for all types in SPEC section 6 with `fromJson`.
- `dio` client with the Bearer token interceptor; token stored with `flutter_secure_storage` (or `shared_preferences` if secure storage fails on web). Riverpod providers. `go_router` with a redirect: logged out → login.
- Login and Register screens with validation and error messages from the API.
- A simple calm theme (soft blue/purple, rounded corners).
**Acceptance:** `flutter analyze` clean; at least 3 widget or unit tests (model parsing, login form validation, auth redirect). With the backend running, register + login works on `flutter run -d chrome`.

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

## Fix-prompt template
```
Task T<n> is not accepted yet.
Expected: <acceptance criterion>
Actual: <what you saw / paste error>
Fix only this. Do not change the API contract or other files.
Re-run <verify command> and report the output.
```
