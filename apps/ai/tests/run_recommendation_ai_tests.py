#!/usr/bin/env python3

import json
import os
import sys
import time
from datetime import datetime
from typing import Any, Dict, List

import requests
from concurrent.futures import ThreadPoolExecutor, as_completed
import random

# ---------- Configurable variables (no CLI args needed) ----------
BASE_DIR = os.path.dirname(__file__)
DATASET_PATH = os.path.join(BASE_DIR, "first_run_json", "quick_dataset.json")
BASE_URL = "http://127.0.0.1:8000"
TIMEOUT_SECONDS = 120
# Set to a path to override; if None, will write to first_run_json/recommendation_results_<timestamp>.json
OUTPUT_PATH: str | None = None

# Cost estimation (USD) - override via env if desired
COST_BASE_IMAGE_USD = float(os.getenv("FAL_COST_BASE_IMAGE_USD", "0.01"))
COST_TRYON_SWAP_USD = float(os.getenv("FAL_COST_TRYON_SWAP_USD", "0.075"))

# Concurrency and retry/backoff
MAX_WORKERS = int(os.getenv("HARNESS_MAX_WORKERS", "5"))
RETRY_MAX_ATTEMPTS = int(os.getenv("HARNESS_RETRY_MAX_ATTEMPTS", "6"))
BACKOFF_BASE_SECONDS = float(os.getenv("HARNESS_BACKOFF_BASE_SECONDS", "1.0"))
BACKOFF_MAX_SECONDS = float(os.getenv("HARNESS_BACKOFF_MAX_SECONDS", "30.0"))
JITTER_SECONDS = float(os.getenv("HARNESS_JITTER_SECONDS", "0.25"))
# ---------------------------------------------------------------


def load_dataset(dataset_path: str) -> List[Dict[str, Any]]:
    with open(dataset_path, "r", encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, list):
        raise ValueError("Dataset must be a JSON array of test cases")
    return data


def validate_items_have_images(items: List[Dict[str, Any]]) -> List[str]:
    missing = []
    for item in items:
        image_url = item.get("image")
        if not image_url or not isinstance(image_url, str) or not image_url.strip():
            missing.append(str(item.get("id", "unknown")))
    return missing


def build_payload(test: Dict[str, Any]) -> Dict[str, Any]:
    payload = {
        "event": test["event"],
        "mods_case": test.get("mods_case", "advanced"),
        "sex": test["sex"],
        "age": test["age"],
        "items": test["items"],
        "color_of_eyes": test["color_of_eyes"],
        "color_of_hair": test["color_of_hair"],
        "skin_tone": test["skin_tone"],
    }
    return payload


def compute_cost_from_selection(mods_case: str, llm_selection: Dict[str, Any]) -> Dict[str, Any]:
    base_image_used = True
    swaps_used = 0

    if mods_case == "advanced" and isinstance(llm_selection, dict):
        has_outer = bool((llm_selection.get("outer_layer") or {}).get("image_url"))
        has_top = bool((llm_selection.get("top") or {}).get("image_url"))
        has_bottom = bool((llm_selection.get("bottom") or {}).get("image_url"))

        if has_outer:
            swaps_used = 1 + (1 if has_bottom else 0)
        else:
            swaps_used = (1 if has_top else 0) + (1 if has_bottom else 0)

    est_total = (COST_BASE_IMAGE_USD if base_image_used else 0.0) + swaps_used * COST_TRYON_SWAP_USD
    return {
        "unit_costs": {
            "base_image_usd": COST_BASE_IMAGE_USD,
            "tryon_swap_usd": COST_TRYON_SWAP_USD,
        },
        "base_image_used": base_image_used,
        "swaps_used": swaps_used,
        "estimated_total_usd": round(est_total, 4),
    }


def backoff_sleep(attempt: int, retry_after: float | None) -> None:
    if retry_after is not None:
        sleep_s = min(max(retry_after, 0.0), BACKOFF_MAX_SECONDS)
    else:
        sleep_s = min(BACKOFF_BASE_SECONDS * (2 ** attempt) + random.uniform(0, JITTER_SECONDS), BACKOFF_MAX_SECONDS)
    time.sleep(sleep_s)


def request_with_retries(url: str, payload: Dict[str, Any], timeout: int) -> requests.Response:
    for attempt in range(RETRY_MAX_ATTEMPTS):
        try:
            resp = requests.post(url, json=payload, timeout=timeout)
            if resp.status_code == 429:
                # Respect Retry-After if provided
                ra = resp.headers.get("Retry-After")
                retry_after = None
                try:
                    if ra is not None:
                        retry_after = float(ra)
                except Exception:
                    retry_after = None
                if attempt < RETRY_MAX_ATTEMPTS - 1:
                    backoff_sleep(attempt, retry_after)
                    continue
            if 500 <= resp.status_code < 600 and attempt < RETRY_MAX_ATTEMPTS - 1:
                backoff_sleep(attempt, None)
                continue
            return resp
        except (requests.Timeout, requests.ConnectionError):
            if attempt < RETRY_MAX_ATTEMPTS - 1:
                backoff_sleep(attempt, None)
                continue
            raise
    # Should not reach here; raise a generic error
    raise RuntimeError("Exhausted retries")


def run_single_test(base_url: str, test: Dict[str, Any], timeout: int) -> Dict[str, Any]:
    start = time.time()
    result: Dict[str, Any] = {
        "test_id": test.get("id"),
        "input": {
            "event": test.get("event"),
            "sex": test.get("sex"),
            "age": test.get("age"),
            "color_of_eyes": test.get("color_of_eyes"),
            "color_of_hair": test.get("color_of_hair"),
            "skin_tone": test.get("skin_tone"),
            "num_items": len(test.get("items", [])),
        },
        "part1": {
            "llm_selection": None,
            "raw_llm_selection": None,
        },
        "part2": {
            "image_url": None,
            "status": "pending",
            "error": None,
            "cost_estimate": None,
            "image_trace": None,
        },
        "error": None,
        "http_status": None,
        "timing_ms": {},
    }

    # Validate images presence
    missing_images = validate_items_have_images(test.get("items", []))
    if missing_images:
        result["error"] = (
            f"Items missing image URLs: {', '.join(missing_images)}"
        )
        result["part2"]["status"] = "error"
        result["timing_ms"]["total"] = int((time.time() - start) * 1000)
        return result

    # Build payload and POST
    payload = build_payload(test)
    mods_case_used = payload.get("mods_case", "advanced")
    try:
        resp = request_with_retries(
            base_url.rstrip("/") + "/recommendations/v2",
            payload,
            timeout,
        )
        result["http_status"] = resp.status_code
        if resp.status_code != 200:
            result["error"] = f"HTTP {resp.status_code}: {resp.text}"
            result["part2"]["status"] = "error"
            return result

        data = resp.json()
        message = data.get("message", {})
        outfit_obj_str = message.get("outfit_obj")
        url_image = message.get("url_image")
        image_trace = message.get("image_trace")

        result["part1"]["raw_llm_selection"] = outfit_obj_str
        parsed_selection = None
        try:
            if outfit_obj_str:
                parsed_selection = json.loads(outfit_obj_str)
                result["part1"]["llm_selection"] = parsed_selection
        except Exception as parse_err:
            result["part1"]["llm_selection"] = None
            result["part1"]["parse_error"] = str(parse_err)

        # Compute precise cost estimate from selection (no assumptions)
        result["part2"]["cost_estimate"] = compute_cost_from_selection(mods_case_used, parsed_selection or {})

        result["part2"]["image_url"] = url_image
        result["part2"]["image_trace"] = image_trace
        result["part2"]["status"] = "success" if url_image else "missing_url"

        return result
    except Exception as e:
        result["error"] = str(e)
        result["part2"]["status"] = "error"
        return result
    finally:
        result["timing_ms"]["total"] = int((time.time() - start) * 1000)


def main() -> None:
    dataset = load_dataset(DATASET_PATH)

    # Prepare output path
    if OUTPUT_PATH:
        output_path = OUTPUT_PATH
    else:
        ts = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
        output_dir = os.path.join(
            os.path.dirname(__file__),
            "first_run_json",
        )
        os.makedirs(output_dir, exist_ok=True)
        output_path = os.path.join(
            output_dir, f"recommendation_results_{ts}.json"
        )

    print(f"Running {len(dataset)} test(s) against {BASE_URL} with up to {MAX_WORKERS} workers ...")

    # Initialize output structure and write once before starting
    out = {
        "meta": {
            "base_url": BASE_URL,
            "run_at_utc": datetime.utcnow().isoformat() + "Z",
            "dataset_size": len(dataset),
            "script": os.path.basename(__file__),
            "cost_defaults": {
                "base_image_usd": COST_BASE_IMAGE_USD,
                "tryon_swap_usd": COST_TRYON_SWAP_USD,
            }
        },
        "results": [],
    }
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=2)

    # Submit tasks
    futures = []
    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        for idx, test in enumerate(dataset, 1):
            futures.append(executor.submit(run_single_test, BASE_URL, test, TIMEOUT_SECONDS))
        # Persist as tasks complete
        completed = 0
        for fut in as_completed(futures):
            res = fut.result()
            out["results"].append(res)
            completed += 1
            print(f"[completed {completed}/{len(dataset)}] test_id={res.get('test_id')} status={res.get('part2',{}).get('status')}")
            with open(output_path, "w", encoding="utf-8") as f:
                json.dump(out, f, ensure_ascii=False, indent=2)

    print(f"Saved results to: {output_path}")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("Interrupted", file=sys.stderr)
        sys.exit(130)
