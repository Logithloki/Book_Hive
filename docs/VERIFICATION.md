# BookHive verification

This report covers the initial migration work on `feature/bookhive-2.0`.

| Check | Observed result |
| --- | --- |
| Public Git repositories | The Flutter client and selected Laravel backend were pushed to `feature/bookhive-2.0`. |
| Flutter dependency setup | Succeeded with Flutter 3.50.3. Windows desktop tooling was disabled for the command to avoid requiring host Developer Mode. |
| Flutter tests | Six passed. They cover HTTPS configuration, cover URL handling, a narrow onboarding flow, navigation to sign-in, and the finish screen in preview mode. |
| Static analysis | Ran and reported existing lints, including warnings about unused code. |
| Flutter web release | The JavaScript release build succeeded. A separate WebAssembly compatibility check flagged legacy web imports in dependencies. |
| Browser screenshots | Verified the first onboarding screen with the orange and gold palette. Chrome previews cover light mode at 1280 × 800 and dark mode at 390 × 844. [Desktop](screenshots/bookhive-onboarding-desktop.png) and [phone](screenshots/bookhive-onboarding-mobile.png). |
| Public web deployment | Vercel marked Flutter commit `19300ca` ready. The public URL returned HTTP 200 without authentication, and Chrome navigated to the preview finish screen. [Open the preview](https://bookhive-logith.vercel.app/). |
| Public Laravel deployment | Railway deployed backend commit `280d3d7`. The public health check returned HTTP 200. The deployed API passed the Flutter origin's CORS preflight and registration, sign-in, authenticated profile, logout, and token revocation checks using a synthetic account. [API health check](https://bookhive-api-production.up.railway.app/up). |
| Android release | The build stopped after detecting that the host lacks the Android SDK. |
| Laravel package audit | No advisories were reported for the updated PHP 8.2-compatible lockfile. |
| Mobile Laravel API tests | Two passed with 15 assertions against in-memory SQLite. They exercise registration, bearer authentication, logout and revocation, and API validation and authorization before catalog access. |
| Existing Laravel suite | The first isolated run failed tests for the legacy web application. It reported a missing Vite manifest, among other failures. |
| Live marketplace | The Railway API has a persistent volume, but its catalog returns HTTP 503 while the Atlas connection is pending. The Vercel site is still in onboarding preview mode. |

Connecting the Flutter app to the Railway API is pending successful verification of the Atlas catalog.
