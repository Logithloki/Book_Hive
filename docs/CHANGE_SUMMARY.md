# BookHive 2.0 change summary

Flutter changes live in [Book_Hive](https://github.com/Logithloki/Book_Hive/tree/feature/bookhive-2.0). Laravel changes live in [Book_Store](https://github.com/Logithloki/Book_Store/tree/feature/bookhive-2.0). The project audit explains why Book_Store was selected.

## Files added to the Flutter client

| File | Why it exists |
| --- | --- |
| `lib/services/api_config.dart` | Selects the API from a build-time HTTPS URL, rejects the legacy host for API requests, resolves cover image paths, and defines the shared request timeout. |
| `lib/view/widgets/cover_picker.dart` | Shares image picking, file-size validation, and byte handling between the add and edit screens. Bytes work in browser uploads and mobile. |
| `test/api_config_test.dart` | Exercises URL validation and cover handling, including unsafe and legacy URLs. |
| `docs/PROJECT_AUDIT.md` | Records the backend comparison, missing or mismatched API calls, and implementation priorities. |
| `docs/VERIFICATION.md` | Reports which checks ran and the current build and integration limits. |
| `docs/CHANGE_SUMMARY.md` | Maps new and edited files to the user-facing or maintenance reason for the change. |
| `docs/screenshots/bookhive-onboarding-desktop.png` and `bookhive-onboarding-mobile.png` | Show the shipped orange and gold theme in desktop light mode and on a phone-sized dark viewport. |
| `fonts/IBMPlexSans-Regular.ttf`, `IBMPlexSans-Medium.ttf`, `IBMPlexSans-SemiBold.ttf`, `IBMPlexSans-Bold.ttf`, and `IBMPlexSans-OFL.txt` | Bundle the four interface weights and their upstream license. |
| `fonts/SourceSerif4Display-Semibold.otf` and `SourceSerif4-OFL.txt` | Bundle the editorial heading typeface and its upstream license. |
| `scripts/build-web.sh` and `vercel.json` | Build the Flutter client with a pinned SDK and publish the static output. A deployment with no API configuration uses the onboarding preview. |

## Main Flutter changes to existing files

- `lib/main.dart` checks for a saved session at startup. `lib/view/screens/get_started.dart` implements the three onboarding slides, the normal sign-in handoff, and a labeled preview finish screen for deployments without an API. `test/widget_test.dart` exercises onboarding and routing.
- `lib/themes/theme_manager.dart` and the shared controls under `lib/view/widgets/` apply the orange, cream, and gold palette and the typography to shared screen components. `web/index.html` and `web/manifest.json` set the browser theme colors. The Android manifest sets the BookHive name and disables automatic app-data backup.
- `lib/services/auth_service.dart` stores mobile tokens in platform secure storage, uses an in-memory browser session, and handles expired credentials. `cart_service.dart`, `book_service.dart`, `connectivity_service.dart`, and `lib/models/book.dart` use the central configuration, match the catalog endpoints, and handle covers without a hardcoded HTTP base address.
- The add and edit screens share cover picking with preview and upload. The book details, home, search, profile, cart, about, sign-in, registration, and settings screens use the shared theme. `pubspec.yaml`, the lockfile, and generated plugin registrations record the assets and dependencies used by the app.

## Laravel API changes

| File | Why it was added or edited |
| --- | --- |
| **New** `config/cors.php` | Reads the browser-origin allowlist from configuration so a deployed Flutter site can call the API. |
| **New** `tests/Feature/MobileAuthTest.php` | Exercises registration, bearer authentication, token revocation, and request validation in an isolated database. |
| `app/Http/Controllers/API/AuthController.php` | Validates mobile authentication, expires tokens, rotates them in a database transaction, and removes identifying logs from the profile endpoint. |
| `app/Http/Controllers/API/BookController.php` and `routes/api.php` | Validate catalog filters and pagination, check listing ownership, and add an authenticated cover-upload endpoint. |
| `app/Http/Controllers/API/CartController.php` and models under `app/Models/` | Use MongoDB models for cart and listing access and handle missing items when computing the total. |
| `composer.json` and `composer.lock` | Update dependencies while keeping PHP 8.2 as the deployment target. |
| `.env.example` and `docker-compose.yml` | Document web origins and let local containers obtain DB passwords from environment variables. |

## Deployment status

The public Vercel preview runs onboarding from Flutter commit `19300ca`. [Open BookHive](https://bookhive-logith.vercel.app/).

The Railway Laravel deployment uses persistent storage for the SQLite account database and uploaded covers. Its account endpoints passed live verification. The catalog and uploads still depend on Atlas, so the Flutter site remains in onboarding preview mode. [API health check](https://bookhive-api-production.up.railway.app/up).
