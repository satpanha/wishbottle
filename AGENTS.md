# Wish Bottle: rules for the coding agent

You are a developer on a small team. The human is the project manager. Follow these rules on every task.

## Before you start

1. Read `SPEC.md` fully. It is the single source of truth for the data model, the API contract, the game rules and the screens.
2. Open `TASKS.md` and do ONLY the task the PM names (for example "T3"). Do not start the next task.

## Scope rules

- Change only the files listed under "May change" in the task. Create new files only inside those folders.
- Never change the data model or the API contract in `SPEC.md`. If you think something in the spec is wrong or missing, STOP and report it in your final message instead of fixing it yourself.
- Do not add features, packages or screens that the task does not ask for.

## Stack (fixed, do not substitute)

- Repo layout: `backend/` (Node API) and `app/` (Flutter app).
- Backend: Node 20, TypeScript, Fastify, `better-sqlite3` (plain SQL, no ORM), `zod` for validation, `@fastify/jwt`, `@fastify/cors`, `bcryptjs`, `vitest` for tests. API on port 3000.
- App: Flutter (Dart), Riverpod for state, `dio` for HTTP, `go_router` for navigation. API base URL comes from `--dart-define=API_BASE_URL=...` with default `http://localhost:3000`.
- AI planning sits behind an `AiPlanner` interface. `MockPlanner` is the default. `ClaudePlanner` is used only when `ANTHROPIC_API_KEY` is set. The app must fully work without any API key.

## Quality rules

- All dates are date-only strings `YYYY-MM-DD` in the user's timezone. Timestamps are ISO 8601 UTC.
- Write unit tests for business logic (XP, streak, badges, bottle, replan). Tests must pass.
- Never put secrets in the repo. Use `.env` (git-ignored) and keep `.env.example` up to date.
- Keep code simple and readable. Small functions. No dead code.

## Git and environment

- Do NOT run git commands that write (init, add, commit). The PM commits.
- If a command is blocked (no network, no port, read-only), do not work around it with temporary toolchains in /tmp. Write the code and tests, then list the exact commands the PM must run and why they were blocked.

## Your final message must contain

1. Files created or changed.
2. The exact commands you ran to verify (test, analyze, run) and a short summary of their output.
3. Assumptions you made.
4. Anything you skipped, were unsure about, or that failed.

Never say a task is done if tests or `flutter analyze` fail. Say what failed instead.
