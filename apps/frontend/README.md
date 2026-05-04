# Trendo Flutter app

The Flutter mobile client for Trendo. Talks to the NestJS backend at `api.trendo.fashion`.

## Build & run

```sh
flutter pub get
flutter gen-l10n
flutter pub run build_runner build --delete-conflicting-outputs
spider build   # asset constants (only when assets change)

# local dev (backend on http://localhost:3001 via docker-compose):
flutter run --dart-define=API_URL=http://localhost:3001

# prod build:
flutter build ipa --release --dart-define=API_URL=https://api.trendo.fashion
flutter build appbundle --release --dart-define=API_URL=https://api.trendo.fashion
```

## Build flags

| Flag | Default | Notes |
| --- | --- | --- |
| `API_URL` | `https://api.trendo.fashion` | Backend base URL (#15) |
| `SENTRY_DSN` | (none) | Sentry crash reporting DSN (#18, when wired) |
| `GIT_SHA` | `local` | Tag releases in Sentry |

Pass via `--dart-define=KEY=VALUE` per flag.

## See also

- `apps/frontend/CLAUDE.md` for the codebase deep-dive
- `FEATURES.md` (repo root) for the full feature catalog
