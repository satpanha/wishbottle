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
- Backend: Node 22 or newer, TypeScript (strict, `experimentalDecorators` + `emitDecoratorMetadata`), NestJS 11 with `@nestjs/platform-fastify`, `better-sqlite3` (plain parameterized SQL, no ORM), `zod`, `@nestjs/jwt`, `@nestjs/throttler`, `@fastify/cors`, `@fastify/helmet`, `bcryptjs`, `vitest` with `unplugin-swc`, `@nestjs/testing`. Port 3000.
- App: Flutter (Dart), Riverpod, `dio`, `go_router`. No code generation (no freezed, no build_runner).
- AI planning sits behind an `AiPlanner` interface. `MockPlanner` is the default; `ClaudePlanner` only when `ANTHROPIC_API_KEY` is set. The app works without any key.

## Backend architecture: NestJS modules and dependency injection
```
backend/src/
  main.ts             bootstrap: Fastify adapter, helmet, CORS, body limit and redacted logger
  app.module.ts       root module: feature imports, global guards, exception filter and interceptor
  health.controller.ts public GET /health
  config.ts           zod environment validation; fails fast on missing/short JWT_SECRET
  config/config.module.ts  provides APP_CONFIG and BCRYPT_COST
  db.ts               existing SQLite schema loader
  database/           database.module.ts owns DATABASE and shutdown;
                      transaction-runner.ts provides the injectable transaction runner
  common/             tokens.ts, common.module.ts, jwt-auth.guard.ts, rate-limit.guard.ts,
                      all-exceptions.filter.ts, zod-validation.pipe.ts,
                      query-validation.interceptor.ts, public.decorator.ts,
                      current-user.decorator.ts, id.decorator.ts
  shared/             errors, ownership service/repository, dates, validation, random types and constants
  plugins/security.ts loggerOptions helper; plugin registration belongs in main.ts
  modules/<feature>/
    <feature>.module.ts       providers, imports and exports for this feature
    <feature>.controller.ts   HTTP only: validate with ZodValidationPipe, call service, return DTO
    <feature>.service.ts      business rules only: no HTTP objects, no SQL
    <feature>.repository.ts   SQL only: parameterized queries, returns plain objects
    <feature>.schemas.ts      zod schemas and DTO types
    <feature>.mapper.ts       DB row -> DTO (snake_case -> camelCase), one place
  modules/game/       small pure functions for XP, level, streak, task and bottle state, and badges
backend/test/         feature tests and helpers/app.ts Nest test bootstrap
```
Rules:
- Dependency direction: controller -> service -> repository. Never skip a layer, never go backwards.
- Constructor injection only. Never construct services or repositories manually, or use `ModuleRef.get` in business code. Services never read `process.env` or open the database directly.
- Non-class dependencies use tokens from `common/tokens.ts`: DATABASE, APP_CONFIG, CLOCK, RANDOM, ID_GENERATOR, BCRYPT_COST, AI_PLANNER and TRANSACTION_RUNNER.
- Transactions use the injectable transaction runner. Services never call the raw database transaction API.
- Each feature owns its Nest module: `auth`, `users`, `visions`, `activities`, `today`, `planner` (port + adapters). Missions and tasks belong to `visions`; badge persistence belongs to `users`.
- Import a feature's module to inject its exported providers. Retain `forwardRef` for the existing visions/activities module dependencies. Only config and database modules use `@Global()`.
- `AI_PLANNER` is a factory provider in `modules/planner/planner.module.ts`. It returns MockPlanner until T4 adds ClaudePlanner; T4 selects ClaudePlanner only when ANTHROPIC_API_KEY is set. A framework refactor must not add T4 features.
- `AppModule` registers JwtAuthGuard and RateLimitGuard with APP_GUARD, AllExceptionsFilter with APP_FILTER, and QueryValidationInterceptor with APP_INTERCEPTOR. Public handlers use `@Public()`; ownership checks use the shared OwnershipService.
- Validate strict zod schemas through ZodValidationPipe; do not use class-validator.
- Tests use `Test.createTestingModule(...)` and override DATABASE, APP_CONFIG, AI_PLANNER, CLOCK and RANDOM with test dependencies. Keep Fastify injection and the JwtService bridge in `test/helpers/app.ts`; preserve existing behavioral assertions during framework refactors.
- Business rules in `modules/game/` stay plain TypeScript, with no Nest or database access.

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
- No `any` in TypeScript and no `dynamic` in Dart, except at the JSON boundary.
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
