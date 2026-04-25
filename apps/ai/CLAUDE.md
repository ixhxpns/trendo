# trendo-app-ai

Python FastAPI service for fashion recommendations, image-based clothing recognition, and AI-stylist features. Backed by ChromaDB (vector store), OpenAI, Google Gemini, and FAL.

> **Naming note:** the local folder is `trendo-app-ai` for consistency with `trendo-app-be` and `trendo-app-fe`. The git remote is still the original `gitlab.com/vadymba/fashion_ai.git` (folder rename doesn't affect remote URL). When fresh-cloning, the default folder name will be `fashion_ai` unless you `git clone … trendo-app-ai`.

## Stack

- Python 3.12 (`Dockerfile` and `server_app/Dockerfile`)
- FastAPI + Uvicorn (entrypoint `server_app/main.py`)
- ChromaDB persistent client at `server_app/chroma_db/` (collection `fashion_db`, embedding model `text-embedding-3-small`)
- LlamaIndex with `llama-index-vector-stores-chroma`
- OpenAI SDK — `gpt-4.1-mini` for vision/structured outputs, `text-embedding-3-small` for vectors
- `google-genai` — Gemini image generation, default model `gemini-2.5-flash-image` (set as of commit `be893cb`)
- `fal-client` — image generation
- `instaloader` 4.12.1 + `selenium` — Instagram scraping
- `logtail-python` 0.3.4 — Better Stack centralized logging
- Streamlit (in `streamlit/`) — demo UI
- Pinned: `instaloader==4.12.1`, `pandas==2.2.2`, `webcolors==1.11.1`. Most others unpinned (see Gotchas).

## Layout

```
trendo-app-ai/
├── server_app/                       # FastAPI service (the deployed unit)
│   ├── main.py                       # All routes registered here, ~234 lines
│   ├── Dockerfile                    # python:3.12; CMD uvicorn 0.0.0.0:8000
│   ├── docker-compose.yml
│   ├── requirements.txt
│   ├── .env.example                  # Only OPENAI_KEY + FAL_KEY listed (incomplete)
│   ├── chroma_db/                    # ⚠️ binary sqlite3 committed
│   └── core/
│       ├── recommendation_system.py          # v2: ChromaDB retrieval
│       ├── recommendation_system_v3.py       # v3: + Gemini try-on swaps
│       ├── clothes_recognition.py            # OpenAI vision → structured items
│       ├── inspiration.py
│       ├── instagram_data_parsing.py         # /data_parsing
│       ├── instagram_data_analysation.py     # /data_analysation
│       ├── instagram_data_vectorization.py   # /vectorization
│       ├── logging_config.py                 # Better Stack + request-ID context var
│       ├── helpers/
│       │   ├── google_gemini.py              # Gemini portrait + garment swap
│       │   ├── ai_stylist_client.py          # OpenAI structured output wrapper
│       │   ├── schemas.py                    # ⚠️ Pydantic contract — see Blast radius
│       │   ├── clothes_categories.py
│       │   ├── recommendation_tool.py
│       │   ├── img_generation.py             # FAL client
│       │   └── pinterest_parser.py
│       ├── config/
│       │   ├── fashion_protocol.txt          # System prompts
│       │   ├── fashion_protocol_advanced.txt
│       │   ├── ai_stylist_prompt.py
│       │   └── ai_stylist_quick_insights_prompt.py
│       ├── datasets/                         # bershka, vogue, instagram CSVs/JSON
│       └── generated/                        # ⚠️ runtime output committed (gemini.log, v3.log) — now in .gitignore as of be893cb
├── streamlit/                        # Demo UI; calls /recommendations/ on localhost:8000
├── investigation/                    # Jupyter notebooks (data exploration)
├── evaluation/
│   └── generate_outfit_dataset.py
├── tests/                            # Standalone HTTP-based scripts, not pytest
│   ├── run_v3_one.py
│   ├── run_quick_insights_tests.py            # Multi-model harness with cost calc
│   ├── run_recommendation_ai_tests.py
│   └── run_multi_model_ai_stylist_tests.py
├── Dockerfile                        # Root image (uses --reload, dev-style)
├── docker-compose.yml
└── .gitlab-ci.yml                    # Build + deploy pipeline (see CI)
```

## Routes (all in `server_app/main.py`)

| Method · Path | Purpose | Pydantic input | Called by |
| --- | --- | --- | --- |
| `GET /` | Liveness | — | — |
| `GET /data_parsing` | Scrape Instagram → JSON | — | manual only |
| `GET /data_analysation` | OpenAI-vision pass on parsed data | — | manual only |
| `GET /vectorization` | Embed + push to ChromaDB | — | manual only |
| `POST /recommendations` | Legacy v2 (item-only input) | `Item` | Streamlit demo |
| `POST /recommendations/v2` | Main v2 recommender | `RecommendationInput` | NestJS `outfit.service.ts` |
| `POST /recommendations/v3` | v2 + Gemini try-on | `RecommendationInputV3` | NestJS `outfit.service.ts` |
| `POST /models/portrait` | Generate model portrait | `ModelPortraitRequest` | NestJS `user.service.ts` |
| `POST /inspiration/` | Generate inspiration outfits | `InspirationInput` | NestJS `inspiration.service.ts` |
| `POST /inspiration/search` | Search inspiration | `InspirationSearch` | NestJS `inspiration.service.ts` (via `${AI_INSPIRATION_URL}/search`) |
| `POST /clothes_recognition` | Identify items in image URL | `ClothesRecognition` | NestJS `item.service.ts` |
| `POST /ai_stylist` | Full consultation | `AIStylist` | — |
| `POST /ai_stylist_quick_insights` | Percentage-based quick feedback | `AIStylist` | NestJS `outfit-check.service.ts` (`AI_STYLIST_URL`) |

The endpoints flagged "manual only" must not be triggered casually — they re-scrape and re-vectorize the dataset. The README has full request/response examples for `/recommendations/v3` and `/ai_stylist_quick_insights` (with curl).

## Build & run

Local dev:
```sh
cd server_app
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # then fill in keys (.env.example only lists OPENAI_KEY/FAL_KEY — see env table below)
uvicorn main:app --host 127.0.0.1 --port 8000 --reload
# Swagger UI: http://localhost:8000/docs
```

Streamlit demo:
```sh
cd streamlit && pip install -r requirements.txt && streamlit run main.py
```

Container (server_app/Dockerfile, used in deployed image):
```sh
docker build -t trendo-app-ai server_app/
docker run -p 8000:8000 --env-file server_app/.env trendo-app-ai
# CMD: uvicorn main:app --host 0.0.0.0 --port 8000
```

The root `Dockerfile` is dev-style (`--reload`, host `127.0.0.1`). Production CI uses `server_app/Dockerfile`.

## Environment variables

| Var | Where read | Required? |
| --- | --- | --- |
| `OPENAI_KEY` | OpenAI client init | yes (every recommender + stylist + recognition route) |
| `GEMINI_API_KEY` | `helpers/google_gemini.py` | yes (v3 + portrait routes) |
| `FAL_KEY` | `helpers/img_generation.py` | yes (only when FAL is invoked) |
| `GEMINI_IMAGE_MODEL` | `helpers/google_gemini.py:15` | optional, default `gemini-2.5-flash-image` |
| `GEMINI_SAVE_LOCAL` | route handlers | optional, `1` enables `/generated/<file>.png` URLs |
| `LOG_LEVEL` | `logging_config.py` | optional, default `INFO` |
| `BETTERSTACK_SOURCE_TOKEN` | `logging_config.py` | required for prod (Logtail) |
| `BETTERSTACK_HOST` | `logging_config.py` | optional |

## CI/CD (`.gitlab-ci.yml`)

Two paths:
- **dev** (push to `develop`): build → push to GitLab Container Registry (`$CI_REGISTRY_IMAGE:latest`) → SSH to remote, run container on `trendo-be-network`, port `8000:8000`, name `ai-recommendation-app`.
- **prod** (tag matching `v.X.Y.Z`): build → push to AWS ECR → `aws ecs update-service --force-new-deployment`.

Required GitLab CI vars: `ENV_FILE_DEV`, `ENV_FILE_PROD`, `SSH_PRIVATE_KEY`, `SSH_HOST`, `SSH_USER`, AWS creds.

## Conventions

- **Pydantic models** are the contract — see `server_app/core/helpers/schemas.py`. Field names are snake_case.
- **Logging** uses Better Stack with a request-ID context var — propagate it when adding async work.
- **Routes return `{ "message": <payload>, "request_id": "..." }`** for tracing-aware endpoints; older routes return just `{ "message": ... }`.
- **No auth middleware** — every endpoint is public. Don't add user-data side effects assuming the caller is authenticated; rely on NestJS to gate access.
- No linter/formatter is configured (no ruff, black, pyproject). Stick to the existing style; don't reformat the world.

## Blast radius

- `server_app/core/helpers/schemas.py` is the **integration contract** with `trendo-app-be`. NestJS posts JSON whose field names match these models exactly. Renaming a field is a silent break — FastAPI 422s, NestJS surfaces a generic "Request error" with no body. See `../CLAUDE.md` for the route↔service mapping.
- **`server_app/chroma_db/chroma.sqlite3` is committed** — runtime vector state ships with the repo. Rebuild = state reset unless mounted as a Docker volume (it isn't in `docker-compose.yml`). A `/vectorization` run is needed after fresh deploys, and that route hits OpenAI heavily.
- **Streamlit demo hardcodes `http://localhost:8000/recommendations/`** (`streamlit/main.py`) — if you change the legacy `/recommendations` route, the demo breaks but nothing else does.
- **Costs are user-driven** — `gpt-4.1-mini` and `gemini-2.5-flash-image` are paid per call, and there's no rate limit or auth. Anyone with the URL can run up the OpenAI/Gemini bill.

## Gotchas

- **Most `requirements.txt` deps are unpinned.** A clean install today may not match production. Capture a `pip freeze` from a working deploy if you need to reproduce.
- **`gpt-4.1-mini` may not be available on every OpenAI key.** If routes 500 with model-not-found, that's why; `gpt-4o-mini` is the closest fallback.
- **`server_app/.env.example` only lists 2 of the 8 env vars actually read.** Update it.
- **No tests run in CI.** The `tests/` scripts are standalone harnesses you run by hand against a live server; they aren't pytest and don't gate deploys.
- **The Instagram/Pinterest scraping endpoints write to local files and ChromaDB.** They're not idempotent and not meant for production traffic — keep them off the public router or behind manual triggers.

## When you change something here

1. If you change a Pydantic schema, grep for the field name in `../trendo-app-be/src/application/modules/` (`develop` branch) and `../trendo-app-fe/lib/src/domain/models/dtos/` to find the callers and update them in lockstep.
2. CI deploys via `.gitlab-ci.yml` — bumping a tag like `v.0.0.X` triggers prod ECS rollout. Don't tag without an `ENV_FILE_PROD` rotation if secrets changed.
3. The team's previous GitHub fork (`VolodyaAndrushchak/fashion_backend`) has been retired locally — its only meaningful changes were already backported in commit `be893cb`.
