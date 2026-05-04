# Trendo — Master Feature Catalog

> Single source of truth covering every feature in the Trendo product: what's already built, what's half-built, what's specced but unbuilt, and what's been added beyond the original specs. Reading this doc end-to-end gives you the full product picture.

**Last updated:** 2026-05-04
**Companion docs:** [`CLAUDE.md`](CLAUDE.md) (workspace map), [`DEPLOYMENT_PLAN.md`](DEPLOYMENT_PLAN.md) (AWS phasing), `Trendo_{AI,Backend,Design}_Spec.docx` (full specs from owner)

---

## Table of contents

1. [Vision & scope](#1-vision--scope)
2. [Status legend](#2-status-legend)
3. [Architecture quickref](#3-architecture-quickref)
4. Feature catalog by area:
   - [4.1 Authentication & accounts](#41-authentication--accounts)
   - [4.2 Privacy & GDPR consent](#42-privacy--gdpr-consent)
   - [4.3 Onboarding & taste profile](#43-onboarding--taste-profile)
   - [4.4 Wardrobe items](#44-wardrobe-items)
   - [4.5 Outfit creation](#45-outfit-creation)
   - [4.6 AI services](#46-ai-services)
   - [4.7 Inspiration feed](#47-inspiration-feed)
   - [4.8 Calendar & weather planning](#48-calendar--weather-planning)
   - [4.9 Shopping](#49-shopping)
   - [4.10 Subscriptions & monetization](#410-subscriptions--monetization)
   - [4.11 Referral program](#411-referral-program)
   - [4.12 Notifications & email](#412-notifications--email)
   - [4.13 Admin dashboard](#413-admin-dashboard)
   - [4.14 Observability & ops](#414-observability--ops)
5. [Build-order roadmap](#5-build-order-roadmap)
6. Appendices:
   - [A. 11 GDPR consent scopes](#appendix-a-11-gdpr-consent-scopes)
   - [B. 13 outfit check sub-scores](#appendix-b-13-outfit-check-sub-scores)
   - [C. AI confidence-driven UI ranges](#appendix-c-ai-confidence-driven-ui-ranges)
   - [D. Performance budgets](#appendix-d-performance-budgets)
   - [E. Tier 1 event catalog (40+ events)](#appendix-e-tier-1-event-catalog)
   - [F. Cross-references](#appendix-f-cross-references)

---

## 1. Vision & scope

Trendo is an iOS + Android fashion application. Users upload photos of clothing they own; computer vision tags those items; the app helps users build outfits, plan around weather and occasions, and learn their evolving style. Every prediction the AI makes is reviewable by the user, and every correction feeds the next training cycle.

**Core principles** (from owner specs):
1. **AI does the work, users confirm or correct** — the app should never ask users to manually declare what computer vision can infer
2. **Friction is the enemy** — every required field reduces upload completion
3. **Confidence-based UI** — high-confidence AI predictions are pre-filled silently, medium ones invite verification, low ones explicitly request review
4. **Privacy is a feature** — granular consent, visible to the user, revocable at any time
5. **Small visual changes communicate state** — animation conveys saving, processing, success

**What Trendo IS:**
- A wardrobe organization tool
- A daily outfit planning assistant
- A fit-and-style learning system
- A subscription-supported product (Trendo Pro)

**What Trendo is NOT (explicitly out of scope):**
- A marketplace (we send users to partner shops, we don't transact)
- A social network (no follows, no public feeds)
- A try-on / AR experience (Phase N if ever)
- A web application for end users (web exists only as marketing + admin)

---

## 2. Status legend

| Symbol | Meaning |
| --- | --- |
| ✅ | Built and shipping |
| 🟡 | Built but disabled, incomplete, or non-functional |
| 🟠 | Specced — not built |
| 🔴 | Critical gap (launch-blocking or compliance-blocking) |
| 💡 | New — added beyond the original specs (e.g. admin dashboard, referrals) |

Each feature row also tags **Tier 1 / 2 / 3** per the backend spec's build order:
- **Tier 1** = Phase 1 (now → first launch)
- **Tier 2** = Months 4-12 (longitudinal features)
- **Tier 3** = Conditional, only if Tier 1 quality targets are met (correction rate <10%)

---

## 3. Architecture quickref

```
Flutter mobile app (apps/frontend)            Vercel-hosted web admin (apps/admin)
  com.trendo.trendoapp v1.0.2+26                 admin.trendo.fashion
    │                                             │
    │   HTTPS via api.trendo.fashion              │ HTTPS via NextAuth + admin JWT
    │   Bearer JWT                                │
    ▼                                             ▼
┌──────────────────────────────────────────────────────────┐
│  apps/backend  NestJS 8 / Node 20 / TypeORM             │
│  Single ECS Fargate service, autoscale 1-3 tasks         │
│                                                          │
│  Modules: auth, user, item, outfit, inspiration,        │
│  ai-stylist, subscription, calendar, weather,            │
│  shopping, child-theme, mail, code, statistics,          │
│  + style/aesthetic/brand/color/pattern preferences       │
│                                                          │
│  PROPOSED NEW: consent, events, data-rights, referral,   │
│  admin (auth/stats/users/audit/ai-events)                │
└─────┬────────────────┬────────────────┬─────────────────┘
      │ Postgres       │ Redis cache    │ Amazon MQ        │ S3 uploads
      │ (RDS)          │ (ElastiCache)  │ (RabbitMQ)       │
      │                │                │                  │
      └────────────────┴────────────────┴──────────────────┘
      │
      │ HTTPS internal via ai.trendo.local
      ▼
┌──────────────────────────────────────────────────────────┐
│  apps/ai  Python 3.12 / FastAPI                          │
│  Fargate Spot, autoscale 1-2 tasks                       │
│                                                          │
│  Routes: /clothes_recognition, /recommendations/v[2,3], │
│  /ai_stylist[_quick_insights], /inspiration[/search],   │
│  /models/portrait, /vectorization                        │
│                                                          │
│  ChromaDB (3,851 fashion embeddings)                     │
│  → OpenAI gpt-4.1-mini, Gemini 2.5-flash-image,         │
│     FAL, Better Stack                                    │
└──────────────────────────────────────────────────────────┘
```

---

## 4. Feature catalog

### 4.1 Authentication & accounts

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Email + password sign-up & sign-in | ✅ | 1 | `apps/backend/src/application/modules/auth/` | Working. Default admin `admin@gmail.com / admin123!` auto-seeded — see #5 |
| Email verification (one-time codes via SMS-style code module) | ✅ | 1 | `code/` module | |
| Forgot-password flow | ✅ | 1 | `auth/auth.service.ts` | Sends via SMTP — needs SES (#11) |
| Sign-in with Apple | 🟡 | 1 | `apps/backend/.../auth/`, `lib/src/...` | Backend handler exists; key + secrets are placeholders (#13). Apple Developer team transfer or new (#19). |
| Sign-in with Google | 🟡 | 1 | OAuth client config | Backend handler exists; GCP project + client IDs are placeholders (#12). |
| Account deletion (user-initiated) | 🟠 | 1 | not built | Required by App Store + GDPR (#40 proposed) |
| Multi-account / family / kids accounts | ✅ | 1 | `child-theme/` + User parent/children FK | Supplier built kids accounts; consent for under-16 not enforced |
| OAuth callback URLs configured | 🟡 | 1 | App.HOST + `api.trendo.fashion/auth/google/callback` | Pending HTTPS (#1, #2) and OAuth secrets (#12) |

### 4.2 Privacy & GDPR consent

> 🔴 **EU launch blocker.** None of this is built. Hardest single gap to close.

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| **11 separable consent scopes** (see [Appendix A](#appendix-a-11-gdpr-consent-scopes)) | 🔴 | 1 | not built | (proposed issue) |
| Consent onboarding screen (BLOCKING in design spec) | 🔴 | 1 | not built | Design spec §3 |
| Just-in-time consent prompts (wardrobe, calendar, weather, shopping) | 🔴 | 1 | not built | Design spec §3.4 |
| Consent management in Settings | 🔴 | 1 | not built | List 11 scopes, toggle each, plain-language explainers |
| Event gateway with consent-check enforcement | 🔴 | 1 | not built | Backend spec §3.3, §4 |
| `consent_version` tracking with re-consent flow on text changes | 🔴 | 1 | not built | Backend spec §3.3 |
| Longitudinal retention 13-month auto-purge | 🔴 | 1 | not built | Backend spec §3.3, daily job |
| Cross-user aggregate model removal within 30 days of revocation | 🔴 | 1 | not built | Backend spec §3.3 |
| `POST /v1/user/data-export-request` async endpoint | 🔴 | 1 | not built | Backend spec §7.1, GDPR-mandatory |
| `POST /v1/user/data-deletion-request` async endpoint | 🔴 | 1 | not built | Backend spec §7.2, GDPR-mandatory, 30-day SLA |
| `data_deletion_completed` event with artifact count | 🔴 | 1 | not built | Backend spec §7.2 |
| Soft-delete grace period (7 days) before hard delete | 🔴 | 1 | not built | Backend spec §7.2 |
| Consent decoding on token / `request.user.consent_version` available to all handlers | 🔴 | 1 | not built | for `consent_version_at_computation` audit field |
| Provenance fields (`origin_class`, `confidence`, `source_model_version`, `last_verified_at`) on every AI-derivable attribute | 🔴 | 1 | not built | Backend spec §6.1 |

### 4.3 Onboarding & taste profile

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Onboarding flow: gender preference, age group, region, body type, color type | ✅ | 1 | supplier-built | Stored across separate tables (style, aesthetic, brand, color, pattern, expectation, occasion) |
| Onboarding flow: lifestyle tags, budget sensitivity, cultural preferences | ✅ | 1 | supplier-built | |
| Style intent (multi-select) | ✅ | 1 | supplier-built | |
| Body measurements module | ✅ | 1 | `body-measurements/` | Doesn't match spec's `fit_preferences` JSONB structure but functionally similar |
| `style_baseline` JSONB (immutable, computed at end of onboarding) | 🟠 | 1 | not built | Backend spec §5.1 |
| `current_taste_profile` JSONB (live evolving with per-dimension confidence) | 🟠 | 1 | not built | Backend spec §5.1, §6.4 |
| Taste profile update logic (color/silhouette/texture/pattern affinities, formality gradient, style cluster assignment) | 🟠 | 1 | not built | Backend spec §6.4 |
| Per-dimension confidence with 90-day half-life decay | 🟠 | 1 | not built | Backend spec §6.5 |
| Interaction weights table (compile_from_wardrobe ×5, save ×3, fast skip -×3, etc.) | 🟠 | 1 | not built | Backend spec §6.6 |
| `style_cluster_id`, `style_confidence_score`, `style_maturity_score` on User | 🟠 | 1 | not built | Backend spec §5.1 |
| `user_median_skip_speed_ms` recomputed nightly | 🟠 | 1 | not built | Backend spec §6.3 |
| Life-stage declaration (onboarding screen + Settings field) | 🟠 | 2 | not built | Design spec §9 |
| Style snapshot monthly (taste vector, style cluster, confidence per dimension) | 🟠 | 2 | not built | Backend spec §4.6 |
| Style drift detection | 🟠 | 2 | not built | Backend spec §4.6 |
| Life-stage detection from behavior shifts | 🟠 | 2 | not built | Backend spec §4.6 |

### 4.4 Wardrobe items

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Upload item photo (gallery / catalog / camera) | ✅ | 1 | `item/` module | `source` not stored on item entity (spec gap) |
| Auto-tag via `/clothes_recognition` AI call | ✅ | 1 | `apps/ai/.../core/clothes_recognition.py` | Returns category, color, pattern, etc. |
| Manual category override | ✅ | 1 | category FK on Item | |
| Manual color override (multi-select) | ✅ | 1 | M2M Color relation | |
| Multiple AI-derived attributes stored with confidence + model_version | 🟠 | 1 | not built | Spec demands silhouette_tag, texture_tag, formality_score, style_cluster_tag[], color_family, fit_class, brand, ai_generated_tags[] **all with per-attribute confidence + source_model_version** |
| Confidence-based UI for AI-prefilled attributes | 🟠 | 1 | not built | Design spec §4 — **CRITICAL flow**, screens need redesign |
| AI inference state machine (untouched → implicitly_accepted → explicitly_accepted → corrected) | 🟠 | 1 | not built | Backend spec §6.2 — fundamental for ML feedback loop |
| Tap-to-correct AI prediction with archive of original | 🟠 | 1 | not built | Backend spec §6.2 |
| AI-inferred fit class (loose / regular / fitted) with confidence | 🟠 | 1 | not built | Design spec §5 — **CRITICAL flow** |
| Fit confirmation card after upload (when worn-on-body photo) | 🟠 | 1 | not built | Design spec §5.3 |
| Fit issue notes ("AI noticed pulling at the shoulders") with confirm/dismiss | 🟠 | 1 | not built | Design spec §5.5 |
| Times worn counter + last worn date | ✅ | 1 | via `ItemWear` join table | Stored differently from spec but functionally equivalent |
| Item active/inactive flag | ⚠️ | 1 | partial | Spec wants `is_active` boolean |
| Forgotten-item prompts (>60 days unworn) | 🟠 | 1 | not built | Backend spec event catalog §4.4.4 |
| Wardrobe gap detection + funnel | 🟠 | 1 | not built | Backend spec §4.4.4 (`wardrobe_gap_*` events) |
| Acquisition context (gift / inherited / secondhand) | 🟠 | 2 | not built | Backend spec §5.2 Tier 2 |
| Emotional attachment marker | 🟠 | 3 | not built | Design spec §8.4 |
| Replacement intent score | 🟠 | 2 | not built | Backend spec §5.2 |
| Item fatigue score (rolling 90-day wear) | 🟠 | 2 | not built | Backend spec §5.2 |
| Seasonal rewear pattern | 🟠 | 2 | not built | Backend spec §5.2 |

### 4.5 Outfit creation

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Drag-and-drop outfit creation from wardrobe | ✅ | 1 | Flutter app + outfit module | |
| Save outfit | ✅ | 1 | `outfit/` module | |
| Plan outfit on calendar date | ✅ | 1 | `calendar/` module | |
| `items` ordered array | 🟠 | 1 | M2M relation, **order not preserved** | Spec demands order; current implementation loses sequence info |
| `anchor_item_id` (first item chosen) + `anchor_category` | 🟠 | 1 | not stored | Backend spec §5.3 |
| `items_tried_and_removed[]` + `items_tried_count` (during creation session) | 🟠 | 1 | not stored | Backend spec §5.3 |
| `creation_duration_seconds` | 🟠 | 1 | not stored | |
| `negative_pairings` JSONB (item-pair friction signal) | 🟠 | 1 | not stored | |
| `source` enum (user_created / inspired_by_feed / ai_suggested / compiled_from_inspiration) | 🟠 | 1 | not stored | |
| `outfit_success_score` from rewear count, normalized by age | 🟠 | 1 | not stored | Backend spec §6.9 |
| Post-wear confirmation flow (Yes / No / Something else) | 🟡 | 1 | partial | Design spec §6 — needs revision |
| Optional 1-5 confidence rating after wear | 🟠 | 3 | not built | Design spec §8 / Backend spec §5.3 Tier 3 |
| Optional mood tag at outfit save | 🟠 | 3 | not built | Design spec §8.2 |
| Optional "regret outfit" marker | 🟠 | 3 | not built | Design spec §8.3 |
| Outfit sharing (external) | 🟠 | 3 | not built | |

### 4.6 AI services

#### 4.6.1 Item Attribute Model (Model A)

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Endpoint: `POST /clothes_recognition` | ✅ | 1 | `apps/ai/.../main.py:191` | |
| Input: photo (S3 URL) | ✅ | 1 | | |
| Output: category, color (hex + family), pattern, silhouette, texture, formality, style_cluster, brand, ai_generated_tags | 🟡 | 1 | partial | Output exists but **without per-attribute confidence + source_model_version** (AI spec §3.2) — critical gap |
| `style_cluster_tag[]` multi-label (cottagecore, dark academia, fairycore, gothcore, soft girl, barbiecore, coquette, skater, grunge, kawaii, preppy, minimal, streetwear, luxury, classic, edgy, casual, formal) | ❓ | 1 | needs verification | AI spec §3.3 |
| Right to abstain when input is genuinely ambiguous | 🟠 | 1 | not built | AI spec §6.3 |
| Confidence calibration (<0.1 ECE) | 🟠 | 1 | not measured | AI spec §6.2 |
| Model versioning per prediction | 🟠 | 1 | not stored | AI spec §2.3 — predictions never carry `source_model_version` |

#### 4.6.2 Fit Inference Model (Model B)

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| `fit_class` (Phase 1: loose / regular / fitted) | 🟠 | 1 | not built | AI spec §4 |
| `fit_signals[]` (visual cues that drove the classification) | 🟠 | 1 | not built | |
| `fit_issues_detected[]` (e.g. "pulling at shoulders") | 🟠 | 1 | not built | |
| `body_region` (top / bottom / layer) | 🟠 | 1 | not built | |
| Phase 2 expansion to 5 fit classes (very_loose / loose / regular / fitted / very_fitted) | 🟠 | 2 | not built | |

#### 4.6.3 AI outfit check

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Endpoint: `POST /ai_stylist_quick_insights` | ✅ | 1 | `apps/ai/.../main.py` | |
| 13 sub-scores returned (see [Appendix B](#appendix-b-13-outfit-check-sub-scores)) | ⚠️ | 1 | per supplier CLAUDE.md — verify | |
| Save / Dismiss as equally prominent actions | 🟡 | 1 | UI exists but Save is "post-hoc bottom sheet" | Design spec §7 — needs revision |
| Saved checks history view | 🟠 | 1 | not built | Design spec §7.3 |
| `consent_version_at_computation` stored on each check | 🔴 | 1 | not built | (no consent system) |

#### 4.6.4 Other AI endpoints

| Feature | Status | Tier | Notes |
| --- | --- | --- | --- |
| `POST /recommendations/v3` (outfit recommendations + Gemini try-on) | ✅ | 1 | working |
| `POST /recommendations/v2` (outfit recommendations) | ✅ | 1 | working |
| `POST /inspiration/` (AI-generated inspiration) | ✅ | 1 | working |
| `POST /inspiration/search` (vector-based search) | ✅ | 1 | working |
| `POST /models/portrait` (Gemini portrait generation) | ✅ | 1 | working |
| `POST /ai_stylist` (full consultation) | ✅ | 1 | working but unused |
| `GET /vectorization` (rebuild ChromaDB embeddings) | ✅ | 1 | manual only — costs OpenAI $$ on each run |
| Per-call AI cost tracking with user_id attribution | 💡 | 1 | not built (#29 proposed) | Required for admin dashboard cost-per-user |

#### 4.6.5 ML training pipeline

| Feature | Status | Tier | Notes |
| --- | --- | --- | --- |
| `ai_tag_corrected` event consumption → labeled training pairs | 🟠 | 1 | not built — no events |
| Monthly retraining for Model A | 🟠 | 1 | not built |
| Quarterly retraining for Model B | 🟠 | 1 | not built |
| 10% holdout cohort, stratified by style cluster + age + region | 🟠 | 1 | not built |
| `prediction_accuracy_ledger` table written weekly | 🟠 | 1 | not built |
| Failure mode classification + auto-fallback (minor / major / critical) | 🟠 | 1 | not built | AI spec §10 |

### 4.7 Inspiration feed

| Feature | Status | Tier | Notes |
| --- | --- | --- | --- |
| Inspiration feed display | ✅ | 1 | `inspiration/` module |
| Compile inspiration outfit from user's wardrobe | ✅ | 1 | working |
| Scrape Pinterest / external sources | ✅ | 1 | `pinterest_parser.py` (manual triggers only) |
| `wardrobe_match_score` per inspiration | 🟠 | 1 | not built | Backend spec §6.8 |
| `style_match_score` per inspiration | 🟠 | 1 | not built | Backend spec §6.8 |
| `compile_from_wardrobe_clicked` event with very-high taste signal weight (×5) | 🟠 | 1 | not built | |
| Curated vs external vs AI-compiled source classification | 🟠 | 1 | not stored | Backend spec §5.5 |

### 4.8 Calendar & weather planning

| Feature | Status | Tier | Notes |
| --- | --- | --- | --- |
| Plan outfit on a calendar date | ✅ | 1 | `calendar/` module |
| Weather-aware suggestions | ✅ | 1 | `weather/` module + `geocoding/` |
| Connect device calendar (iOS Calendar / Google Calendar) | ❓ | 1 | needs verification of Flutter side |
| Calendar event type classification (work / casual / sport / formal / travel) | 🟠 | 1 | not stored on context |
| Post-wear retroactive logging | 🟠 | 1 | partial — design spec §6 |
| Outfit adapted-after-weather event | 🟠 | 1 | not built |
| Weather-checked event with temp + condition logged | 🟠 | 1 | not built |

### 4.9 Shopping

| Feature | Status | Tier | Notes |
| --- | --- | --- | --- |
| `shopping/` module exists | ✅ | 1 | provider unknown — needs investigation (#14) |
| Shop item view → click → external store URL | ✅ | 1 | |
| Gap-to-shop conversion event | 🟠 | 1 | not built |
| 90-day rolling "shop click without wardrobe add" | 🟠 | 1 | not built |
| Trending item engagement signal | 🟠 | 1 | not built |
| Discount item engagement | 🟠 | 1 | not built |

### 4.10 Subscriptions & monetization

> 🟡 **The supplier wired the plumbing but disabled it.** Backend has receipt-validation endpoints; Flutter has IAP UI screens; but `purchaseProduct()` body is commented out and the listener is disabled. No real payment flow works today.

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Subscription product `trendo_pro` | 🟡 | 1 | needs to be created in App Store Connect + Play Console (#22) | |
| Apple In-App Purchase flow (StoreKit) | 🟡 | 1 | `apps/frontend/.../in_app_purchase_service.dart` | `purchaseProduct()` is empty (#22) |
| Google Play Billing | 🟡 | 1 | same | same disabled state |
| Subscription listener on app boot | 🟡 | 1 | `apps/frontend/.../app.dart:37` | commented out |
| Backend Apple JWS receipt validation | 🟡 | 1 | `subscription.service.ts` | **only decodes, doesn't verify signature** — security bug (#23) |
| Backend Google Play receipt validation | ✅ | 1 | uses Play Developer API | |
| Apple App Store Server Notifications V2 webhook | 🟠 | 1 | not built (#24) | |
| Google Real-Time Developer Notifications via Pub/Sub | 🟠 | 1 | not built (#25) | |
| Subscription guard (`@SubscriptionCheck`) applied to premium routes | 🟡 | 1 | guard exists but applied to no routes (#26) | |
| Free vs paid feature split documented | 🟠 | 1 | not decided (#26) | |
| Subscription cancel reason enum (7 values) | 🟠 | 1 | not built | Backend spec §4.5 |
| Subscription cancel followup survey | 🟠 | 1 | not built | |
| Pro feature gate funnel attribution (first / last / most-frequent gate per conversion) | 🟠 | 1 | not built | Backend spec §6.10 |
| `pro_feature_gate_encountered` event | 🟠 | 1 | not built | Backend spec §4.4.10 |

### 4.11 Referral program

> 💡 **New feature requested by owner.** Not in any spec; designed to follow spec patterns.

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Each user gets a unique 6-char referral code on signup | 🟠 | 1 | not built (proposed) | |
| "Invite friends" screen in Settings with share sheet | 🟠 | 1 | not built (proposed) | |
| Universal links / app links for `trendo.fashion/invite/<code>` | 🟠 | 1 | not built (proposed) | |
| Code redemption at signup (prefilled if from deep link) | 🟠 | 1 | not built (proposed) | |
| Reward: invitee gets +14 days Trendo Pro on signup | 🟠 | 1 | not built (proposed) | |
| Reward: referrer gets +30 days Trendo Pro per successful referral | 🟠 | 1 | not built (proposed) | |
| "Successful" milestone: invitee verified email + 7-day retention OR first paid Pro purchase | 🟠 | 1 | not built (proposed) | |
| Cap: max 12 successful referrals/year per user | 🟠 | 1 | not built (proposed) | |
| Anti-fraud: same-device blocking (IDFV / Android device ID hash) | 🟠 | 1 | not built (proposed) | |
| Anti-fraud: IP rate limit (5 redemptions per IP per 24h) | 🟠 | 1 | not built (proposed) | |
| Anti-fraud: disposable email blocklist | 🟠 | 1 | not built (proposed) | |
| Anti-fraud: manual review queue when referrer >5 referrals/24h | 🟠 | 1 | not built (proposed) | |
| Tables: `referral_codes`, `referrals`, `referral_rewards` | 🟠 | 1 | not built (proposed) | |
| Endpoints: `GET /referrals/me`, `POST /referrals/redeem`, `POST /referrals/share-event` | 🟠 | 1 | not built (proposed) | |
| Admin: referral funnel + manual review queue | 🟠 | 1 | not built (proposed) | |
| Events: `referral_code_generated`, `referral_link_shared`, `referral_code_redeemed`, `referral_milestone_reached`, `referral_reward_granted` | 🟠 | 1 | not built (proposed) — designed for future event collection layer | |
| Consent scope: new `referral_program` (or piggyback on `marketing_commerce`) | 🟠 | 1 | not built (proposed) | |

### 4.12 Notifications & email

| Feature | Status | Tier | Notes |
| --- | --- | --- | --- |
| Transactional email via SMTP | ✅ | 1 | works locally, blocked in prod by SES setup (#11) |
| Email templates (verification code, password reset, subscription receipt) | ✅ | 1 | `apps/backend/templates/` |
| AWS SES domain verification + DKIM + SPF + DMARC | 🟠 | 1 | not built (#11) |
| AWS SES production access (out of sandbox) | 🟠 | 1 | not built (#11) |
| Push notifications (FCM) | 🟠 | 1 | Firebase configured but no push code in app per CLAUDE.md note |
| Calendar reminders for outfit planning | 🟠 | 2 | not built |
| Post-wear confirmation push | 🟠 | 1 | design spec §6 — needs FCM integration first |
| Forgotten-item reminder push (>60d unworn) | 🟠 | 1 | not built |

### 4.13 Admin dashboard

> 💡 **New tooling requested by owner.** Web app at `admin.trendo.fashion`.

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| Next.js 14 + shadcn/ui scaffold | 🟠 | 1 | not built (#27) | Vercel-hosted preferred |
| Admin authentication with TOTP 2FA | 🟠 | 1 | not built (#28) | NextAuth + bcrypt + speakeasy |
| `admin_users` table with role enum (super_admin / support / viewer) | 🟠 | 1 | not built (#28) | |
| Account lockout after 5 failed login attempts (15 min window, 1h lock) | 🟠 | 1 | not built (#28) | |
| Bootstrap admin via ECS exec script | 🟠 | 1 | not built (#28) | |
| Dashboard home: total users, MAU, DAU, paid users, MTD AI cost, conversion rate | 🟠 | 1 | not built (#30) | |
| AI cost trend chart (30-day) | 🟠 | 1 | not built (#30) | |
| User growth chart (30-day) | 🟠 | 1 | not built (#30) | |
| Top 10 spenders table | 🟠 | 1 | not built (#30) | |
| User list view: search by email/name, filter by subscription, pagination | 🟠 | 1 | not built (#31) | |
| User detail view: profile, subscription, AI usage breakdown, recent calls | 🟠 | 1 | not built (#32) | |
| User actions: ban / unban / force logout | 🟠 | 1 | not built (#32) | All write to audit log |
| Manual user creation with optional comp Pro grant | 🟠 | 1 | not built (#33) | Sends onboarding email with temp password |
| Comp Pro grant for existing user (super_admin only) | 🟠 | 1 | not built (#33) | |
| Audit log: append-only, filterable by actor / action / target / date | 🟠 | 1 | not built (#34) | All admin mutations logged |
| AI cost tracking instrumentation (`ai_call_log` table + Python hooks) | 🟠 | 1 | not built (#29) | |
| Per-AI-provider pricing model (OpenAI, Gemini, FAL) | 🟠 | 1 | not built (#29) | |
| Referral funnel + manual review queue (proposed) | 🟠 | 1 | not built | |
| Dataset health dashboard (8 metrics from backend spec §8.4) | 🟠 | 1 | not built | distinct from admin home — operational tooling for product team |

### 4.14 Observability & ops

| Feature | Status | Tier | Code/issue | Notes |
| --- | --- | --- | --- | --- |
| AWS account `537359336804` (cloverandfox), region `eu-west-1` | ✅ | 1 | | |
| Terraform IaC at `/infra/` with S3 backend + S3-native locking | ✅ | 1 | | |
| VPC + 2 public + 2 private subnets across 2 AZs | ✅ | 1 | `infra/vpc.tf` | |
| NAT instance (t4g.nano + EIP) | ✅ | 1 | `infra/nat.tf` | $7.36/mo |
| RDS Postgres 16.10 db.t4g.micro | ✅ | 1 | `infra/rds.tf` | $15.44/mo with storage |
| ElastiCache Redis 7.1 cache.t4g.micro (TLS + auth) | ✅ | 1 | `infra/redis.tf` | $11.46/mo |
| Amazon MQ RabbitMQ mq.m7g.medium (single instance) | ✅ | 1 | `infra/mq.tf` | $31.39/mo |
| S3 uploads bucket | ✅ | 1 | `infra/s3.tf` | |
| ECR repos for backend + AI | ✅ | 1 | `infra/ecr.tf` | |
| ECS Fargate cluster with capacity providers (FARGATE + FARGATE_SPOT) | ✅ | 1 | `infra/ecs.tf` | |
| ALB with HTTP listener + ACM cert (HTTPS pending) | 🟡 | 1 | (#1, #2) | |
| Route53 hosted zone for trendo.fashion | ✅ | 1 | `infra/dns.tf` | |
| GoDaddy NS delegation to Route53 | 🟠 | 1 | (#1) | user action required |
| Cloud Map private DNS for AI service discovery (`ai.trendo.local`) | ✅ | 1 | `infra/service_discovery.tf` | |
| Secrets Manager: `trendo/backend` (~56 keys, 12 placeholders) and `trendo/ai` (6 keys, all populated) | ✅ | 1 | `infra/secrets.tf` | |
| GitHub OIDC IAM role for CI | ✅ | 1 | `infra/iam_github_oidc.tf` | |
| GitHub Actions workflows: backend + AI auto-deploy on push to main | ✅ | 1 | `.github/workflows/` | |
| Render-task-definition CI pattern (auto-promote new revisions) | 🟠 | 1 | (#3) | |
| AWS Budget alarm at $150/mo with email | 🟠 | 1 | (#4) | |
| CloudWatch alarms (RDS CPU, ALB 5xx, ECS task count) | 🟠 | 1 | (#35) | |
| Better Stack centralized logging (AI service only currently) | 🟡 | 1 | (#35) | extend to backend |
| Sentry crash reporting (Flutter) | 🟠 | 1 | (#18) | |
| Performance budget enforcement (p50/p99 per endpoint, see [Appendix D](#appendix-d-performance-budgets)) | 🟠 | 1 | not measured | Backend spec §8.1 |
| Per-event-type write rate, error rate, rejection rate metrics | 🟠 | 1 | not built — no events | |
| Consent revocation queue depth alarm | 🟠 | 1 | not built | |
| Data deletion job 30-day SLA alarm | 🟠 | 1 | not built | |

---

## 5. Build-order roadmap

This sequences features into shippable phases. Each phase ships independently and unblocks the next.

```
Phase 1-7 (DONE OR IN FLIGHT):
  AWS infra, NAT, RDS/Redis/MQ, S3, ECS, ALB, ACM, Secrets Manager, CI/CD,
  basic backend + AI deploys → first sandbox test possible
       │
Phase 8 — Smoke + DNS cutover (1 day, blocked on user)
  GoDaddy NS update, ACM validation, HTTPS listener (#1, #2)
       │
Phase 9 — Hardening (2-3 weeks)
  Admin seed removal, AI internal token, HTTP timeout/retry, CORS,
  ChromaDB EFS, render-task-definition CI, AWS Budget, observability
  (#3-#10, #35)
       │
Phase 10 — Phase 6 third-party signups (1-2 weeks, partial blocked on user)
  AWS SES, Google OAuth + Play SA, Apple SIWA, BigDataCloud + WeatherAPI
  (#11-#14)
       │
Phase 11 — TestFlight prep (2-3 weeks)
  Apple Developer Program enrollment, Xcode signing, Android keystore,
  Firebase project, Sentry, --dart-define API URL, AppsFlyer debug,
  privacy URLs
  (#15-#21)
       │
Phase 12 — GDPR compliance (3-4 weeks) ⛔ EU LAUNCH BLOCKER
  Consent infrastructure (11 scopes), event gateway, data-export endpoint,
  data-deletion endpoint, longitudinal retention purge job
  (proposed new issues — not yet on board)
       │
Phase 13 — IAP completion (2-3 weeks)
  purchaseProduct() implementation, Apple JWS verification, Apple Server
  Notifications, Google RTDN, SubscriptionGuard application
  (#22-#26)
       │
Phase 14 — Provenance + entity refactor (3-4 weeks)
  Add origin_class + confidence + source_model_version columns to all
  AI-derivable attributes; AI inference state machine; data backfill
  (proposed new issue)
       │
Phase 15 — Event-driven analytics (3-4 weeks)
  Implement Tier 1 event catalog (Appendix E); context object computation;
  schema versioning + dead-letter queue
  (proposed new issue)
       │
Phase 16 — AI hardening (4-6 weeks)
  Confidence + model_version on all AI outputs, calibration measurement,
  right-to-abstain, prediction_accuracy_ledger, failure mode fallbacks
  (proposed new issue)
       │
Phase 17 — Computed metrics (3-4 weeks)
  Taste profile, skip speed calibration, wardrobe analytics nightly,
  outfit success scoring, Pro gate funnel attribution
  (proposed new issue)
       │
Phase 18 — Admin v1 (3-4 weeks)
  Next.js admin scaffold, auth + TOTP, dashboard home, user list +
  detail, AI cost tracking, audit log, manual user creation
  (#27-#34)
       │
Phase 19 — Referral program (2-3 weeks)
  Referral schema + endpoints, anti-fraud, Flutter UI, universal links,
  admin funnel
  (proposed new issues)
       │
Phase 20 — Tier 2 features (months 4-12)
  Style snapshots, life-stage tracking, brand size mapping, kids
  longitudinal features
       │
Phase 21 — Tier 3 (conditional, only if Tier 1 correction rate <10%)
  Mood signals, social context, search reformulation, UI mode correlation
       │
Phase 22+ — Beyond
  HA / multi-AZ ($60/mo), CloudFront/WAF, web consumer tier with Stripe,
  internationalization, growth marketing infra, content moderation
```

**Realistic timeline to first EU TestFlight launch:**
- If consent infra (Phase 12) is required first: **6-9 months**
- If launching outside EU first (no GDPR blocker): **2-3 months** (Phases 8-11 + 13)
- Skipping admin dashboard until post-launch: shaves 3-4 weeks

---

## Appendix A — 11 GDPR consent scopes

From Backend Spec §3.1:

| Scope ID | Default | What it unlocks |
| --- | --- | --- |
| `basic_profile` | Required | Account, identity, subscription |
| `wardrobe_storage` | Opt-in at first upload | Wardrobe item uploads, photo storage, AI tagging |
| `behavioral_analytics` | Opt-in (recommended) | Behavioral events for personalization |
| `ai_personalization` | Opt-in | AI-derived profiles and recommendations |
| `cross_user_intelligence` | Opt-in (toggleable) | User data contributes anonymized to aggregate models |
| `calendar_integration` | Opt-in at feature use | Calendar access for outfit planning |
| `weather_location` | Opt-in at feature use | Coarse location for weather features |
| `marketing_commerce` | Opt-in (default off) | Shop recommendations and partner offers |
| `longitudinal_retention` | Opt-in (recommended) | Retain data beyond 13 months for evolution features |
| `kids_guardian_consent` | Required for under-16 | Guardian-signed consent for kids accounts |
| `third_party_export` | Opt-in (revocable) | Data appears anonymized in partner integrations |

**Enforcement rules** (Backend Spec §3.3):
- Single enforcement point at the event gateway. No client trust.
- Rejected events return clear error code; logged for debugging.
- `longitudinal_retention` data auto-purged after 13 months for users who didn't grant.
- Aggregate models include only users with `cross_user_intelligence` granted.
- Revocation triggers removal from historical aggregates within 30 days.
- Every personalization computation logs `consent_version_at_computation`.

---

## Appendix B — 13 outfit check sub-scores

From Backend Spec §5.4 + AI Spec §5.3:

| Sub-score | Range | What it evaluates |
| --- | --- | --- |
| `silhouette_balance_score` | 0-100 | Geometric proportion of pieces |
| `modern_casual_elegance_score` | 0-100 | Aesthetic alignment |
| `trend_alignment_score` | 0-100 | On-trend for current season |
| `contrast_score` | 0-100 | Color contrast across items |
| `warm_neutral_palette_score` | 0-100 | Color balance |
| `color_harmony_score` | 0-100 | Color theory alignment |
| `legs_elongating_score` | -20 to +20 (signed) | Proportion effect |
| `fit_accuracy_score` | 0-100 | Fit consistency across pieces |
| `golden_ratio_score` | 0-100 | Body proportion alignment |
| `weather_match_score` | 0-100 | Weather appropriateness |
| `occasion_appropriate_score` | 0-100 | Occasion fit |
| `wind_protection_score` | 0-100 | Practical weather feature |
| `overall_feedback_text` | string | Generated summary paragraph |

**Performance:** total outfit check completion <5s p50, <15s p99. Sub-scores can compute in parallel. If a sub-score fails, return null — never fabricate scores.

**Implementation philosophy:** most sub-scores are rule-based on top of Model A (item attributes) + Model B (fit) outputs. Trend alignment requires a small auxiliary model. `overall_feedback_text` uses a constrained LLM prompt.

---

## Appendix C — AI confidence-driven UI ranges

From Design Spec §4.3 + AI Spec §6.1:

| Confidence | UI treatment | Microcopy |
| --- | --- | --- |
| ≥ 0.85 | Pre-fill silently, no special indicator | (none) |
| 0.60-0.85 | Pre-fill with subtle AI icon and lighter text style | "AI detected — tap to confirm" |
| < 0.60 | Pre-fill with prominent AI icon, highlighted | "Not sure about this one — tap to check" |
| Abstained | Field appears blank with original manual picker | (treat as normal field) |

**Calibration target:** confidence error <0.1 ECE (Phase 1) → <0.05 ECE (Phase 2). Prediction with confidence 0.85 must be correct ~85% of the time.

**Right to abstain:** model returns no prediction rather than a low-confidence guess for genuinely ambiguous inputs.

---

## Appendix D — Performance budgets

From Backend Spec §8.1:

| Endpoint | p50 | p99 |
| --- | --- | --- |
| Event ingestion (single event) | <50ms | <200ms |
| Event ingestion (batch of 50) | <150ms | <500ms |
| Wardrobe item create (with AI inference call) | <3s | <8s |
| AI outfit check completion | <5s | <15s |
| Inspiration feed fetch | <300ms | <1s |
| Wardrobe item fetch | <200ms | <800ms |
| Search query | <400ms | <1.2s |

**Reliability targets:**
- Event ingestion: 99.95% uptime, zero loss after acknowledged write
- Read endpoints: 99.9% uptime
- AI inference call timeout: 8 seconds, then graceful fallback to manual picker

---

## Appendix E — Tier 1 event catalog

From Backend Spec §4.4. Every event includes the mandatory base fields (`event_id`, `user_id`, `event_type`, `timestamp`, `session_id`, `event_schema_version`, `context{}`, `consent_scope_verified`).

**Critical signals:** `consent_granted`, `consent_revoked`, `item_view_duration_ms`, `outfit_view_duration_ms`, `item_impression`, `item_seen_not_acted`, `skip_speed_ms`, `session_event_sequence[]`, `outfit_item_order[]`, `anchor_item_id`, `feed_scroll_depth`

**Session and navigation:** `session_start`, `session_end`, `time_to_first_action`, `exploration_ratio`, `session_intent_class`, `post_absence_first_interaction`

**Feed and visual interaction:** `view_item`, `view_outfit`, `like_item`, `skip_item`, `save_outfit`, `item_revisited`, `compare_items_event`, `search_query`, `search_result_selected`, `filter_applied`

**Wardrobe events:** `add_to_wardrobe`, `remove_from_wardrobe`, `wardrobe_item_viewed`, `forgotten_item_prompted`, `item_reworn_after_prompt`, `wardrobe_gap_identified`, `wardrobe_gap_surfaced`, `wardrobe_gap_clicked`, `wardrobe_gap_fulfilled`

**AI inference events:** `ai_tag_applied`, `ai_tag_accepted`, `ai_tag_corrected`, `fit_inferred`, `fit_confirmed`, `fit_corrected`

**Outfit creation:** `outfit_creation_start`, `outfit_item_added`, `outfit_item_removed`, `negative_pairing_event`, `outfit_saved`, `outfit_abandoned`, `outfit_reworn`, `inspiration_outfit_viewed`, `compile_from_wardrobe_clicked`, `compile_from_wardrobe_result`

**AI outfit check:** `ai_check_started`, `ai_check_completed`, `ai_suggestion_received`, `ai_suggestion_followed`, `ai_suggestion_modified`, `ai_suggestion_ignored`, `confidence_delta_post_ai`, `outfit_check_saved`, `outfit_check_dismissed`

**Calendar and weather:** `calendar_outfit_planned`, `calendar_outfit_logged_retroactively`, `calendar_outfit_worn_confirmed`, `weather_checked`, `outfit_adapted_after_weather`, `outfit_success_score_computed`

**Shopping:** `shop_item_viewed`, `shop_item_clicked`, `gap_to_browse_conversion`, `shop_click_no_wardrobe_add`, `trending_item_engaged`, `discount_item_engaged`

**Subscription and lifecycle:** `onboarding_step_completed`, `onboarding_abandoned`, `preference_updated`, `subscription_upgrade`, `subscription_cancel`, `cancel_followup_survey_completed`, `reactivation_within_60_days`, `pro_feature_gate_encountered`, `pro_feature_gate_converted`, `churn_precursor_detected`

**Subscription cancel reason enum** (Backend spec §4.5):
- `not_enough_usage`
- `free_version_sufficient`
- `ai_doesnt_match_style`
- `price_too_high`
- `technical_issues`
- `found_better_app`
- `other_free_text` (must stay <5% of total — taxonomy review trigger)

**Schema versioning rules:**
- Additive changes (adding optional field) → minor version bump (1.2.0 → 1.3.0)
- Breaking changes → major version bump AND new `event_type`. Don't reuse the old name for 180 days.
- Consumers declare which major versions they support. Unsupported → dead-letter / compatibility queue.
- Events never deleted from history. Migrations transform on read, not on write.

---

## Appendix F — Cross-references

### GitHub issues mapped to features

The 36 issues at `cloverandfox/trendo` cover specific subsets of this catalog:

| Feature area | Issues |
| --- | --- |
| Deployment finalization | #1 (DNS), #2 (HTTPS) |
| Hardening | #3 (CI), #4 (Budget), #5 (admin seed), #6 (AI auth), #7 (HTTP retry), #8 (CORS), #9 (ChromaDB EFS), #10 (husky), #23 (Apple JWS), #35 (observability) |
| Phase 6 third-party | #11 (SES), #12 (Google), #13 (Apple), #14 (BigDataCloud/WeatherAPI/Shopping) |
| Flutter pre-release | #15 (dart-define), #16 (AppsFlyer), #17 (privacy URLs), #18 (Sentry), #19 (Apple Dev Program), #20 (Android keystore), #21 (Firebase) |
| IAP completion | #22 (purchase flow), #24 (Apple notif), #25 (Google RTDN), #26 (guard application) |
| Admin dashboard | #27 (scaffold), #28 (auth), #29 (AI cost tracking), #30 (home), #31 (user list), #32 (user detail), #33 (manual create), #34 (audit log) |
| Cleanup | #36 |

### Issues NOT YET created but proposed in this doc

- **Phase 12 — GDPR compliance:** consent infrastructure, event gateway, data-export, data-deletion (4 issues)
- **Phase 14 — Provenance refactor:** origin_class + confidence + model_version on every entity (1 issue)
- **Phase 15 — Event-driven analytics:** Tier 1 event catalog implementation (1-2 issues)
- **Phase 16 — AI hardening:** confidence + abstention + accuracy ledger + fallbacks (2-3 issues)
- **Phase 17 — Computed metrics:** taste profile + nightly jobs + funnel attribution (2-3 issues)
- **Phase 19 — Referral program:** schema + endpoints + anti-fraud + UI + universal links + admin (5 issues)

**Estimated additional issues to create: ~15-19**, bringing total to ~50-55 issues for full spec coverage.

### Documents to keep in sync

- `Trendo_AI_Spec.docx` (owner) — AI/ML pipeline spec
- `Trendo_Backend_Spec.docx` (owner) — backend data model + event spec
- `Trendo_Design_Spec.docx` (owner) — UI/UX design spec
- `CLAUDE.md` (root) — workspace map for future Claude sessions
- `apps/{ai,backend,frontend,admin}/CLAUDE.md` — per-app guidance
- `DEPLOYMENT_PLAN.md` — AWS deployment phasing (predates many of these issues; needs updating per #36)
- `infra/README.md` — Terraform setup
- `MEMORY.md` (`~/.claude/projects/-Users-nn-code-Trendo/memory/`) — durable session memory

---

> **Owner of this doc:** keep it current as features ship. When closing an issue, flip the status from 🟠 to ✅. When discovering a new gap, add a row. This is a living document, not a snapshot.
