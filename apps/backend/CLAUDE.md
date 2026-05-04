# apps/backend

NestJS / TypeScript backend for the Trendo fashion app. Auth, user/item/outfit data, image uploads to S3, and an HTTP client to the Python FastAPI AI service (`apps/ai/`). The Flutter mobile app (`apps/frontend/`) talks only to this service.

> **⚠️ master branch is gutted. The real app lives on `develop`.**
>
> Commit `ea2c3f3` ("fixs for the client", merged 2025-11-24) deleted **every feature module** from master: auth, user, item, outfit, ai-stylist, inspiration, brand, calendar, body-measurements, code, color, weather, shopping, subscription, etc. (~28 modules). What remains on master is an infrastructure shell — `app.module.ts` + `app.controller.ts` (one route: `GET /public/time`) + `common/` utilities.
>
> The full app — including all integration with the Python AI service — is on `origin/develop`. Run `git checkout develop` (or branch from there) to do real work. Document and reason about the develop branch unless someone confirms master is the new source of truth.

## Stack

- Node 20 (Volta-managed: 20.12.2; Dockerfile uses `node:20-alpine`)
- TypeScript 4.3.5
- NestJS 8 (Express adapter)
- TypeORM 0.3.10 + PostgreSQL (`pg` 8.8) — entity discovery pattern `src/**/*.model.ts`, snake_case naming strategy, migrations auto-run on startup from `src/database/migrations/`
- Redis (`@nestjs-modules/ioredis`, `cache-manager` 3.6.3) — cache + distributed locks
- BullMQ (`@nestjs/bullmq` 10) — job queues
- RabbitMQ (`@golevelup/nestjs-rabbitmq` 3.3) — inter-service events; exchanges enumerated in `src/common/enums/`
- AWS S3 (`@aws-sdk/client-s3` 3.563, `nest-aws-sdk`, `sharp` 0.34) — image storage, JPEG flatten/resize on upload
- Auth: `@nestjs/jwt` 9 + `passport` + `passport-jwt`. Apple Sign In (receipt validation, key-pair via `APPLE_PRIVATE_KEY`), Google OAuth + service account
- Mail: `@nestjs-modules/mailer` 1.8 + Handlebars; templates in `templates/` (8 .hbs files: forgot, verify-email, change-email, change-password, efa, etc.)
- Observability: Sentry (`@sentry/node` 7), Winston + Loki, Prometheus (`@willsoto/nestjs-prometheus`), `@nestjs/terminus` health checks
- Validation: `class-validator` 0.13 + `class-transformer` 0.5; global `ValidationPipe({ transform: true, forbidUnknownValues: true })`
- WebSockets: `@nestjs/websockets` + `socket.io` 4.5
- Crypto/payments deps installed: `ethers` 6, `ethereumjs-wallet`, `@opensea/seaport-js` 4, `@nowpaymentsio/nowpayments-api-js`, `coinpayments`. Usage on master is zero (master is gutted). On develop, confirm before assuming any of these are wired.

## Layout (master shell — but see develop note above)

```
apps/backend/
├── src/
│   ├── main.ts                       # Bootstrap, port APP_PORT||3000, CORS=true (wide open)
│   ├── application/
│   │   ├── app.module.ts             # On master: only PublicController. On develop: ~28 feature modules.
│   │   └── app.controller.ts         # GET /public/time
│   ├── common/
│   │   ├── decorators/               # @AllowUnauthorized, @HttpUser, @Lock, @SubscriptionCheck, validators
│   │   ├── filters/                  # HttpExceptionFilter
│   │   ├── interceptors/             # http-response, locker (Redis lock), serialization
│   │   ├── models/abstract.entity.ts # id + createdAt + updatedAt base
│   │   ├── modules/health/           # GET /health (DB + RabbitMQ checks)
│   │   ├── services/
│   │   │   ├── app-config.service.ts # ⚠️ all env vars defined here (~lines 22–293)
│   │   │   ├── http.service.ts       # Wraps @nestjs/axios. ⚠️ no timeout/retry/circuit-breaker
│   │   │   ├── s3.service.ts         # Multer + sharp; uploads to users/{id}/{folder}/{ts}_{name}
│   │   │   ├── lock.service.ts       # Redis distributed lock with exponential backoff
│   │   │   └── redis-cache.service.ts
│   │   └── ...
│   └── certs/global-bundle.pem       # AWS RDS global CA (loaded when DB_SSL=true)
├── templates/                        # Handlebars email templates
├── scripts/
│   ├── after_install.sh              # cd /home/ubuntu/app
│   └── application_start.sh          # docker-compose up -d
├── appspec.yml                       # AWS CodeDeploy (deploys to /home/ubuntu/app)
├── docker-compose.yml                # Pulls from ECR; uses external 'services-network'
├── Dockerfile                        # node:20-alpine, single stage, copies .env into image (⚠️)
├── .gitlab-ci.yml                    # 5 stages: install → preparation → build_app → build_push_image → deploy
├── nest-cli.json
├── tsconfig.json                     # ⚠️ strict checks disabled
├── tsconfig.build.json
├── package.json
└── yarn.lock
```

On **develop**, `src/application/modules/` adds: `aesthetic`, `ai-stylist` (outfit-check), `auth`, `body-measurements`, `brand`, `calendar`, `category`, `child-theme`, `code`, `color`, `expectation`, `geocoding`, `inspiration`, `item`, `mail`, `occasion`, `outfit`, `patterns`, `shopping`, `statistics`, `style`, `subcategory`, `subscription`, `supercategory`, `user`, `wear`, `weather`, `wishlist`.

## Routes

**On master:**
- `GET /public/time` — `app.controller.ts:7-12`
- `GET /health` — `common/modules/health/health.controller.ts:22-32` (DB + RabbitMQ probes)

**On develop:** every feature module in the list above contributes its own controller. The most load-bearing for the AI integration are listed under "Integration with the AI service" below.

Global response envelope (from `common/interceptors/http-response.interceptor.ts:20-39`):
```json
{ "isError": false, "status": 200, "data": <payload> }
```
The `/health` endpoint is special-cased to skip wrapping (`common/filters/http-exception.filter.ts:17`).

## Build & run

```sh
yarn install
cp .env.example .env   # ⚠️ .env.example is empty; populate from app-config.service.ts
yarn start:dev         # nest start --watch
# or
yarn build && yarn start:prod
```

Other scripts: `start`, `start:debug`, `build`, `lint` (eslint --fix), `test`, `test:watch`, `test:cov`, `test:e2e`. The Jest config in `package.json:133-149` references `*.spec.ts`; **no spec files currently exist** on master.

Container:
```sh
docker build -t apps/backend .
# CMD: yarn start:prod
```
The Dockerfile copies `.env` into the image (secret leak in image layers — see Gotchas). docker-compose pulls from `${AWS_ACCOUNT_ID}.dkr.ecr.${S3_REGION}.amazonaws.com/${ECR_REPOSITORY}:${IMAGE_TAG}`.

## Environment variables

`.env.example` is **empty** (0 bytes). Read `src/common/services/app-config.service.ts:22-293` for the authoritative list. The high-impact groups:

| Group | Vars |
| --- | --- |
| App | `APP_NAME`, `APP_PORT`, `APP_HOST`, `APP_FRONT`, `NODE_ENV` |
| Postgres | `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DATABASE`, `DB_SSL`, `ENABLE_ORM_LOGS` |
| JWT | `JWT_SECRET`, `JWT_EXPIRES_IN`, `JWT_REFRESH_EXPIRES_IN` |
| Google | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_CALLBACK_URL`, `GOOGLE_SERVICE_ACCOUNT_EMAIL`, `GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY` |
| Apple | `APPLE_CLIENT_ID`, `APPLE_TEAM_ID`, `APPLE_KEY_ID`, `APPLE_PRIVATE_KEY`, `APPLE_PROD_URL`, `APPLE_SANDBOX_URL`, `APPLE_SPECIFIC_SHARED_SECRET` |
| SMTP | `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM` |
| RabbitMQ | `AMQP_SECURE`, `AMQP_USER`, `AMQP_PASS`, `AMQP_HOST`, `AMQP_PORT`, `AMQP_VHOST` |
| Redis | `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`, `REDIS_PREFIX`, `REDIS_TLS` |
| S3 | `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_REGION`, `S3_BUCKET`, `S3_ENDPOINT` |
| **AI service URLs** | `AI_RECOMMENDATION_URL`, `AI_RECOGNITION_URL`, `AI_STYLIST_URL`, `AI_INSPIRATION_URL`, `AI_PORTRET_MODEL` |
| External APIs | `BIGDATACLOUD_API_KEY`, `BIGDATACLOUD_ENDPOINT`, `WEATHERAPI_API_KEY`, `WEATHERAPI_ENDPOINT`, `SHOPPING_API_KEY`, `SHOPPING_API_ENDPOINT` |

`AppConfigService` throws on missing values — startup fails fast.

## Integration with the AI service (develop branch)

| File (origin/develop) | Env var | FastAPI route hit |
| --- | --- | --- |
| `src/application/modules/outfit/outfit.service.ts:116` | `AI_RECOMMENDATION_URL` | `POST /recommendations/v2` or `/v3` |
| `src/application/modules/item/services/item.service.ts:63` | `AI_RECOGNITION_URL` | `POST /clothes_recognition` |
| `src/application/modules/ai-stylist/outfit-check.service.ts:115,167` | `AI_STYLIST_URL` | `POST /ai_stylist_quick_insights` |
| `src/application/modules/inspiration/inspiration.service.ts:35,69` | `AI_INSPIRATION_URL` (+ `/search` suffix appended in code) | `POST /inspiration/`, `POST /inspiration/search` |
| `src/application/modules/user/services/user.service.ts:92` | `AI_PORTRET_MODEL` | `POST /models/portrait` |

Each env var is a **full URL** (route path baked in). `AI_INSPIRATION_URL` is a base URL — the service appends `/search` itself.

The image flow: NestJS uploads to S3 first (`s3.service.ts`, `users/{userId}/{folder}/{ts}_{name}`), then passes the S3 URL to FastAPI in the JSON payload. FastAPI fetches it.

## CI/CD (`.gitlab-ci.yml`, 187 lines)

Stages: `install` → `preparation` → `build_app` → `build_push_image` → `deploy`.

- **dev** (push to `develop`): writes `$ENV_DEV` → builds image → pushes to GitLab Container Registry → SSH to remote → stops old container, runs new on port 3000.
- **prod** (tag matching `v.X.Y.Z`): writes `$ENV_PROD` → builds → pushes to AWS ECR → `aws ecs update-service --force-new-deployment`. Uses `PROD_AWS_ACCESS_KEY_ID`, `PROD_AWS_SECRET_ACCESS_KEY`, `PROD_AWS_DEFAULT_REGION`, `PROD_AWS_ECS_CLUSTER`, `PROD_AWS_ECS_SERVICE`.

Tests do not run in CI. Lint does not run in CI either.

`appspec.yml` is AWS CodeDeploy config (the actual prod deploy seems to be ECS via the GitLab pipeline; CodeDeploy may be legacy or used elsewhere — confirm).

## Conventions

- **Module-per-feature** under `src/application/modules/<name>/` (on develop): `<name>.controller.ts`, `<name>.service.ts`, `<name>.module.ts`, `dtos/`, `models/`, `repository/`, optionally `strategies/`, `enums/`, `subscribers/`.
- **Path aliases:** `@/*` and `@Common/*` (in `tsconfig.json`).
- **Single quotes, trailing commas everywhere**, 4-space indent, ESLint enforced via lint-staged on commit (Husky 8 + lint-staged 13). The ESLint config is 478 lines — sonarjs, unicorn, import-order, NestJS rules, `@typescript-eslint/recommended-requiring-type-checking`.
- **Auth opt-in pattern:** `@AllowUnauthorized()` on routes that should skip the auth guard. Default behavior is "auth required" — but **no global guard is registered on master**; on develop the guard registration must come from a feature module (likely `AuthModule`). Verify that's still the case before relying on it.
- **Distributed locks** via `@Lock(prefix)` decorator → Redis. Default per-user scope, exponential backoff, 5s TTL. Use for endpoints that must serialize per-user (e.g., subscription state changes).
- **Custom validators** registered: `@Unique`, `@Exists`, `@Match`. Used in DTOs.
- **Premium AI access contract:** `GET /outfit/recommendation/:occasionId`, `GET /outfit/recommendation/selected/:occasionId`, `POST /outfit-check/recommendation`, `POST /outfit-check/recommendation/:occasionId`, `POST /inspiration/recommendation`, and `POST /inspiration/recommendation-input` are premium-gated via `@SubscriptionCheck(['trendo_pro'])`. `POST /outfit-check/non-auth-recommendation/:occasionId` remains the free unauthenticated entrypoint. Logged-in users without a valid subscription get `1/day` free access under resource key `premium_ai_daily`; failures return structured error codes `SUBSCRIPTION_REQUIRED` or `FREE_TIER_LIMIT_REACHED`.

## Blast radius

- **`src/common/services/app-config.service.ts`** — every env var the app reads passes through here. Adding a config consumer means adding a getter here too. Renaming an env var is a startup-failure radius.
- **`src/common/services/http.service.ts`** — every outbound HTTP (S3 image fetch, AI service calls) goes through this. **No timeout, no retry, no circuit breaker.** A slow Gemini call holds an Express connection. If you add a long-running AI route, add a `timeout` here first.
- **`AI_*_URL` env vars** — full URLs baked in env. A wrong port/host only surfaces at first call. Consider adding a startup ping or `/health` extension that probes the AI service.
- **Image upload contract** — `s3.service.ts:62-68` flattens transparency to white and re-encodes JPEG q=100. Multer enforces 5 MB and `.jpg/.jpeg/.png` only. Changing this affects what FastAPI sees.
- **`OnApplicationBootstrap` in `app.module.ts` (develop)** seeds an `admin@gmail.com` user with password `admin123!` if the user table is empty. **Do not use that DB in any environment without immediately rotating that account.**
- **CORS is `cors: true`** in `main.ts:13` — every origin allowed. Tighten before public exposure.
- **TypeScript strict checks are off** (`strictNullChecks: false`, `noImplicitAny: false` in `tsconfig.json`). Refactors don't get the safety net you'd expect.
- **The `master ↔ develop` divergence** is one-way: develop → master. **Merging master into develop deletes every feature module.** Never do that.

## Gotchas

- **`.env.example` is empty.** New devs have to read `app-config.service.ts` to learn what's required. Fix this.
- **`.env` is `COPY`d into the Docker image** (`Dockerfile:7`). Secrets persist in image layers and ECR. Switch to runtime injection or build args.
- **`global-bundle.pem`** is the AWS RDS global CA. The DB connection enables TLS only when `DB_SSL=true` and loads the cert from `src/certs/global-bundle.pem` (also copied to `dist/certs/` in the Dockerfile). If you regenerate or move that file, update both `app-config.service.ts` and the Dockerfile.
- **No tests** in `src/`. Jest is configured but unused.
- **No request-level logging** on outbound AI calls. `http.service.ts:50` logs only `console.error`. Add structured logging via Winston before this becomes a debug bottleneck.
- **Migrations auto-run on startup** (`migrationsRun: true`). A bad migration ships at deploy and runs immediately. There's no separate migration step in CI.
- **`feature/clientBehaviourFix` is the branch responsible for gutting master.** The merge commit description says "fixs for the client" — likely a deliverable to a third-party client. **If you're working for the Trendo team itself, you almost certainly want `develop`, not master.**

## When you change something here

1. **Confirm your branch.** Master is a shell. Real work goes on `develop` (or a branch off `develop`).
2. If you change anything under `src/application/modules/{outfit,item,ai-stylist,inspiration,user}/`, you may be changing the contract with the FastAPI service. Cross-check `../ai/server_app/core/helpers/schemas.py` for the matching Pydantic model. Also check `../frontend/lib/src/domain/models/dtos/` for the Flutter DTO that consumes this API.
3. New env var? Add a getter in `app-config.service.ts` and document it both here and in `.env.example`.
4. Tag prod with `v.X.Y.Z` — that triggers the ECS rollout. Don't tag without rotating `$ENV_PROD` if any secret changed.
