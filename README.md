# Wish Bottle

Set a vision, review a plan, and complete small activities to fill a bottle.
The API uses NestJS 11, Fastify and SQLite; the Flutter app uses Riverpod,
Dio and go_router with repositories wired in `app/lib/core/di/`.
`SPEC.md` defines the API and game rules. `TASKS.md` defines acceptance checks.

## Requirements

- Node.js 22 or newer and npm. Native SQLite dependencies may need a C++ build toolchain.
- Flutter with Dart 3.12 or newer (see `app/pubspec.yaml`).
- Chrome for the web demo; Android SDK or Xcode for native device checks.
- No AI account or API key is needed: MockPlanner is the default.

## Backend setup

Run from the repository root:

```sh
cd backend
npm ci
cp .env.example .env
node -e "console.log(require('node:crypto').randomBytes(48).toString('hex'))"
```

Put the generated value in `JWT_SECRET` in `backend/.env`. The example deliberately
leaves it empty so the API fails fast until configured. Never commit `.env`.
Then run:

```sh
npm run dev
```

The API listens on port 3000. `GET http://localhost:3000/health` returns
`{"ok":true}`. SQLite initializes all tables automatically at `DATABASE_FILE`,
relative to the backend working directory. Stop the API before copying a database
backup, or use SQLite's backup tooling to include WAL data consistently.

For a compiled build, stay in `backend/`:

```sh
npm run typecheck
npm run build
npm start
```

`npm start` reads the same `.env`. Set `NODE_ENV=production`, a fresh random
`JWT_SECRET`, an explicit HTTPS `CORS_ORIGINS` allowlist and a persistent database
path for deployment. Terminate HTTPS at the deployment's reverse proxy. Bcrypt
cost is 12 outside tests. JWTs expire after seven days.

All supported server environment variables are documented in
[`backend/.env.example`](backend/.env.example). To use Claude, set both
`ANTHROPIC_API_KEY` and `ANTHROPIC_MODEL` on the server. Invalid output is retried
once before MockPlanner fallback. Missing model configuration also uses the mock.

## Flutter app

In a second terminal, from the repository root:

```sh
cd app
flutter pub get
flutter run -d chrome --web-hostname=localhost --web-port=8080 --dart-define=API_BASE_URL=http://localhost:3000
```

The example backend CORS allowlist permits `http://localhost:8080`. Keep the
hostname and port consistent. Android emulators use
`--dart-define=API_BASE_URL=http://10.0.2.2:3000`; configure the platform's local
development transport policy if necessary. Physical devices need an HTTPS API
URL reachable from the device. Non-local HTTP URLs are rejected by the app.
`API_BASE_URL` is a compile-time define, not a value loaded from the server `.env`.

Daily reminders use local Android/iOS notifications and the device timezone.
Allow notification permission when enabling them. Web and desktop skip reminder
scheduling. Native achievement sharing captures the bottle as PNG on supported
platforms; web copies the server's achievement text to the clipboard. Tokens use
`flutter_secure_storage`; web needs a secure context such as localhost or HTTPS.

## Verification

From `backend/`:

```sh
npm test
npm run typecheck
npm run build
npm audit
npm audit --omit=dev
```

From `app/`:

```sh
flutter analyze
flutter test
flutter build web --dart-define=API_BASE_URL=http://localhost:3000
```

The opt-in real-backend test does not match `*_test.dart`, so run it explicitly
with a disposable backend on port 3000:

```sh
flutter test test/smoke/vision_backend_smoke.dart
```

Browser checks require the app served on localhost:8080 and an isolated Chrome
with remote debugging enabled. From `app/`:

```sh
node test/browser/integration_browser_smoke.mjs 9222
node test/browser/vision_browser_smoke.mjs 9222
node test/browser/completion_browser_smoke.mjs 9222
```

These checks create test accounts and delete the demo vision where specified.
Use a disposable database. Never point verification at production.

For manual acceptance: register, create "Learn basic English in 30 days" with a
target 30 days away, review and edit an activity, accept the plan, complete three
activities, save and skip reflections, confirm balls/XP/streak and the task bonus,
open Profile, then delete the vision from Edit plan. Also fill a bottle and test
sharing; move a task's due date into the past and verify replanning preserves
completed work. Native reminder delivery, reboot behavior, permission denial and
the system share sheet need checks on actual Android and iOS devices.

The T10 verification evidence, remaining device checks and release decision are
recorded in [`T10_REPORT.md`](T10_REPORT.md).
Android release artifacts are unsigned until a private release signing configuration
is supplied. The debug key is reserved for debug builds.
