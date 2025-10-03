#!/usr/bin/env python3

import json
import os
from datetime import datetime
from typing import Any, Dict
import argparse

import requests

BASE_URL_DEFAULT = "http://127.0.0.1:8000"
DATASET_PATH_DEFAULT = os.path.join(os.path.dirname(__file__), "first_run_json", "quick_dataset.json")
TIMEOUT_DEFAULT = 180


def main() -> None:
    parser = argparse.ArgumentParser(description="Run a single /recommendations/v3 request")
    parser.add_argument("--user-image", required=True, help="URL of the user image (required)")
    parser.add_argument("--base-url", default=BASE_URL_DEFAULT, help=f"API base URL (default: {BASE_URL_DEFAULT})")
    parser.add_argument("--dataset", default=DATASET_PATH_DEFAULT, help="Path to dataset JSON (default: quick_dataset.json)")
    parser.add_argument("--dataset-index", type=int, default=0, help="Index of case to use from dataset (default: 0)")
    parser.add_argument("--sex", default="woman", choices=["man", "woman"], help="Sex override for this run (default: woman)")
    parser.add_argument("--timeout", type=int, default=TIMEOUT_DEFAULT, help=f"HTTP timeout seconds (default: {TIMEOUT_DEFAULT})")

    args = parser.parse_args()

    with open(args.dataset, "r", encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, list) or not data:
        raise SystemExit("Dataset must be a non-empty JSON array")
    if not (0 <= args.dataset_index < len(data)):
        raise SystemExit(f"dataset-index out of range 0..{len(data)-1}")

    case: Dict[str, Any] = data[args.dataset_index]

    payload = {
        "event": case.get("event", "Casual"),
        "mods_case": case.get("mods_case", "advanced"),
        "sex": args.sex,
        "age": case.get("age", 30),
        "items": case.get("items", []),
        "color_of_eyes": case.get("color_of_eyes", "brown"),
        "color_of_hair": case.get("color_of_hair", "black"),
        "skin_tone": case.get("skin_tone", "medium"),
        "user_image": args.user_image,
    }

    out_dir = os.path.join(os.path.dirname(__file__), "first_run_json")
    os.makedirs(out_dir, exist_ok=True)
    ts = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
    out_path = os.path.join(out_dir, f"v3_result_{ts}.json")

    resp = requests.post(
        args.base_url.rstrip("/") + "/recommendations/v3",
        json=payload,
        timeout=args.timeout,
    )

    result = {
        "http_status": resp.status_code,
        "body": None,
        "error": None,
    }
    try:
        result["body"] = resp.json()
    except Exception:
        result["body"] = resp.text

    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(result, f, ensure_ascii=False, indent=2)

    print(f"Saved v3 result to: {out_path}")


if __name__ == "__main__":
    main()
