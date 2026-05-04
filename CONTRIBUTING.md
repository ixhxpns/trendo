# Contributing to Trendo

This is a private monorepo for the Trendo fashion app: Flutter mobile, NestJS backend, FastAPI AI service, Next.js admin (incoming), Terraform IaC. Read this before opening a PR.

## Repo layout

| Path | What |
| --- | --- |
| `apps/frontend/` | Flutter mobile app (`com.trendo.trendoapp`) |
| `apps/backend/` | NestJS backend — what the Flutter app talks to |
| `apps/ai/` | Python FastAPI AI service (called internally by NestJS only) |
| `apps/admin/` | Next.js web admin dashboard (Phase 12) |
| `infra/` | Terraform for AWS account `537359336804` (eu-west-1) |
| `docs/` | Spec PDFs from owner (AI, backend, design) |
| `CLAUDE.md` | Workspace map (root + per-app) |
| `FEATURES.md` | Master feature catalog (current + new + spec) |
| `DEPLOYMENT_PLAN.md` | AWS deployment phasing |

## Local dev — full stack

See memory: `project_local_dev_setup.md` for the long-form recipe. Short version:

```sh
cd /path/to/Trendo

# 1. Local infra (Postgres, Redis, RabbitMQ, MinIO via docker-compose)
docker compose -f docker-compose.dev.yml up -d

# 2. Backend
cd apps/backend
HUSKY=0 yarn install
yarn start:dev   # listens on :3001

# 3. AI service
cd apps/ai/server_app
python3.12 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
pip install beautifulsoup4 webdriver-manager   # missing from supplier requirements
uvicorn main:app --host 127.0.0.1 --port 8000

# 4. Flutter (in another terminal)
cd apps/frontend
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run -d <iphone-sim-udid> --dart-define=API_URL=http://localhost:3001
```

## Branching

- `main` is canonical. CI deploys backend + AI to ECS on every push to `main` with changes under `apps/backend/**` or `apps/ai/**`.
- Branch naming: `<type>/issue-<n>-<short-slug>` where type is one of `fix`, `feat`, `chore`, `docs`. Example: `fix/issue-7-http-timeout-retry`.
- Open a PR per issue. Reference the issue with `Closes #<n>` in the description.

## Commit style

- Subject line: imperative, ≤72 chars (e.g. "Add HTTP timeout to backend wrapper")
- Body: explain the **why**, not the **what**. The diff already shows what.
- Co-author line for AI-assisted commits.

## Testing

The supplier's code has nearly zero tests. We're slowly adding them. New code should include:

| Layer | Test framework | Naming |
| --- | --- | --- |
| Backend | Jest + supertest | `*.spec.ts` (unit), `*.e2e-spec.ts` (e2e) |
| AI service | pytest | `apps/ai/server_app/tests/test_*.py` |
| Flutter | flutter_test | `apps/frontend/test/*_test.dart` |
| Terraform | (manual `terraform plan` review) | — |

Run before pushing:

```sh
# backend
cd apps/backend && yarn lint && yarn test

# AI
cd apps/ai/server_app && pytest

# flutter
cd apps/frontend && flutter test
```

## Deployment

- **Backend + AI:** push to `main` triggers GitHub Actions → ARM64 image → ECR → ECS rolling update. Watch with `gh run watch`.
- **Infra:** `cd infra && terraform plan && terraform apply`. Review the plan before apply.
- **Flutter:** manual builds for now. CI/CD planned (Codemagic or fastlane).

## When you change something here

1. **DTO / Pydantic field name?** Update both ends of the chain (Flutter ↔ NestJS, NestJS ↔ FastAPI). Field-name drift is silent — FastAPI 422s with no clear root cause.
2. **New env var on backend?** Add to `apps/backend/src/common/services/app-config.service.ts`, `.env.example`, AND `infra/secrets.tf` (so it lands in production). Bump the backend ECS task definition.
3. **New AI endpoint?** Update `apps/ai/server_app/main.py`, the AI service `CLAUDE.md`, and add the call in NestJS via `apps/backend/src/common/services/http.service.ts` with appropriate timeout.
4. **Touching `apps/ai/server_app/chroma_db/chroma.sqlite3`?** Don't — it's gitignored. The persistent vector DB lives on EFS in production (issue #9).
5. **AWS infra?** Plan first. State is in `s3://trendo-tf-state-537359336804`. Locking is S3-native (Terraform 1.10+).

## Asking for help

- Check `FEATURES.md` for what's built / specced / outstanding.
- Check `CLAUDE.md` for the architectural context.
- For deployment specifics, `DEPLOYMENT_PLAN.md`.
- Open an issue with the `area:*` label that fits.
