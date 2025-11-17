import os
from typing import List, Dict, Any
from io import BytesIO
import time
import base64

from PIL import Image
import logging
import requests
from dotenv import load_dotenv
from google import genai

load_dotenv()

MODEL_NAME = os.getenv("GEMINI_IMAGE_MODEL", "gemini-2.5-flash-image-preview")
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")

MODEL_PORTRAIT_PROMPT = (
    "Make me look like a professional fashion model standing confidently against a plain dark background "
    "(charcoal or black). Dress me in stylish, high-end model clothing that fits naturally with my body and posture "
    "— think modern, elegant, and photogenic. Keep the lighting soft but complete, evenly illuminating my entire body "
    "and face without harsh shadows. Remove all distractions, and focus on my expression, posture, and proportions. "
    "Preserve my facial likeness exactly."
)

client = genai.Client(api_key=GEMINI_API_KEY)
logger = logging.getLogger("gemini")
logger.setLevel(logging.getLogger().level)

DEFAULT_HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36",
    # Prefer PNG/JPEG to avoid AVIF/WEBP decode issues and HTML fallbacks
    "Accept": "image/png,image/jpeg,image/apng,image/*;q=0.8,*/*;q=0.5",
    "Accept-Language": "en-US,en;q=0.9",
}

def build_swap_prompt(garments: List[dict]) -> str:
    return """
Put this garment on me, but change only the part of my outfit that matches the garment.

Do not remove or alter any other clothing I'm wearing.

Rules:

Swap only the matching clothing region.
Example: If I give you a jacket, change only the jacket. Keep the shirt, pants, shoes, and everything else as they are.

Use only the exact garment from the garment image.

Keep my face, body, pose, and proportions the same.

Make the garment sit on me naturally — draping, shadows, contact points.

If the garment image is cut off, fill the missing parts in a way that matches the style and my pose.

Keep the full body, head to toe, centered as it is.

Steps:

Identify the garment type (jacket, shirt, pants, shoes, etc.).

Replace only that part.

Leave everything else untouched.

Output:
One full body image of me wearing only that garment swapped onto my body.
    """


def _is_data_url(value: str) -> bool:
    return isinstance(value, str) and value.startswith("data:image/")


def _image_from_data_url(data_url: str) -> Image.Image:
    try:
        header, b64 = data_url.split(",", 1)
    except ValueError:
        raise ValueError("Invalid data URL")
    raw = base64.b64decode(b64)
    return Image.open(BytesIO(raw)).convert("RGBA")


def image_from_url_or_data_url(value: str) -> Image.Image:
    if _is_data_url(value):
        return _image_from_data_url(value)
    return _download_image_pil(value)


def generate_swap_once(base_image: str, garment_image_urls: List[str], prompt: str) -> Dict[str, Any]:
    """Single swap invocation: applies garment images onto the base image using Gemini.

    base_image: URL or data URL
    garment_image_urls: list of garment image URLs (may be empty for style-only prompts)
    prompt: instruction built by build_swap_prompt
    """
    logger.info("gemini.swap.step.start", extra={
        "base_is_data_url": str(base_image).startswith("data:image/"),
        "base_preview": str(base_image)[:256],
        "garments": garment_image_urls,
        "model": MODEL_NAME,
        "prompt": prompt,
    })
    t0 = time.monotonic()
    images: List[Image.Image] = []
    # Base image MUST be first so it is image 1 as referenced in the prompt
    try:
        base_pil = image_from_url_or_data_url(base_image)
        images.append(base_pil)
    except Exception as exc:
        logger.exception("gemini.swap.base_image.load_failed", extra={"error": str(exc)})
        raise

    for url in garment_image_urls:
        try:
            images.append(_download_image_pil(url))
        except Exception:
            logger.warning("gemini.swap.garment.download_failed", extra={"url": url})
            continue

    contents = [*images, prompt]

    call_t0 = time.monotonic()
    resp = client.models.generate_content(
        model=MODEL_NAME,
        contents=contents,
    )
    call_ms = int((time.monotonic() - call_t0) * 1000)

    step_trace = {
        "base": base_image,
        "garments": garment_image_urls,
        "model": MODEL_NAME,
        "generated_urls": [],
    }

    final_url = None
    try:
        cand = (getattr(resp, 'candidates', []) or [None])[0]
        if cand and getattr(cand, 'content', None):
            parts = getattr(cand.content, 'parts', []) or []
            for part in parts:
                inline = getattr(part, 'inline_data', None)
                if inline and getattr(inline, 'data', None):
                    blob = inline.data
                    if isinstance(blob, bytes):
                        b64 = base64.b64encode(blob).decode('ascii')
                    else:
                        b64 = blob
                    final_url = f"data:image/png;base64,{b64}"
                    step_trace["generated_urls"].append(final_url)
                    break
        else:
            logger.warning("gemini.swap.response.no_parts")
    except Exception:
        logger.exception("gemini.swap.response.parse_failed")

    total_ms = int((time.monotonic() - t0) * 1000)
    logger.info("gemini.swap.step.end", extra={"has_result": bool(final_url), "model": MODEL_NAME, "gen_ms": call_ms, "duration_ms": total_ms})
    return {"image_trace": step_trace, "final_url": final_url}


def generate_model_portrait(user_image: str, prompt: str = MODEL_PORTRAIT_PROMPT) -> Dict[str, Any]:
    """Generate a model-style portrait from a single user image using the provided prompt."""
    logger.info(
        "gemini.model_portrait.start",
        extra={
            "user_image_preview": str(user_image)[:256],
            "model": MODEL_NAME,
            "prompt": prompt,
        },
    )
    t0 = time.monotonic()

    try:
        base_pil = image_from_url_or_data_url(user_image)
    except Exception as exc:
        logger.exception("gemini.model_portrait.base_image.load_failed", extra={"error": str(exc)})
        raise

    contents = [base_pil, prompt]

    call_t0 = time.monotonic()
    resp = client.models.generate_content(model=MODEL_NAME, contents=contents)
    call_ms = int((time.monotonic() - call_t0) * 1000)

    trace = {
        "base": user_image,
        "model": MODEL_NAME,
        "generated_urls": [],
    }

    final_url = None
    try:
        cand = (getattr(resp, "candidates", []) or [None])[0]
        if cand and getattr(cand, "content", None):
            parts = getattr(cand.content, "parts", []) or []
            for part in parts:
                inline = getattr(part, "inline_data", None)
                if inline and getattr(inline, "data", None):
                    blob = inline.data
                    if isinstance(blob, bytes):
                        b64 = base64.b64encode(blob).decode("ascii")
                    else:
                        b64 = blob
                    final_url = f"data:image/png;base64,{b64}"
                    trace["generated_urls"].append(final_url)
                    break
        else:
            logger.warning("gemini.model_portrait.response.no_parts")
    except Exception:
        logger.exception("gemini.model_portrait.response.parse_failed")

    total_ms = int((time.monotonic() - t0) * 1000)
    logger.info(
        "gemini.model_portrait.end",
        extra={"has_result": bool(final_url), "model": MODEL_NAME, "gen_ms": call_ms, "duration_ms": total_ms},
    )
    return {"image_trace": trace, "final_url": final_url}

def _download_image_pil(url: str, max_attempts: int = 5) -> Image.Image:
    backoff = 1.0
    last_exc = None
    for _ in range(max_attempts):
        try:
            r = requests.get(url, headers=DEFAULT_HEADERS, timeout=90)
            if r.status_code == 429:
                ra = r.headers.get("Retry-After")
                sleep_s = float(ra) if ra else backoff
                time.sleep(min(max(sleep_s, 0.5), 8.0))
                backoff = min(backoff * 2.0, 8.0)
                continue
            r.raise_for_status()
            img = Image.open(BytesIO(r.content)).convert("RGBA")
            logger.debug("gemini.download.success", extra={"url": url, "status": r.status_code, "bytes": len(r.content)})
            return img
        except Exception as exc:
            last_exc = exc
            time.sleep(min(backoff, 5.0))
            backoff = min(backoff * 2.0, 8.0)
    logger.error("gemini.download.failed", extra={"url": url, "error": str(last_exc)})
    raise last_exc
