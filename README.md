# BookHive

Discover. Read. Exchange.

BookHive is a Flutter book marketplace for readers in Sri Lanka. The client uses Provider with a Laravel 12 API. The backend stores accounts and Sanctum tokens in SQL and keeps listings and cart data in MongoDB.

The interface uses burnt orange on cream in light mode and honey gold on espresso in dark mode. IBM Plex Sans and Source Serif 4 ship with the app.

[Open the public onboarding preview](https://bookhive-logith.vercel.app/).

![BookHive onboarding in a desktop browser](docs/screenshots/bookhive-onboarding-desktop.png)

[Phone-sized dark-mode screenshot](docs/screenshots/bookhive-onboarding-mobile.png)

## Development

1. Use Flutter 3.50.3 for the current branch and install the Android SDK if building an APK.
2. Set up the [Laravel backend](https://github.com/Logithloki/Book_Store/tree/feature/bookhive-2.0) with isolated development databases and HTTPS. Set `BOOKHIVE_WEB_ORIGINS` on the API to the HTTPS origins allowed to run the browser client.
3. Run `flutter pub get`. Set `API_BASE_URL` to your verified HTTPS Laravel URL ending in `/api` and pass it as a Dart define.

```powershell
flutter run --dart-define="API_BASE_URL=$env:API_BASE_URL"
flutter analyze
flutter test
flutter build web --release --dart-define="API_BASE_URL=$env:API_BASE_URL"
```

The API address is public build configuration. Keep database credentials, signing keys, and deployment secrets on their respective hosts.

The Vercel build runs `scripts/build-web.sh`. Set the `API_BASE_URL` build variable to enable account and catalog flows. A build without it opens the public onboarding preview.

The [project audit](docs/PROJECT_AUDIT.md) records the baseline repositories, API gaps, and remaining verification. Browser sign-in is scoped to the current tab session and requires sign-in again after a page reload.

The [change summary](docs/CHANGE_SUMMARY.md) lists new files and explains the main frontend and API changes.

**Author** Logith Sivakumar
