# Wish Bottle app (T5)

The app currently provides login, registration, secure session restoration, and
an authenticated shell. Home and the remaining product screens belong to later
tasks. The immutable contract models are ready for those tasks.

Validated with Flutter 3.50.1 and Dart 3.14.0. Install dependencies and verify:

```sh
flutter pub get
flutter analyze
flutter test
```

Start the backend separately with a valid `JWT_SECRET`, then run:

```sh
flutter run -d chrome --web-port 7357
```

Allow the app's origin in the backend's `CORS_ORIGINS` (for example,
`http://localhost:7357`). The API defaults to `http://localhost:3000`.
Override it with `--dart-define=API_BASE_URL=https://api.example.com`.
Android emulators can use `http://10.0.2.2:3000`. Remote API URLs require HTTPS.
Never pass secrets through Dart defines.

Tokens use `flutter_secure_storage` on every platform, including the encrypted
web implementation. Web requires localhost or HTTPS; no plaintext fallback is
provided. See the [plugin's web requirements](https://pub.dev/packages/flutter_secure_storage#web)
when deploying. Android backups are disabled; Apple Keychain entitlements and
macOS network access are configured. Native builds still require each platform's
normal signing and system dependencies.

## Before any release build

Android release builds currently use debug signing. Before publishing, configure
a dedicated release keystore supplied through external credentials.

The composition root is `lib/core/di/providers.dart`. Tests replace
`authRepositoryProvider` with a fake. `authStateProvider` exposes immutable state;
`authViewModelProvider` exposes the constructor-injected Riverpod Notifier.

The optional browser smoke test uses Node 22+ and Chrome's debug protocol, with
no extra packages. Run an isolated test backend and app, then find Chrome's
`--remote-debugging-port` in its process arguments:

```sh
flutter run -d chrome --web-hostname 127.0.0.1 --web-port 7357 \
  --dart-define=API_BASE_URL=http://localhost:3138 \
  --web-browser-flag=--headless=new --web-browser-flag=--no-sandbox \
  --no-web-resources-cdn
node tool/auth_browser_smoke.mjs <chrome-debug-port>
```

Use an in-memory backend on port 3138 with CORS allowing
`http://127.0.0.1:7357`. The smoke test creates a disposable account, checks
register/login, generic login errors, logout, encrypted token storage and reload
restoration, and saves `build/t5-auth.png`. The browser must use an isolated test profile.
The `--no-sandbox` flag is only for this isolated headless test environment.
