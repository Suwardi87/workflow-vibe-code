# Flutter Template

Stack-specific notes for Flutter/Dart applications.

## Dev Commands
```bash
flutter pub get          # install dependencies
flutter run              # dev on connected device/emulator
flutter analyze          # VERIFY — this repo's typecheck/lint (run before committing)
flutter build apk        # release Android (flutter build ios / web / linux / macos / windows also supported)
flutter test             # run tests
```

## Verification Order
1. `flutter analyze`
2. `flutter test`

## Architecture (Feature-First)

Entry chain: `lib/main.dart` → `lib/app.dart` (`MyApp`) → `lib/routes/app_router.dart` → feature pages.

```
lib/
├── core/                 # shared across all features
│   ├── constants/        # AppConstants (appName, baseUrl)
│   ├── theme/            # AppColors, AppTheme
│   └── widgets/          # reusable widgets
├── features/<name>/      # each feature is self-contained
│   ├── pages/            # screen widgets (the only required subdir)
│   ├── models/           # data classes (optional)
│   ├── services/         # API/data access (optional)
│   └── widgets/          # feature-local widgets (optional)
└── routes/app_router.dart  # all routes centralized here
```

## Conventions
- Add a new feature by creating `lib/features/<name>/` with the subdirs it needs (not all four are required).
- Shared/cross-feature code goes in `lib/core/`. Do not duplicate it inside a feature.
- Register every screen route in `app_router.dart` (`onGenerateRoute` + named string constant). Screens take no positional args in the constructor.
- No state management package yet — `StatelessWidget`/`StatefulWidget` only. When adding one, pick it once and apply consistently; do not mix Provider + Riverpod + BLoC.
- When adding networking, add one package to `pubspec.yaml` and put calls behind a service class under the owning feature's `services/`.
- Use `flutter_lints` for analysis rules (see `analysis_options.yaml`).

## Gotchas
- `android/local.properties` is gitignored and machine-specific — it hardcodes `sdk.dir` and `flutter.sdk`. On a new machine, run `flutter create .` to regenerate it, or set paths manually. Do not commit it.
- App identifier is still the template default `com.example.app` (Android `applicationId`). iOS uses `$(PRODUCT_BUNDLE_IDENTIFIER)`. Change both before release.
- All six platform folders (android, ios, linux, macos, web, windows) are scaffolded but only mobile is the real target.
- Lints come from `package:flutter_lints/flutter.yaml` via `analysis_options.yaml`. `flutter analyze` must pass clean.