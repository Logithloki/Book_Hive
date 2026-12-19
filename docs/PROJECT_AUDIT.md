# BookHive 2.0 audit

## Repository selection

| Repository | Reviewed baseline | Role |
| --- | --- | --- |
| `Book_Hive` | `14a59d4` | Flutter client |
| `Book_Store` | `dffe64b` | Selected Laravel API |
| `bookhive` | `3b52b40` | Private Laravel candidate |

Both backends use Laravel 12 and share the same catalog and cart controllers. `Book_Store` uses Laravel's standard Sanctum implementation and tracks the later MySQL user and token integration. The alternative uses a custom MongoDB token model. Keep `Book_Store`'s SQL users and MongoDB listings initially, with both databases isolated for development and the demo. Work on `feature/bookhive-2.0` in the two selected repositories.

## Integration findings at the baseline

| Flutter path | Existing Laravel behavior | Required change |
| --- | --- | --- |
| `POST /register`, `POST /login`, `GET /user`, `POST /logout`, `POST /refresh-token` | Routes exist under Sanctum where appropriate | Remove credential logging, configure API origin, verify token expiry and recovery |
| `GET /users/{id}` | No route | Expose only the user-approved contact fields through a listing-specific seller endpoint |
| `GET /books/search` | No dedicated route. The catalog supports `search` | Use `GET /books?search=…` and honor server pagination |
| `GET /books/rental` | No dedicated route. The catalog supports `type` | Use `GET /books?type=Rental` |
| `GET /books/latest`, `/books/exchange`, `/books/used` | Routes exist. Used books are queried by a condition outside the app's form values | Reconcile collection filters and response shapes |
| `GET /books/{id}`, `GET /my-books` | Routes exist with different envelopes | Preserve MongoDB string IDs and verify both decoders |
| `POST /books`, `PUT /books/{id}`, `DELETE /books/{id}` | Routes exist and creation requires a subscription value | Use validated listing attributes and verify seller permissions without activating paid services |
| `POST /books/{id}/image` | No route | Add validated image upload with listing ownership enforcement and persistent storage |
| `GET /cart`, `POST /cart/add`, `POST /cart/remove`, `POST /cart/clear` | Routes exist. Cart validation targets different collections from the models | Resolve identifiers through the models and scope operations to the signed-in user |
| `/cart/count`, `/cart/check/{id}`, `/cart/add-multiple`, `/cart/remove-multiple`, `/cart/move-to-wishlist`, `/cart/validate` | No route | Replace unused calls with existing operations and implement the cart and wishlist functions visible in the client |

## Platform and release findings

- The client stores bearer tokens in shared preferences and prints authorization headers and response bodies. Remove the logs and scope token storage to the configured API. Avoid sending credentials to the legacy host.
- Create and edit listing forms use `dart:io`, `Image.file` and path-based upload. Use picker bytes for browsers and verify file selection on Android and iOS.
- `pubspec.yaml` declares Windows-style asset paths. Check the asset bundle on Windows and Linux CI. Check locked dependency updates with `flutter pub outdated` after installing the SDK.
- The Provider theme reaches the root entry point, but screens duplicate styles and use fixed colors. The app still contains the Flutter starter counter and counter test.
- Navigation is duplicated across screens. Preserve voice and shake behavior with fallbacks for browsers and unsupported devices. Evaluate screens at narrow, landscape, and tablet widths.
- Deployment files in the baseline contain inline database settings, including credential values. Remove those values from current configuration. The account owner should rotate active credentials associated with those settings. This audit does not reproduce them.
- Browser, Android and iOS source targets exist. Compatibility requires actual builds. iOS requires macOS and Xcode.

## Implementation order

1. Configure a verified HTTPS API origin, remove sensitive logging, align catalog requests, and isolate the two development databases.
2. Stabilize registration, authentication, listing CRUD and images. Verify buyers and sellers from separate accounts.
3. Complete persistent wishlist, cart, and exchange request workflows. Test availability and ensure each account can access only its own private data.
4. Apply the shared Material 3 theme and navigation, then verify the existing screens and the added marketplace flows in light and dark modes.
5. Add licensed demo data and build automation. Run analyzer, widget tests, API integration tests and release builds before publishing the employer demo.

Use the [Flutter CLI reference](https://docs.flutter.dev/reference/flutter-cli) for the build checks and the [Laravel Sanctum documentation](https://laravel.com/php/docs/12.x/sanctum) for token and browser authentication behavior.
