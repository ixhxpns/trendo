# Trendo workspace

The full stack of the Trendo fashion app. Each subfolder also has its own `CLAUDE.md`.

## Repos at a glance

| Folder | Role | Stack | Source |
| --- | --- | --- | --- |
| `apps/frontend/` | Flutter mobile app (`com.trendo.trendoapp`, v1.0.2+26 — actively shipped) | Flutter ^3.8, Dart 3.8, flutter_bloc, go_router, chopper, Firebase, AppsFlyer, IAP | Plain archive (no remote yet) — supplier delivery 2025-11-24, locally git-init'd |
| `apps/backend/` | App backend (NestJS) — what the Flutter app talks to | Node 20, NestJS 8, TypeORM/Postgres, Redis, RabbitMQ, S3 | gitlab.com/vadymba/fashion-app-be — `develop` is canonical, `master` is gutted client deliverable |
| `apps/ai/` | AI/ML service (FastAPI) — proxied behind NestJS | Python 3.12, FastAPI, ChromaDB, OpenAI, Gemini, FAL | gitlab.com/vadymba/fashion_ai (note: remote name is the original `fashion_ai`; local folder renamed for consistency) |

There used to be a `fashion_backend/` folder — a near-duplicate GitHub fork of the AI service. The two functional differences (Gemini default model name, extended README) have been backported to `apps/ai/` (commit `be893cb` "Backport fixes from GitHub fork (fashion_backend)") and the fork's local copy has been removed. The GitHub remote `github.com/VolodyaAndrushchak/fashion_backend` continues to exist on the server — leave it or archive it via the GitHub UI.

## End-to-end data flow

```
Flutter app  (com.trendo.trendoapp, iOS + Android)
    │  HTTPS (currently HTTP — release blocker)
    │  Bearer token, refresh-on-401
    │  Image uploads via multipart/form-data
    ▼
┌──────────────────────────────────────────┐
│  apps/backend  (NestJS, ECS, port 3000)│   AWS us-east-1
│  • Auth (email, Google, Apple)           │   ALB: fashion-app-backend-new-alb-1281574771
│  • Users, items, outfits, calendar       │   RDS Postgres + Redis + RabbitMQ + S3
│  • Wardrobe, inspiration, shopping       │
│  • AI stylist proxy + IAP receipt check  │
│  • CALLS Python AI internally            │
└──────────────┬───────────────────────────┘
               │  HTTP POST  (S3 image URL + structured payload)
               ▼
┌──────────────────────────────────────────┐
│  apps/ai  (FastAPI, ECS, port 8000)│
│  • /clothes_recognition                  │
│  • /recommendations/v2 + /v3             │   ChromaDB persistent client
│  • /ai_stylist_quick_insights            │
│  • /inspiration/ + /inspiration/search   │
│  • /models/portrait                      │
└──────────────┬───────────────────────────┘
               │
               ▼
   OpenAI · Google Gemini · FAL · Better Stack (logs)
```

The Flutter app **only** talks to NestJS. It never reaches FastAPI directly. NestJS uploads images to S3 first, then passes the S3 URL to FastAPI in the request body.

## Production exists already (per Flutter source)

`apps/frontend/lib/src/configurations/chopper_config.dart` has a commented-out URL pointing at the existing prod deploy: `http://fashion-app-backend-new-alb-1281574771.us-east-1.elb.amazonaws.com`. So:

- AWS region is **us-east-1**.
- Backend is behind an ALB named `fashion-app-backend-new-alb-1281574771`.
- ECS cluster + service exist. ECR repos exist. CI/CD has been deploying to them.
- **Currently HTTP, not HTTPS** — needs ACM cert + custom domain.
- Same architecture for the AI service (separate ECS service, internal-only).

## Existing third-party accounts (need ownership transfer)

| Account | Identifier | Where it's wired |
| --- | --- | --- |
| Apple Developer Team | `77J44Y3YCS` | iOS signing, Sign-In-with-Apple, App Store provisioning |
| App Store Connect app | `6745490683` | `apps/frontend/lib/main.dart` (AppsFlyer), App Store listing |
| Firebase project | `trendo-fashion` | `apps/frontend/ios/GoogleService-Info.plist`, `apps/frontend/android/app/google-services.json` — Sign-In + GCM enabled, Analytics off |
| Google Cloud OAuth project | `455877966162` | OAuth consent + iOS/Android/server clients |
| AppsFlyer | dev key `dcRDxzQhgFsR9yiaRAhsgf`, app ID `6745490683` | `apps/frontend/lib/main.dart:14-28` |
| AWS account | (need to discover) | runs ECS, ECR, RDS, ElastiCache, MQ, S3, ALB, etc. in us-east-1 |
| OpenAI / Gemini / FAL / Better Stack | (need to discover) | env vars on the Python service |
| Postgres CA bundle | bundled | `apps/backend/src/certs/global-bundle.pem` — AWS RDS global CA |
| Privacy/ToS hosting | `cloverandfox.com` | `apps/frontend/lib/src/constants/external_links.dart` — verify this is Trendo's domain |

## Cross-stack integration map

The Flutter app's API clients hit NestJS on `develop`. NestJS in turn hits FastAPI. Field-name contracts run the full chain.

| Flutter API client | NestJS controller (origin/develop) | NestJS env var | FastAPI route |
| --- | --- | --- | --- |
| `auth_api_client.dart` | `auth/auth.controller.ts` | (none) | — |
| `profile_api_client.dart` | `user/controllers/user.controller.ts` (with `child.controller.ts`) | `AI_PORTRET_MODEL` (only on portrait gen) | `POST /models/portrait` |
| `wardrobe_api_client.dart` (items) | `item/item.controller.ts` | `AI_RECOGNITION_URL` | `POST /clothes_recognition` |
| `wardrobe_api_client.dart` (outfits) | `outfit/outfit.controller.ts` | `AI_RECOMMENDATION_URL` | `POST /recommendations/v2` or `/v3` |
| `ai_stylist_api_client.dart` | `ai-stylist/outfit-check.controller.ts` | `AI_STYLIST_URL` | `POST /ai_stylist_quick_insights` |
| `inspiration_api_client.dart` | `inspiration/inspiration.controller.ts` | `AI_INSPIRATION_URL` (+ `/search`) | `POST /inspiration/`, `POST /inspiration/search` |
| `shopping_api_client.dart`, `subscriptions_api_client.dart`, preferences | various NestJS modules | (uses external `SHOPPING_API_*` for shopping; Apple/Google receipt verification for subscriptions) | — |

## Blast radius — where a change ripples

- **DTO field names** — both legs of the chain (Flutter ↔ NestJS, NestJS ↔ FastAPI Pydantic) check by field name. A rename on any side that isn't propagated yields silent `null` decode results, a 422, or a generic `"Request error"` log line. There is no shared schema package.
- **`com.trendo.trendoapp` bundle ID** — embedded in iOS Info.plist, Android applicationId, Firebase configs, OAuth client IDs, App Store Connect app ID, AppsFlyer config, and Apple Sign-In capability. Changing it is a multi-system migration.
- **Backend hostname** — currently `fashion-app-backend-new-alb-1281574771.us-east-1.elb.amazonaws.com`. Hardcoded in Flutter. CORS allowlist in NestJS. OAuth callback URLs in Google + Apple consoles. Any move to a custom domain has to update all four.
- **NestJS `master` vs `develop`.** Master is the stripped client deliverable (one route: `GET /public/time`). All real work goes on develop. Merging master back into develop *deletes every feature module*. Direction must always be develop → master.
- **`AI_*_URL` env vars in NestJS** — full URLs with route paths baked in. Wrong port/host fails at first call.
- **`server_app/chroma_db/chroma.sqlite3` is committed binary**. Container rebuild = vector DB resets unless mounted as a volume (it isn't in `docker-compose.yml`). Re-running `/vectorization` is a paid OpenAI call.
- **No HTTP timeout/retry/circuit-breaker on NestJS → AI calls** (`apps/backend/src/common/services/http.service.ts`). A slow Gemini call holds an Express connection.
- **No auth on FastAPI**. Network placement is the only access control. If the AI service ever gets a public ingress, anyone with the URL can run up the OpenAI/Gemini bill.

## Working branches and canonical sources of truth

- **`apps/backend`** → work on `develop`. Don't touch `master` unless you're explicitly preparing a stripped-down client deliverable.
- **`apps/ai`** → work on `master`. The latest commit `be893cb` (your own) has the Gemini model name fix backported from the now-deleted GitHub fork. The local `develop` branch exists but is identical to master.
- **`apps/frontend`** → fresh git repo on `main` branch, no remote yet. Initial commit `95ebf51` imports the supplier delivery as-is.

## Top risks before going to production

1. **HTTP not HTTPS** — backend ALB is HTTP. iOS App Transport Security will reject release builds without a workaround. Fix by putting an ACM cert + Route53 record + custom domain in front of the ALB, then redeploy Flutter with the new HTTPS URL.
2. **Single hardcoded API URL in Flutter, no environment switching.** Build flavors / `--dart-define` mechanism is required before you can have working dev + prod builds simultaneously.
3. **`AppsFlyer.showDebug: true`** in production. Disable.
4. **In-app purchases are gated off** in `apps/frontend/lib/src/ui/screens/subscriptions/...` and `app.dart`. If you're shipping with subscriptions, finish that integration. If not, hide the UI.
5. **No crash reporting** anywhere in the stack. Add Sentry (Flutter + NestJS + FastAPI all have packages or SDKs).
6. **`admin@gmail.com / admin123!`** auto-seeded by `OnApplicationBootstrap` in NestJS develop. Rotate or remove before any environment is exposed.
7. **No FastAPI auth.** Even a shared header secret reduces the blast radius from "anyone can run up the OpenAI bill" to "you have to leak the secret to do that."
8. **No tests anywhere.** Field-name drift between Flutter ↔ NestJS ↔ FastAPI has zero safety net.

## Common commands

| Task | Command | From dir |
| --- | --- | --- |
| Run Flutter dev | `flutter run` (after `pub get`, `gen-l10n`, `build_runner build`) | `apps/frontend/` |
| Run NestJS dev | `yarn start:dev` (after `yarn install`, `.env`, Postgres up) | `apps/backend/` |
| Run AI service dev | `uvicorn main:app --reload --port 8000` (after pip install) | `apps/ai/server_app/` |
| Build Flutter Android release | `flutter build appbundle --release` | `apps/frontend/` |
| Build Flutter iOS release | `flutter build ios --release` | `apps/frontend/` |
| NestJS lint | `yarn lint` | `apps/backend/` |
| Streamlit AI demo | `streamlit run main.py` | `apps/ai/streamlit/` |

## When making changes — checklist

- Touching a DTO/Pydantic field? Update both ends of the chain it lives on (Flutter ↔ NestJS, or NestJS ↔ FastAPI). Field-name drift is silent.
- New env var on NestJS? Add it to `app-config.service.ts` *and* `.env.example` *and* the GitLab CI variables.
- Working in `apps/backend/`? Verify your branch — master is a shell, develop is the real app.
- Bumping the Flutter version? Bump the `+N` build number too. App Store and Play Store both reject duplicate build numbers.
- Changing the backend hostname? Update CORS allowlist (NestJS), the OAuth callback URLs (Google + Apple consoles), and the Flutter Chopper config in lockstep.

## See also

- `apps/frontend/CLAUDE.md` — Flutter-specific config, native settings, build commands
- `apps/backend/CLAUDE.md` — NestJS routes, database, CI/CD, env vars
- `apps/ai/CLAUDE.md` — AI service routes, ChromaDB, prompts
- `DEPLOYMENT_PLAN.md` — phased rebuild plan for fresh AWS environment
