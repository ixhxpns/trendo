#!/usr/bin/env python3

import json
import os
import random
from datetime import datetime
from typing import Any, Dict, List, Tuple

BASE_DIR = os.path.dirname(__file__)
DATA_PATH = os.path.join(BASE_DIR, "data", "outfit_gen.json")
OUTPUT_PATH = os.path.join(BASE_DIR, "data", f"generated_dataset_{datetime.utcnow().strftime('%Y%m%d_%H%M%S')}.json")

# Pools
EVENTS = [
    "Casual", "Work", "Study", "Party", "Special Event", "Sporty", "Travel",
]
EYES = ["brown", "blue", "green", "hazel", "gray"]
HAIR = ["black", "brown", "blonde", "red", "gray"]
SKIN_TONES = ["light", "medium", "olive", "tan", "dark"]
SEXES = ["man", "woman"]
AGE_RANGE = (18, 60)

# Minimum category variety constraints we try to satisfy per sample
REQUIRED_SLOTS = {
    "Headwear": 0,   # optional but we try to include some
    "Tops": 2,
    "Outerwear": 1,
    "Pants": 2,
    "Footwear": 1,
}

ITEMS_PER_CASE = int(os.getenv("GEN_ITEMS_PER_CASE", "20"))
NUM_CASES = int(os.getenv("GEN_NUM_CASES", "20"))


def load_items() -> List[Dict[str, Any]]:
    with open(DATA_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)
    return data["items"]


def normalize_sex(val: str) -> str:
    v = (val or "").strip().lower()
    if v in ("man", "male", "m"): return "man"
    if v in ("woman", "female", "f"): return "woman"
    return "unisex"


def gender_ok(item_sex: str, target_sex: str) -> bool:
    s = normalize_sex(item_sex)
    return s == target_sex or s == "unisex"


def pick_with_variety(items: List[Dict[str, Any]], target_sex: str, k: int) -> List[Dict[str, Any]]:
    # Group by top-level category name
    by_cat: Dict[str, List[Dict[str, Any]]] = {}
    pool: List[Dict[str, Any]] = []

    for it in items:
        if not gender_ok(it.get("sex", ""), target_sex):
            continue
        sub = it.get("subcategory", {}) or {}
        cat = (sub.get("category", {}) or {}).get("name") or "Unknown"
        by_cat.setdefault(cat, []).append(it)
        pool.append(it)

    selected: List[Dict[str, Any]] = []

    # Satisfy minimums
    for cat, min_count in REQUIRED_SLOTS.items():
        if min_count <= 0:
            continue
        cat_pool = by_cat.get(cat, [])
        if not cat_pool:
            continue
        take = min(min_count, len(cat_pool))
        selected.extend(random.sample(cat_pool, take))

    # Fill the rest up to k with random distinct items respecting gender
    # Avoid duplicates
    used_ids = set(id(it) for it in selected)
    remaining = [it for it in pool if id(it) not in used_ids]
    need = max(0, k - len(selected))
    if need > 0 and remaining:
        take = min(need, len(remaining))
        selected.extend(random.sample(remaining, take))

    # If still short (e.g., very filtered pool), just sample from pool
    if len(selected) < k and pool:
        need = k - len(selected)
        selected.extend(random.sample(pool, min(need, len(pool))))

    # Trim if over
    return selected[:k]


def to_recommendation_items(raw_items: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    # Assign synthetic IDs and timestamps; map to expected schema
    out: List[Dict[str, Any]] = []
    now_iso = datetime.utcnow().isoformat() + "Z"
    next_id = 1000
    for it in raw_items:
        out.append({
            "id": next_id,
            "createdAt": now_iso,
            "updatedAt": now_iso,
            "name": it.get("name", "Unknown"),
            "color": it.get("color", "Unknown"),
            "pattern": it.get("pattern", "Unknown"),
            "brand": it.get("brand", "Unknown"),
            "image": it.get("image"),
            "description": it.get("description", ""),
            "wears": 0,
            "subcategory": {
                "id": next_id + 50000,
                "createdAt": now_iso,
                "updatedAt": now_iso,
                "name": (it.get("subcategory", {}) or {}).get("name", "Unknown"),
                "category": {
                    "id": next_id + 90000,
                    "createdAt": now_iso,
                    "updatedAt": now_iso,
                    "name": ((it.get("subcategory", {}) or {}).get("category", {}) or {}).get("name", "Unknown")
                }
            }
        })
        next_id += 1
    return out


def generate_case(all_items: List[Dict[str, Any]], idx: int) -> Dict[str, Any]:
    sex = random.choice(SEXES)
    items = pick_with_variety(all_items, sex, ITEMS_PER_CASE)
    rec_items = to_recommendation_items(items)

    case = {
        "id": f"gen-{idx:03d}",
        "event": random.choice(EVENTS),
        "mods_case": "advanced",
        "sex": sex,
        "age": random.randint(*AGE_RANGE),
        "color_of_eyes": random.choice(EYES),
        "color_of_hair": random.choice(HAIR),
        "skin_tone": random.choice(SKIN_TONES),
        "items": rec_items,
    }
    return case


def main() -> None:
    os.makedirs(os.path.dirname(OUTPUT_PATH), exist_ok=True)
    items = load_items()
    dataset = [generate_case(items, i + 1) for i in range(NUM_CASES)]
    with open(OUTPUT_PATH, "w", encoding="utf-8") as f:
        json.dump(dataset, f, ensure_ascii=False, indent=2)
    print(f"Wrote dataset: {OUTPUT_PATH} ({len(dataset)} cases)")


if __name__ == "__main__":
    main()
