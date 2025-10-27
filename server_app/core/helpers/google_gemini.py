import os
from typing import List, Dict, Any
from io import BytesIO
import time
import base64

from PIL import Image, ImageOps
import logging
import time
import requests
from dotenv import load_dotenv
from google import genai

load_dotenv()

MODEL_NAME = os.getenv("GEMINI_IMAGE_MODEL", "gemini-2.5-flash-image-preview")
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")

client = genai.Client(api_key=GEMINI_API_KEY)
logger = logging.getLogger("gemini")
logger.setLevel(logging.getLogger().level)

DEFAULT_HEADERS = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36",
    # Prefer PNG/JPEG to avoid AVIF/WEBP decode issues and HTML fallbacks
    "Accept": "image/png,image/jpeg,image/apng,image/*;q=0.8,*/*;q=0.5",
    "Accept-Language": "en-US,en;q=0.9",
}


def build_prompt(event: str, sex: str, age: int, skin_tone: str, hair_color: str, eye_color: str, outfit_desc: List[str]) -> str:
    garments = "\n".join([f"- {g}" for g in outfit_desc]) if outfit_desc else "- Outfit pieces as provided"
    return (
        "Create a professional e-commerce fashion photo.\n"
        "Task: Combine the provided garment image(s) with the user photo so the person is wearing the garments.\n"
        f"Event context: {event}.\n"
        f"Subject: {sex}, age {age}, skin {skin_tone}, hair {hair_color}, eyes {eye_color}.\n"
        "Instructions (step-by-step):\n"
        "1) Use the user photo as the base; preserve identity (face, hair, body, skin tone). No face modifications.\n"
        "2) Apply garments in order (outer to inner); ensure realistic fit, drape, and layering.\n"
        f"   Garments to apply:\n{garments}\n"
        "3) Ensure every garment is clearly visible, not cropped, with clean edges and correct perspective.\n"
        "4) Use photorealistic lighting and shadows consistent with the user photo; neutral background is acceptable.\n"
        "5) Avoid duplicates, logos, watermarks, artifacts, extra limbs, distortions.\n"
        "Camera: full-body shot, straight-on, natural pose."
    )


def build_swap_prompt(garments: List[dict]) -> str:
    """Build swap prompt (1-2 garments).

    garments: List of {"category": str, "description": Optional[str]}
    """
    def cat_to_human(cat: str) -> str:
        mapping = {
            "top": "top garment (e.g., shirt, blouse, t-shirt, sweater, jacket)",
            "bottom": "bottom garment (e.g., pants, jeans, skirt, shorts)",
            "headwear": "headwear (e.g., hat, cap, beanie)",
            "footwear": "footwear (e.g., shoes, sneakers, boots, heels)",
            "outer": "outerwear (e.g., jacket, coat, blazer, hoodie, cardigan, overshirt, bomber, trench, parka)",
        }
        return mapping.get(cat, "garment")

    garments_list = "\n".join(
        [
            f"- {cat_to_human(str(g.get('category', '')))} — {str(g.get('description') or 'as depicted in the image')}"
            for g in garments
        ]
    )

    sections = [
        "Can you put these garments on me and show how I would look wearing them?",
        (
            "Task:\n"
            "- Replace ONLY the specified garments on me (image 1), using the corresponding garment images provided."
        ),
        (
            "Constraints:\n"
            "- Use only garments from the provided images—no extra elements.\n"
            "- Keep my identity, face, body, pose, and proportions unchanged (except as required for realistic garment fit).\n"
            "- Maintain anatomical accuracy and natural cloth drape, respecting the original pose and perspective.\n"
            "- Ensure realistic contact, occlusion, and shadows consistent with my pose.\n"
            "- If any garment image is cropped or partially visible, infer and complete the missing areas naturally to fit my pose and perspective."
        ),
        f"Garments to apply:\n{garments_list}",
        (
            "Framing and background:\n"
            "- Output on a plain white background (no scene, props, or text).\n"
            "- Keep me centered and fully visible head-to-toe with no cropping."
        ),
        (
            "Output:\n"
            "- Return a single high-quality image of me from image 1 now wearing exactly the specified garments.\n"
            "- Image only (no text)."
        ),
    ]
    return "\n\n".join(sections)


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


def _pad_to_square_1024(img: Image.Image) -> Image.Image:
    """Return a 1024x1024 RGBA image, original fully visible (contain), centered on transparent background."""
    if not isinstance(img, Image.Image):
        return img
    # Ensure RGBA for transparency
    im = img.convert("RGBA")
    target_size = (1024, 1024)
    # Contain resize while preserving aspect ratio
    contained = ImageOps.contain(im, target_size, method=Image.LANCZOS)
    canvas = Image.new("RGBA", target_size, (0, 0, 0, 0))
    x = (target_size[0] - contained.width) // 2
    y = (target_size[1] - contained.height) // 2
    canvas.paste(contained, (x, y))
    return canvas


def generate_swap_once(base_image: str, garment_image_urls: List[str], prompt: str) -> Dict[str, Any]:
    """Single swap invocation: applies 1-2 garment images onto base image using Gemini.

    base_image: URL or data URL
    garment_image_urls: list of 1-2 garment image URLs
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

    # Letterbox/pillarbox all inputs to 1024x1024 transparent PNG in-memory
    images = [_pad_to_square_1024(im) for im in images]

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


def generate_outfit_with_gemini(user_image_url: str, garment_image_urls: List[str], prompt: str) -> Dict[str, Any]:
    images: List[Image.Image] = []

    # Garments first
    for url in garment_image_urls:
        try:
            images.append(_download_image_pil(url))
        except Exception:
            continue

    # User base image
    images.append(_download_image_pil(user_image_url))

    # Letterbox/pillarbox all inputs to 1024x1024 transparent PNG in-memory
    images = [_pad_to_square_1024(im) for im in images]

    contents = [*images, prompt]

    # Use Client
    resp = client.models.generate_content(
        model=MODEL_NAME,
        contents=contents,
    )

    image_trace = {
        "base_user_image": user_image_url,
        "garment_reference_urls": garment_image_urls,
        "model": MODEL_NAME,
        "params": {},
        "generated_urls": [],
        "notes": "Inputs: [garment PIL images..., user PIL image, prompt] via google.genai Client",
    }

    # Extract inline bytes like the example and convert to data URL
    final_url = None
    try:
        cand = (getattr(resp, 'candidates', []) or [None])[0]
        if cand and getattr(cand, 'content', None):
            parts = getattr(cand.content, 'parts', []) or []
            for part in parts:
                inline = getattr(part, 'inline_data', None)
                if inline and getattr(inline, 'data', None):
                    blob = inline.data  # bytes 
                    if isinstance(blob, bytes):
                        b64 = base64.b64encode(blob).decode('ascii')          
                    else:
                        # Some SDKs return base64 str already
                        b64 = blob
                    final_url = f"data:image/png;base64,{b64}"
                    break
    except Exception:
        pass

    return {"image_trace": image_trace, "final_url": final_url}
