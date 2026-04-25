# Trendo deployment plan (full stack)

Goal: stand up a working dev environment of all three services in AWS, end-to-end:
- `apps/backend` — NestJS backend
- `apps/ai` — Python FastAPI AI service
- `apps/frontend` — Flutter mobile app (TestFlight + Play internal first, then public)

Working assumptions (grounded in evidence from the Flutter source):
- Cloud target is AWS, matching the existing GitLab CI/CD pipeline (ECR + ECS).
- **Region is `us-east-1`** — confirmed from the prod URL hardcoded in `apps/frontend/lib/src/configurations/chopper_config.dart` (commented out): `http://fashion-app-backend-new-alb-1281574771.us-east-1.elb.amazonaws.com`.
- **A prod environment already exists.** ALB is `fashion-app-backend-new-alb-1281574771`. ECS cluster + service + ECR repos exist. Decide upfront whether to (a) take ownership of the existing infra (faster but you inherit unknowns) or (b) rebuild fresh in your own AWS account and migrate (cleaner but more work). This plan assumes (b) — adjust if the supplier hands over the AWS account directly.
- Two environments to start: `dev` and `prod`. Skip `staging` until the Flutter app has a flavor for it.
- Single AWS account, one VPC, two ECS services. Multi-account / multi-region is overkill for v1.
- **Currently HTTP, not HTTPS.** The existing prod ALB has no cert/domain in front. Adding ACM + Route53 + custom domain is a non-optional step before App Store release (iOS App Transport Security blocks plain HTTP).

## Phase 0 — Decisions before any infra work (1 day)

1. **AI repo:** `apps/ai` (gitlab.com/vadymba/fashion_ai) is canonical. The previous GitHub fork `fashion_backend` has been retired locally; its only meaningful changes (Gemini model name, README, .gitignore) were backported in commit `be893cb`.
2. **NestJS branch:** treat `develop` as canonical (full app). Leave `master` alone — it's the gutted client deliverable. Re-tag from `develop` for prod.
3. **Pick the IaC approach.** Two paths:
   - **Fast path:** click everything in the AWS console, get a dev environment up in days. Re-do as IaC later.
   - **Right path:** Terraform from day one. Slower start (~2 days extra), but every environment after dev is one `terraform apply`. Recommend the right path unless there's pressure to demo this week.
4. **Pick a domain.** You'll need at least `api.<domain>` for NestJS, ideally `ai.<domain>` (private/internal) for the Python service, and a marketing/landing domain for the Flutter app's `APP_FRONT` env var (used in transactional emails). Confirm whether Trendo already owns a domain or you need to register one.

## Phase 1 — AWS account + tooling (½ day)

1. AWS account with admin SSO access for the team.
2. CLI access locally: AWS SSO, `aws-vault` or similar.
3. If going Terraform: state bucket + DynamoDB lock table; bootstrap repo `trendo-infra/`.
4. Route53 hosted zone for the domain.

## Phase 2 — Network + base IAM (½–1 day)

1. VPC with two public + two private subnets across two AZs.
2. NAT gateway, IGW, route tables.
3. Security groups: `sg-alb`, `sg-ecs`, `sg-rds`, `sg-redis`, `sg-mq`. Default-deny; explicit ingress per pair.
4. IAM: ECS task execution role, ECS task role per service, GitLab CI deploy role.

## Phase 3 — Data services (1 day, in parallel with Phase 4)

These have to exist before the apps boot. None depend on the apps.

1. **RDS Postgres** (`db.t4g.medium` for dev, larger for prod). TLS enabled — the global CA bundle is already in `apps/backend/src/certs/global-bundle.pem`, no extra work. Output `DB_HOST/PORT/USERNAME/PASSWORD/DATABASE`.
2. **ElastiCache Redis** (`cache.t4g.small` for dev). Encryption in transit on, password auth on. Output `REDIS_HOST/PORT/PASSWORD`, set `REDIS_TLS=true`.
3. **Amazon MQ — RabbitMQ flavor** (`mq.t3.micro` for dev). Output `AMQP_HOST/PORT/USER/PASS/VHOST`, `AMQP_SECURE=true`.
4. **S3 bucket** for image uploads. Public read NOT required — NestJS uploads, then passes signed/public URLs to the AI service. Decide: presigned URLs (more secure) vs. public bucket (simpler). The current code passes plain URLs, so a public-read prefix is the path of least resistance for v1.

## Phase 4 — Container infra (1–2 days, in parallel with Phase 3)

1. **ECR repos:** one per service (`trendo-be`, `trendo-ai`). Lifecycle policy to expire untagged images after 7 days.
2. **ECS cluster** (Fargate). One cluster, two services.
3. **Service: NestJS backend.** Task def with `awslogs` driver, `512 CPU / 1024 MB` for dev. Health check `GET /health`. Container port 3000.
4. **Service: Python AI.** Task def, `1024 CPU / 2048 MB` for dev (Gemini calls + ChromaDB load). Health check `GET /`. Container port 8000.
5. **ALB** with two listeners: 443 → `api.<domain>` → NestJS target group; consider keeping the AI service behind an internal ALB or no public exposure at all (see Phase 7 hardening).
6. **ACM cert** for `*.<domain>`.

## Phase 5 — Secrets + env vars (½ day)

Use AWS Secrets Manager (one secret per environment, JSON-encoded), and have ECS task definitions reference them via `secrets`.

1. Populate the NestJS secret with all values from `app-config.service.ts` — Postgres, Redis, RabbitMQ, S3, JWT, Apple, Google, SMTP, the five `AI_*_URL` values, plus the external API keys. There are ~40 to fill.
2. Populate the Python AI secret: `OPENAI_KEY`, `GEMINI_API_KEY`, `FAL_KEY`, `BETTERSTACK_SOURCE_TOKEN` (+ optionally `GEMINI_IMAGE_MODEL`, `LOG_LEVEL`).
3. Set `AI_*_URL` on the NestJS side to the Python service's internal hostname (private DNS or internal ALB), e.g. `http://trendo-ai.local:8000/recommendations/v3`.
4. **Stop copying `.env` into the Docker image** — change `apps/backend/Dockerfile` to drop the `COPY .env .env` line. ECS will inject from Secrets Manager.

## Phase 6 — Third-party signups (parallelizable, ½ day total)

These can be done at any time, ideally in parallel with infra work.

OpenAI (paid plan with `gpt-4.1-mini` access; if unavailable, accept `gpt-4o-mini` fallback and make a code change in the AI repo), Google Cloud (Gemini API + OAuth client + service account JSON), Apple Developer (paid; generate `.p8` Sign-In key), FAL.ai, Better Stack (Logtail source), SMTP provider (SES if staying in AWS — easiest), BigDataCloud, WeatherAPI, the shopping API (figure out which provider — env var name only tells you `SHOPPING_API_*`; check `shopping.service.ts` on develop for the actual provider). Cloudflare Turnstile + Google reCAPTCHA only if you intend to enable bot protection at launch.

## Phase 7 — CI/CD (1 day)

1. **NestJS:** the existing `.gitlab-ci.yml` already does ECR push + ECS update. You'll need to set GitLab CI/CD variables: `ENV_FILE_DEV`, `ENV_FILE_PROD`, `PROD_AWS_ACCESS_KEY_ID`, `PROD_AWS_SECRET_ACCESS_KEY`, `PROD_AWS_DEFAULT_REGION`, `PROD_AWS_ECR_DOMAIN`, `PROD_AWS_ECR_REPOSITORY`, `PROD_AWS_ECS_CLUSTER`, `PROD_AWS_ECS_SERVICE`, plus `SSH_*` for the dev container if you keep the SSH-deploy path.
2. **Python AI:** the existing `.gitlab-ci.yml` in `apps/ai/` (canonical) already does ECR push + ECS update. Same kind of variables: `ENV_FILE_DEV`, `ENV_FILE_PROD`, AWS creds, ECR + ECS names. Same SSH variables for the dev SSH-deploy path.
3. **Migrations:** NestJS auto-runs migrations on container start (`migrationsRun: true` in `app-config.service.ts`). First boot will create all 33 tables and seed reference data. Don't add a separate migration step.
4. **Decision:** keep `appspec.yml` / CodeDeploy or drop it. The CI uses ECS update-service directly, so `appspec.yml` looks unused. Remove unless you confirm something else relies on it.

## Phase 8 — First boot + cross-service smoke (½ day)

1. Push tag `v.0.0.24-dev` (or any non-prod tag) to trigger CI.
2. Watch CloudWatch logs for boot. Expected: NestJS runs 33 migrations, seeds the admin user (note: change `admin@gmail.com / admin123!` immediately, see Phase 9), connects to Postgres/Redis/RabbitMQ; Python service loads ChromaDB and registers routes.
3. Hit `https://api.<domain>/health` — should return DB + RabbitMQ healthy.
4. Hit the Python service's `/docs` Swagger UI directly (from a bastion or via port-forward — should NOT be reachable from the public internet).
5. Round-trip: from inside the VPC, call NestJS → make it call FastAPI. Easiest is `POST /outfits/...` (whatever endpoint maps to `outfit.service.ts`). If the round-trip works, the integration contract is intact.

## Phase 9 — Pre-frontend hardening (1–2 days)

Do these before the frontend connects, not after.

1. **Rotate the seeded admin user.** `app.module.ts` `OnApplicationBootstrap` creates `admin@gmail.com / admin123!` if the user table is empty. Either change the seed, delete the seed, or rotate the password the moment the table is non-empty.
2. **Add minimal auth to the Python AI service.** Even a shared header secret (`X-Internal-Token`) checked in a FastAPI dependency is enough — FastAPI is currently public-by-default and every endpoint hits paid APIs. If the Python service is in a private subnet with no public ingress, this is lower-risk but still worth doing.
3. **Add timeout + retry to NestJS HTTP client.** `src/common/services/http.service.ts` has no timeout; one slow Gemini call holds an Express connection. Add `axios.create({ timeout: 30000 })` and a single retry on 5xx for the AI calls.
4. **Lock CORS.** `main.ts:13` currently does `cors: true`. Replace with `cors: { origin: process.env.CORS_ORIGIN?.split(',') ?? false }` and set `CORS_ORIGIN` in `.env` (will be filled when frontend lands).
5. **Move ChromaDB to a volume.** Currently `server_app/chroma_db/chroma.sqlite3` is committed and rebuilt each container start. Mount an EFS volume (or an EBS-backed task) at `/app/server_app/chroma_db` so vector state survives. If you don't, you'll need to re-run `/vectorization` after every deploy — paid OpenAI calls.

## Phase 10 — DNS + cutover (¼ day)

1. Route53 records: `api.<domain>` → ALB; `ai.<domain>` only if you want a public DNS for the AI service (otherwise leave it on the internal ALB / service discovery name).
2. Verify cert; verify cert renewal is automatic (ACM does this).

## Phase 11 — Frontend (Flutter mobile app)

The frontend lives in `apps/frontend/` — a Flutter app (`com.trendo.trendoapp`, v1.0.2+26). Local git repo on `main`, no remote yet (push to your own when ready). See `apps/frontend/CLAUDE.md` for the deep-dive.

The good news: the Flutter app is feature-complete and matches every NestJS endpoint we already deployed. The bad news: it has hardcoded config and several "gated off until release" toggles to flip.

**Pre-publish source-code changes (must do before any release build):**

1. **Set up environment switching.** `lib/src/configurations/chopper_config.dart:35` has the API base URL hardcoded. Replace with `--dart-define=API_URL=<...>` (read at build time via `String.fromEnvironment`) or set up Flutter flavors with separate `main_dev.dart` / `main_prod.dart`. Don't ship more builds with hardcoded URLs.
2. **Disable AppsFlyer debug mode.** `lib/main.dart:14-28` has `showDebug: true` — flip to `false` for release builds (or make it conditional on `kReleaseMode`).
3. **Decide on subscriptions.** `purchaseProduct()` returns early; `startSubscriptionListening()` is commented out in `app.dart`. Either finish the IAP wiring (test on TestFlight + Play Console internal track) or hide the subscriptions UI.
4. **Add crash reporting.** Sentry (`sentry_flutter`) or Firebase Crashlytics. Wire it in `main.dart` before `runApp`.
5. **Verify the privacy/ToS URLs.** `lib/src/constants/external_links.dart` points at `cloverandfox.com`. App Store reviewers will check these — make sure they resolve and match Trendo's privacy policy.

**Account/team takeover (parallel with the source changes):**

6. **Apple Developer Team `77J44Y3YCS`** — request transfer or migrate `com.trendo.trendoapp` to your own team. Generate new signing certs and provisioning profiles. Also generate a new Sign-In-with-Apple `.p8` key under your team and update the NestJS env (`APPLE_PRIVATE_KEY`, `APPLE_TEAM_ID`, `APPLE_KEY_ID`).
7. **App Store Connect app `6745490683`** — transfer to your account. Update App Store listing metadata.
8. **Firebase project `trendo-fashion`** — transfer ownership; or create a new Firebase project, swap `GoogleService-Info.plist` + `google-services.json`, and rotate Google OAuth client IDs across `Info.plist` / `google-services.json` / NestJS env (`GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`).
9. **AppsFlyer account** with dev key `dcRDxzQhgFsR9yiaRAhsgf` — transfer or replace key in `main.dart`.
10. **Android signing keystore** — `app/key.properties` is missing from the archive. Either get it from the supplier (preserves existing app signature) or generate a new one (forces Play App Signing migration if the app is already on the Play Store).

**Backend wiring after the FE source changes are in:**

11. Add the Flutter app's API host to `CORS_ORIGIN` in NestJS env. Mobile apps don't actually trigger CORS, but you'll thank yourself later if you also use the same backend from a web admin panel.
12. Set `APP_FRONT` to your deployed mobile app store URL or marketing site (used in email templates for password reset, etc.).
13. Update OAuth callback URLs in Google Cloud Console + Apple Developer to point at `com.trendo.trendoapp` and your new domain (if any). For mobile apps, callbacks are typically the bundle ID with a custom URL scheme, not a web URL.

**Build & ship:**

14. CI/CD for Flutter — there is none. Pick one: GitHub Actions (cheap, Linux-only for Android, macOS for iOS), Codemagic (Flutter-specific, easiest), or fastlane (most flexible). Recommendation for a fresh team: GitHub Actions with `flutter-action`, plus a separate macOS runner for iOS builds.
15. First TestFlight build under your team — verify Sign-In-with-Apple, Google Sign-In, IAP, image upload (camera + library), and an end-to-end outfit check round-trip (Flutter → NestJS → FastAPI → OpenAI → Gemini → response back).
16. First internal Play Console track build — same verification.
17. Public release.

**Open questions to confirm with the supplier before you ship:**

- Was push notifications (FCM) intentionally not implemented in Flutter, or was it dropped? Backend-side it's wired (Firebase project has GCM enabled).
- Is `cloverandfox.com` Trendo's site or a placeholder?
- Do you need the existing Android keystore (preserves signature) or are you OK starting fresh (forces Play App Signing migration)?
- Apple Sign-In service ID — is it the same as the bundle ID `com.trendo.trendoapp`, or is there a separate "Sign in with Apple" service ID configured?

## Critical-path summary

```
Phase 0 (decisions)
    ↓
Phase 1 (AWS access) ──┬─ Phase 6 (third-party signups, parallel)
    ↓                  │
Phase 2 (network)      │
    ↓                  │
Phase 3 (data) ── Phase 4 (container infra)
    ↓                  ↓
Phase 5 (secrets) ─────┘
    ↓
Phase 7 (CI/CD)
    ↓
Phase 8 (first boot smoke)
    ↓
Phase 9 (hardening)
    ↓
Phase 10 (DNS)
    ↓
Phase 11 (Flutter release: TestFlight, Play internal, public)
```

**Realistic timing:** 1.5–2 weeks of focused work for one engineer comfortable with AWS. Half that if the team has someone who's deployed NestJS + FastAPI on ECS before. Add a week if you go the Terraform-from-day-one route, but you save that week back the next time you stand up an environment.

## Risks worth calling out

- **No infrastructure-as-code in the repos.** Whatever the supplier currently runs on can't be replicated by reading the code. You're rebuilding the AWS layer from inferences. Plan for one or two surprises (e.g. a magic queue exchange name, a non-default Postgres extension). The existing prod ALB name `fashion-app-backend-new-alb-1281574771` and region `us-east-1` are the only confirmed facts.
- **`admin@gmail.com / admin123!` will get auto-seeded on first boot.** It's a minor risk in private VPCs but unacceptable if anything is ever exposed publicly. Phase 9 step 1 is non-optional.
- **`gpt-4.1-mini` may not be on your OpenAI plan.** If the AI service 500s with model-not-found, swap to `gpt-4o-mini` in `clothes_recognition.py`, `ai_stylist_client.py`, and the recommendation modules.
- **HTTP → HTTPS migration is mandatory before iOS release.** Apple's App Transport Security blocks plain HTTP; the prod ALB currently has no cert. Add ACM cert + Route53 + custom domain (e.g. `api.trendo.app`) before sending the Flutter app to TestFlight.
- **Apple Developer Team transfer can take days.** The current team `77J44Y3YCS` owns the bundle ID `com.trendo.trendoapp`. Apple's transfer flow has a manual review step. Start this early so it's not on the critical path.

## What this plan deliberately doesn't include

- Provisioning a staging environment (do it after first dev deploy works).
- Multi-region or DR (not needed for v1).
- Observability stack beyond CloudWatch (Sentry/Loki/Prometheus deps are in the code; configuring them is post-MVP).
- Load testing (no traffic yet).
