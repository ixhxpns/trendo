# Fashion app - recommendation system

! Do not push your python env to the repo
add necessary folder to gitignore if it needed

## structure of the project

- investigation folder - jupyter notebooks, investigation files
- server_app - fast api
- streamlit_app - demo app for recommendation system investigation

## structure of endpoints

- **IMPORTANT - do not run the endpoint /data_parsing, /data_analysation, /vectorization if you do not how it works etc.**
- /data_parsing - endpoint for data parsing information from instagram and save data to json
- /data_analysation - endpoint for data analysation with using openAI vision, use like input the output from the previous endpoint
- /vectorization - endpoint for data vectorization with using embedded models, use like input the output from the previous endpoint
- /recommendation - endpoint for streamlit (visualization of recommendation system)
- /recommendation/v2 - endpoint for main recommendation system that will be used by main server
- /clothes_recognition - endpoint for the main server for clothes description by url

## Run the project (backend)

- in folder server_app create .env file
- add variables (your values) like in .env.example file
- cd server_app
- in folder cd server_app create venv for your project
- install all necessary libs - pip install -r requirements.txt
- run the project: uvicorn main:app --host 127.0.0.1 --port 8000 --reload
- open http://localhost:8000/docs - enjoy
- use POST /recommendations/v2 for testing via endpoint

## Run the project (UI)

- in folder cd streamlit create venv for your project
- install all necessary libs - pip install -r requirements.txt
- run the project: streamlit run main.py

## AI Stylist (Quick Insights)

Use this endpoint to get concise, percentage-based style insights for a user outfit.

- **Endpoint**: `POST /ai_stylist_quick_insights`
- **Auth/Keys**: set `OPENAI_KEY` in environment
- **Consumes**: `application/json`
- **Produces**: JSON with `overall_feedback` and categorized `insights`

### Request body example

```json
{
    "url": "https://example.com/outfit.jpg",
    "occasion": {
        "type": "social",
        "specific_event": "Rooftop dinner with in-laws",
        "dress_code": "smart_casual",
        "duration_hours": 3,
        "activities": ["dining", "outdoors"]
    },
    "weather": {
        "temperature": 18,
        "feels_like": 17,
        "conditions": "clear",
        "humidity": 55,
        "wind_speed": 3.2,
        "temp_min": 15,
        "temp_max": 21
    },
    "user_profile": {
        "style_personality": "classic",
        "favorite_colors": ["cream", "rust"],
        "avoid_colors": ["black"],
        "preferred_clothing_styles": ["casual", "preppy"],
        "favorite_aesthetics": ["vintage", "bohemian"],
        "preferred_patterns": ["solid", "striped"],
        "height_cm": 168,
        "body_type": "rectangle",
        "lifestyle_needs": ["comfortable_elegance"],
        "cultural_considerations": null
    },
    "specific_concerns": "Is this elegant enough?"
}
```

### curl

```bash
curl -X POST \
  http://localhost:8000/ai_stylist_quick_insights \
  -H 'Content-Type: application/json' \
  -d '{
    "url": "https://example.com/outfit.jpg",
    "occasion": {"type": "social"},
    "user_profile": {"style_personality": "classic"}
  }'
```

### Response shape (abridged)

```json
{
    "message": {
        "overall_feedback": { "summary": "..." },
        "insights": {
            "style_aesthetic_analysis": [
                { "metric": "85% silhouette balance", "description": "..." }
            ],
            "color_pattern_insights": [
                { "metric": "75% contrast", "description": "..." }
            ],
            "fit_proportion_feedback": [
                { "metric": "95% fit accuracy", "description": "..." }
            ],
            "weather_occasion_suitability": [
                { "metric": "92% weather match", "description": "..." }
            ]
        }
    }
}
```

## Outfit Recommendation v3 (Gemini Try‑On)

- **Endpoint**: `POST /recommendations/v3`
- **Purpose**: Same outfit selection logic as v2, then image try‑on via Google Gemini.
- **Auth/Keys**:
    - `OPENAI_KEY` (selection phase)
    - `GEMINI_API_KEY` (image generation)
- **Optional env**:
    - `GEMINI_IMAGE_MODEL` (default: `gemini-2.5-flash-image`)
    - `GEMINI_SAVE_LOCAL=1` to also save PNGs under `server_app/core/generated/` and expose a local URL
    - `LOG_LEVEL=DEBUG` for verbose logs

### Request body

```json
{
    "event": "Casual",
    "mods_case": "simple",
    "sex": "woman",
    "age": 25,
    "user_image": "https://i.imgur.com/EXAMPLE.png",
    "items": [
        {
            "id": 101,
            "name": "Top",
            "image": "https://i.imgur.com/top.png",
            "subcategory": "Top",
            "createdAt": "2025-09-15T12:00:00Z",
            "updatedAt": "2025-09-15T12:00:00Z",
            "wears": 0
        },
        {
            "id": 102,
            "name": "Bottom",
            "image": "https://i.imgur.com/bottom.png",
            "subcategory": "Jeans",
            "createdAt": "2025-09-15T12:00:00Z",
            "updatedAt": "2025-09-15T12:00:00Z",
            "wears": 0
        }
    ],
    "color_of_eyes": "blue",
    "color_of_hair": "blonde",
    "skin_tone": "light"
}
```

Notes:

- `items[].subcategory` can be a simple string (e.g., `"Jeans"`).
- Use direct image links (e.g., `i.imgur.com/...png`). Avoid album pages like `imgur.com/a/...`.

### curl

```bash
curl -X POST http://localhost:8000/recommendations/v3 \
  -H 'Content-Type: application/json' \
  -d '{
    "event":"Casual","mods_case":"simple","sex":"woman","age":25,
    "user_image":"https://i.imgur.com/EXAMPLE.png",
    "items":[
      {"id":101,"name":"Top","image":"https://i.imgur.com/top.png","subcategory":"Top","createdAt":"2025-09-15T12:00:00Z","updatedAt":"2025-09-15T12:00:00Z","wears":0},
      {"id":102,"name":"Bottom","image":"https://i.imgur.com/bottom.png","subcategory":"Jeans","createdAt":"2025-09-15T12:00:00Z","updatedAt":"2025-09-15T12:00:00Z","wears":0}
    ],
    "color_of_eyes":"blue","color_of_hair":"blonde","skin_tone":"light"
  }'
```

### Response (abridged)

```json
{
  "message": {
    "outfit_obj": "{ ... }",
    "url_image": "data:image/png;base64,....",
    "local_url": "/generated/....png",
    "image_trace": { "swaps": [ ... ] }
  }
}
```

Return fields:

- `url_image`: inline data URL (always returned; suitable for microservice use).
- `local_url`: returned only when `GEMINI_SAVE_LOCAL=1` (for local testing/demo).
- `image_trace`: per‑step details plus final URLs.

Pairing rule used when >2 garments are present (max 3 swaps): top, bottom, headwear, footwear, outer; applied in pairs (e.g., `top+bottom`, then `footwear+outer`).
