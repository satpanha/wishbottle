# T10 integration and release review

Reviewed on 2026-12-04 on `main`, with the existing uncommitted T9 reminder/session
changes preserved. This report distinguishes automated checks, real HTTP/browser
verification, and native-device work that is still unverified.

## Issues fixed

1. `/today` lost completed steps when a vision became completed or archived.
   Completed counts now include every vision status, as required by SPEC.
2. Deleting incomplete activities, tasks or missions left stale completion state.
   Edits now recompute tasks and bottles inside the injectable transaction runner,
   reuse the replan rules, award no progress, and preserve first-fill timestamps.
3. An auth listener was disposed during state-provider rebuilds, so reminders
   could remain enabled after session expiry. Its lifetime now follows the stable
   ViewModel provider, including when auth state has no UI listener.
4. Completing the final overdue task left an obsolete replan banner. Dismissing
   completion now reloads authoritative vision state.
5. The Profile cache missed a badge earned by saving the fifth reflection.
   Successful saves now refresh Profile through a composition-root callback.
6. Fixed the reminder repository lint. Corrected browser helpers for merged Flutter
   semantics, viewport scrolling, input focus and completion celebration timing.
7. Replaced the unrelated README and supplied every server configuration key in
   `backend/.env.example`. The JWT secret and optional API credentials are empty.
8. Removed the Android template's debug signing key from release builds. Release
   artifacts require private production signing before distribution.

No API/schema changes, packages, screens, or UI redesigns were introduced.

## Verification commands and results

Commands below run from the indicated directory. Logs use `/tmp/wishbottle-t10-*`.

| Directory | Command | Result |
|---|---|---|
| backend | `npm test` | 39 files, 259 tests passed |
| backend | `npm run typecheck && npm run build` | Passed |
| backend | `npm audit --json` | Zero vulnerabilities, including development dependencies |
| backend | `npm audit --omit=dev --json` | Zero runtime vulnerabilities |
| app | `flutter analyze` | No issues |
| app | `flutter test` | 154 tests passed |
| app | `flutter build web --dart-define=API_BASE_URL=http://localhost:3000` | Passed |
| app | `flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:3000` | Passed; APK compilation only |
| app | `flutter build apk --release --dart-define=API_BASE_URL=https://qa.example.invalid` | Passed; unsigned release APK |
| app | `flutter test test/smoke/vision_backend_smoke.dart` | Passed against the real backend |
| app | `node test/browser/completion_browser_smoke.mjs 9222` | Passed against the real backend |
| app | `node test/browser/integration_browser_smoke.mjs 9222` | Extended journey awaiting final result |
| root | `curl --fail --silent http://localhost:3000/health` | `{"ok":true}` |
| root | `curl --fail --silent http://localhost:3001/health` | `{"ok":true}` with `npm run dev` |
| root | `git diff --check` | Passed |

The first regression run reproduced six backend failures before the progress fixes.
Initial Flutter runs exposed the auth-reminder failure, a replan test that did not
await its HTTP load, and stale-state regressions. These now pass. One overloaded
backend run timed out in architecture/history tests; the complete rerun passed
without increasing timeouts or weakening assertions.
Fast browser automation also exercised the global 100-request/minute limit and
received 429 at sharing. The extended journey is paced to respect that limit;
server throttling was not weakened.

The real API used an isolated in-memory SQLite database and MockPlanner. The
compiled server was started from `backend/` with:

```sh
NODE_ENV=development DATABASE_FILE=:memory: JWT_SECRET=t10-ephemeral-local-verification-secret PORT=3000 CORS_ORIGINS=http://localhost:8080 ANTHROPIC_API_KEY= npm start
```

This is a disposable verification value, not a deployment credential. The dev
startup check used the same isolation with `PORT=3001` and `npm run dev`.
The app was served with:

```sh
python3 -m http.server 8080 --bind 127.0.0.1 --directory app/build/web
google-chrome --headless=new --no-sandbox --disable-dev-shm-usage --remote-debugging-port=9222 --user-data-dir=/tmp/wishbottle-t10-chrome http://localhost:8080
```

The Chrome sandbox flag applied only to the isolated QA browser process. Production
browser or server configuration was not changed. Original sandbox SDK/cache,
network and port restrictions were retried with approved escalation. No alternate
toolchains were installed in `/tmp`.

## T0–T9 acceptance evidence

| Task | Verified evidence | Remaining verification |
|---|---|---|
| T0 | Health test, real dev/compiled startup, Flutter analysis | None for these checks |
| T1 | Registration, duplicates, login, generic errors, auth/profile tests | None for tested API behavior |
| T2 | Planner constraints, own-only access, all CRUD levels, bottle counts; real Flutter repository flow | None for tested API behavior |
| T2R | Architecture, DI, strict validation, ownership, injection, rate-limit and logger tests; audits | Deployment configuration review |
| T3 | XP/task/full bonuses, exact thresholds, all streak cases, atomicity, duplicate completion, today/timezone tests | Streak changes across actual days were simulated with injected clocks |
| T4 | Six badges, replan preservation/conflicts/midnight/budget/target-date rules, fake-Claude validation/retry/fallback | Live paid Claude was not called |
| T5 | Auth ViewModel, forms, redirect, parsing, secure-token/session tests | Native secure-storage behavior on devices |
| T6 | Create/review/edit/delete and navigation tests; real backend repository test | Extended browser result below |
| T7 | Widget animation, ball counts, reflection Save/Skip, celebrations, Home/Today refresh; browser completion | Physical-device animation performance |
| T8 | XP bar, six badge states, logout and shared Profile/Home tests | None for tested widgets |
| T9 | Banner, share rendering/adapters, reminder persistence, permissions, DST, account switches, cleanup retries and resume tests | Native notification delivery, reboot and system share sheets |

The complete browser demo additionally checks three completions produce 50 XP
(10 + 30 + 10), a one-day streak, profile state, and deletion. Its extended path
marks a task overdue through plan editing, replans while preserving three balls,
fills the remaining plan and checks web achievement sharing.

## OWASP assessment

- A01 PASS for reviewed code: `backend/src/common/jwt-auth.guard.ts`,
  `backend/src/shared/ownership.service.ts`; protected/foreign-ID tests pass.
- A02 PASS for reviewed code: `backend/src/config.ts`, `modules/auth/auth.module.ts`,
  `app/lib/core/storage/secure_token_storage.dart`; cost 12, expiring JWT, secure storage.
- A03 PASS: `backend/src/modules/visions/plan-progress.repository.ts` and existing
  repositories use bound values. Dynamic-SQL source search found no matches.
- A04 PASS: `backend/src/shared/constants.ts`, `common/rate-limit.guard.ts`,
  `modules/visions/planner-rate-limit.guard.ts`; size and throttling tests pass.
- A05 PASS for backend configuration/tests: `backend/src/main.ts`, `config.ts`,
  `common/all-exceptions.filter.ts`. Native production signing remains a release gate.
- A06 PASS: both npm audits returned zero vulnerabilities; no dependency changes.
- A07 PASS: `backend/src/modules/auth/auth.service.ts`, `auth.module.ts`,
  `app/lib/core/network/auth_interceptor.dart`; generic errors, expiry and stale-session tests.
- A08 PASS: `backend/src/modules/planner/planner.schemas.ts`,
  `modules/visions/plan-progress.service.ts`; strict validation and transactional mutations.
- A09 PASS: `backend/src/plugins/security.ts`, `common/all-exceptions.filter.ts`;
  redaction and auth/server-error logging tests pass; no new sensitive logging.
- A10 PASS: `backend/src/modules/planner/planner.module.ts` fixes the Anthropic
  destination; user-supplied URLs are not fetched. App remote HTTP is rejected by
  `app/lib/core/network/api_config.dart`.

This is a source-and-test assessment, not an independent penetration test.

## Files created or changed by T10

Created:

- `README.md` replaced; this `T10_REPORT.md` created.
- `backend/.env.example`.
- `backend/src/modules/visions/plan-progress.repository.ts` and `plan-progress.service.ts`.
- `backend/test/plan-edit-progress.test.ts`.
- `app/test/complete/completion_sync_test.dart`.
- `app/test/browser/integration_browser_smoke.mjs`.

Modified:

- `backend/src/modules/activities/activities.repository.ts`, `activities.service.ts`.
- `backend/src/modules/today/today.repository.ts` and `backend/test/today.test.ts`.
- `backend/src/modules/visions/plan.repository.ts`, `plan.service.ts`,
  `replan.repository.ts`, `replan.service.ts`, `visions.module.ts`.
- `app/android/app/build.gradle.kts`, `app/lib/core/di/auth_providers.dart`, `vision_providers.dart`.
- `app/lib/features/settings/data/settings_repository_impl.dart`.
- `app/lib/features/vision/presentation/vision_view_model.dart`.
- `app/test/complete/completion_view_model_test.dart`, `app/test/t9/replan_session_expiry_test.dart`.
- `app/test/browser/browser_actions.mjs`, `completion_browser_smoke.mjs`.

Other reminder/session files already differed from `main` at entry. They were
preserved and tested, not represented as newly implemented T10 fixes.

## Code quality and assumptions

Backend architecture tests check reachability, unused exports, layering, functions
at most 25 lines and files at most 200 lines. A Dart AST scan found no methods or
functions above 25 lines and no files above 200 lines. Browser functions were also
measured with the TypeScript parser. Longest modified functions: `_disposed` and
browser `session`, 25 lines each. Longest modified code file:
`app/test/browser/integration_browser_smoke.mjs`, 193 lines (Dart maximum 191).
SPEC and TASKS were not edited.
The scan used `dart --packages=/home/panha/snap/flutter/common/flutter/packages/flutter_tools/.dart_tool/package_config.json /tmp/wishbottle-t10-quality.dart`.
`rg -n '(SELECT|INSERT|UPDATE|DELETE).*(\$\{|" \+)' backend/src` found no matches.

Assumptions: preserve the dirty T9 workspace; use disposable local accounts/data;
use MockPlanner without credentials; interpret native behavior verified with mocks
as automated coverage only. No git-writing commands were run.

## Release gates and PM commands

Production approval is withheld until the extended demo and native gates pass.
Only Linux and Chrome targets were available. Android debug compilation passed;
iOS compilation, real notification delivery, permission changes, reboot recovery,
and native image/text sharing remain unverified. Android release signing is
deliberately unset in `app/android/app/build.gradle.kts`; configure a private
release key before distribution. Local emulator HTTP transport policy
also requires device verification; production APIs must use HTTPS.
`/home/panha/Android/Sdk/build-tools/36.0.0/apksigner verify --print-certs app/build/app/outputs/flutter-apk/app-release.apk`
returned nonzero as expected for the unsigned artifact (missing signing manifest).
The release build emitted a missing Cupertino font-family warning from existing
dependencies; inspect adaptive icons on native devices before release.

PM: run `flutter run -d <android-device> --dart-define=API_BASE_URL=https://<qa-api>`
and repeat reminder enable/time-change/deny/resume/logout/reboot and full-bottle
sharing. Repeat on iOS using `flutter run -d <ios-device>` with the same API define.
On macOS, run `flutter build ios --no-codesign` to verify the iOS build. After signing
configuration, run `flutter build appbundle --release --dart-define=API_BASE_URL=https://<production-api>`.
Configure and smoke-test live Claude only if that provider is required for release.
