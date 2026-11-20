# Wish Bottle: rules for the coding agent

You are a developer on a small team. The human is the project manager. Follow every rule below on every task.

## Before you start

1. Read `SPEC.md` fully. It is the single source of truth for the data model, API contract, game rules and screens.
2. Open `TASKS.md` and do ONLY the task the PM names (for example "T3"). Do not start the next task.
3. Before writing a helper, search the repo for an existing one and reuse it.

## Scope rules

- Change only the files listed under "May change" in the task.
- Never change the data model or API contract in `SPEC.md`. If it looks wrong or missing, STOP and report it in your final message.
- Do not add features, packages or screens that the task does not ask for.

## Stack (fixed, do not substitute)

- Repo layout: `backend/` (Node API) and `app/` (Flutter app).
- Backend: Node 20, TypeScript (strict), Fastify, `better-sqlite3` (plain parameterized SQL, no ORM), `zod`, `@fastify/jwt`, `@fastify/cors`, `@fastify/helmet`, `@fastify/rate-limit`, `bcryptjs`, `vitest`. Port 3000.
- App: Flutter (Dart), Riverpod, `dio`, `go_router`. No code generation (no freezed, no build_runner).
- AI planning sits behind an `AiPlanner` interface. `MockPlanner` is the default; `ClaudePlanner` only when `ANTHROPIC_API_KEY` is set. The app works without any key.

## Backend architecture: layers and dependency injection

```
backend/src/
  app.ts          buildApp(container) -> Fastify instance (used by index.ts AND tests)
  container.ts    composition root: the ONLY place that creates repositories, services, planner
  config.ts       reads + validates env once with zod; fails fast on a missing/short JWT_SECRET
  shared/         errors.ts (AppError + codes), validate.ts, dates.ts, ids.ts, constants.ts
  plugins/        security.ts (helmet, cors, rate limit), auth.ts, errorHandler.ts
  modules/<feature>/
    <feature>.routes.ts       HTTP only: validate input with zod, call service, return DTO
    <feature>.service.ts      business rules only: no HTTP objects, no SQL
    <feature>.repository.ts   SQL only: parameterized queries, returns plain objects
    <feature>.schemas.ts      zod schemas and DTO types
    <feature>.mapper.ts       DB row -> DTO (snake_case -> camelCase), one place
    <feature>.test.ts
```

Rules:

- Dependency direction: routes -> service -> repository. Never skip a layer, never go backwards.
- Services receive their dependencies through the constructor (repositories, planner, clock). They never import the database or `process.env` directly.
- `buildApp` takes a container, so tests can pass an in-memory database and fake planner.
- One module per feature: `auth`, `users`, `visions`, `activities`, `today`, `planner` (port + adapters).
- Business rules (XP, streak, badges) are small pure functions in `modules/game/`, with no database access.

## Flutter architecture: MVVM + dependency injection

```
app/lib/
  main.dart                 runApp(ProviderScope(child: App()))
  core/
    di/providers.dart       composition root: the ONLY place that wires Dio, data sources, repositories
    network/                api_client.dart, auth_interceptor.dart, api_exception.dart
    storage/                token_storage.dart (abstract) + secure implementation
    widgets/                shared reusable widgets (AppTextField, PrimaryButton, AsyncValueView)
    theme/  utils/
  features/<feature>/
    data/                   <feature>_remote_data_source.dart (HTTP only), <feature>_repository_impl.dart
    domain/                 <feature>_repository.dart (abstract interface), immutable entities/models
    presentation/
      <feature>_state.dart        immutable state class with copyWith
      <feature>_view_model.dart   Riverpod Notifier/AsyncNotifier: holds state, calls the repository interface
      views/ and widgets/         UI only
```

Rules:

- Flow: View -> ViewModel -> Repository (interface) -> Data source. Never skip a layer.
- Views only watch state and call ViewModel methods. No `Dio`, no JSON, no business logic, no navigation decisions based on rules inside widgets.
- ViewModels depend on repository INTERFACES, received through Riverpod providers (constructor injection). They never construct repositories, never import `dio`, never use `BuildContext`.
- All wiring lives in `core/di/providers.dart` so tests can override any provider with a fake.
- Every ViewModel gets unit tests with a fake repository.

## Security: OWASP Top 10 (required on every task)

Before finishing, check your own code against each item and fix problems.

- **A01 Broken access control:** every route except `/auth/*` and `/health` requires auth. Every `:id` route verifies the row belongs to the logged-in user via ONE shared helper; otherwise return 404. Never trust a `userId` from the request body.
- **A02 Cryptographic failures:** bcrypt cost 12 (lower only via config in tests). JWT secret from env, at least 32 chars, with an expiry (for example 7 days). Never return `password_hash`. No secrets in the repo or in the app.
- **A03 Injection:** parameterized SQL only. Never build SQL with string concatenation or template literals. Validate every body, query and param with zod.
- **A04 Insecure design:** limit sizes: title max 200, description max 2000, reflection max 1000, request body max 100 KB. Rate limit globally and stricter on `/auth/*`.
- **A05 Security misconfiguration:** helmet enabled. CORS uses an allowlist from env, never `*` outside development. Error responses never include stack traces or SQL errors. Debug off in production.
- **A06 Vulnerable components:** only add packages the task needs. Report the result of `npm audit` in the final message.
- **A07 Authentication failures:** login errors are generic ("invalid email or password"). Brute force is rate limited. Tokens expire.
- **A08 Software and data integrity:** zod schemas use `.strict()` so unknown fields are rejected (no mass assignment). Validate all AI planner output with zod before saving it.
- **A09 Logging and monitoring:** log auth failures and server errors. Never log passwords, tokens or `Authorization` headers (use the logger's redact option).
- **A10 SSRF:** never fetch a URL that comes from user input.
- **Flutter extras:** token in secure storage only, never in logs; no API keys or secrets in the app; no `print` of tokens or personal data; use HTTPS for any non-local API URL.

## Code quality: short, readable, reusable

- A function does one thing and is at most 25 lines. A file is at most 200 lines (hard cap 250). Split if larger.
- Never copy-paste logic. The second time you write something, extract it (ownership check, error responses, date helpers, mappers, shared widgets).
- Names describe intent. No comments that repeat the code. No dead or commented-out code.
- No magic numbers: XP values, limits and defaults live in `constants.ts` / `constants.dart`.
- No `any` in TypeScript and no `dynamic` in Dart, except at the JS ON boundary.
- Prefer small pure functions for rules; keep side effects at the edges (routes, repositories).

## Git and environment

- Do NOT run git commands that write (init, add, commit). The PM commits.
- If a command is blocked (no network, no port, read-only), do not work around it with temporary toolchains in /tmp. Write the code and tests, then list the exact commands the PM must run and why they were blocked.

## Your final message must contain

1. Files created or changed.
2. The exact commands you ran to verify and a short summary of their output.
3. Security self-check: one line per OWASP item A01-A10 (pass, fail or not applicable, with a file reference).
4. The longest function and the longest file you wrote (name and line count).
5. Assumptions you made.
6. Anything skipped, unsure or failing, and the commands the PM must run.

Never say a task is done if tests or `flutter analyze` fail. Say what failed instead.
