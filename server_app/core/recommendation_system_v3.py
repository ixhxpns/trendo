import os
import json
import base64
from typing import Dict, Any, List
import logging
import time

from openai import OpenAI
from llama_index.embeddings.openai import OpenAIEmbedding
from llama_index.core.vector_stores import ( MetadataFilter, MetadataFilters, FilterOperator)

from core.helpers.recommendation_tool import llm_tool_recommendation_structure, occasion, mods_conf
from core.logging_config import get_request_id
from core.helpers.google_gemini import build_swap_prompt, generate_swap_once

from dotenv import load_dotenv
load_dotenv()

embed_model = OpenAIEmbedding(model="text-embedding-3-small", api_key=os.getenv("OPENAI_KEY"))
client = OpenAI( api_key=os.getenv('OPENAI_KEY'))

GENERATED_DIR = os.path.join(os.path.dirname(__file__), "generated")
logger = logging.getLogger("v3")
logger.setLevel(logging.getLogger().level)


def _save_data_url_png(data_url: str) -> str:
    # data:image/png;base64,....
    if not data_url.startswith("data:image/png;base64,"):
        return data_url
    b64 = data_url.split(",", 1)[1]
    data = base64.b64decode(b64)
    os.makedirs(GENERATED_DIR, exist_ok=True)
    filename = f"gemini_{os.getpid()}_{abs(hash(b64))}.png"
    path = os.path.join(GENERATED_DIR, filename)
    with open(path, "wb") as f:
        f.write(data)
    # Return served URL path
    return f"/generated/{filename}"


def recommendation_core_v3(index, input, is_prod):
    t0 = time.monotonic()
    logger.info(
        "v3.start",
        extra={
            "mods_case": getattr(input, "mods_case", None),
            "event": getattr(input, "event", None),
            "sex": getattr(input, "sex", None),
            "raw_input": getattr(input, "__dict__", None),
            "is_prod": is_prod,
        },
    )
    state_config = mods_conf[input.mods_case]

    event = input.event 
    new_events = occasion[event]

    # Build clothes list string from provided items (same as v2 but tolerant to string subcategory)
    clothes_list_str = ''
    build_t0 = time.monotonic()
    if is_prod:
        for clothes_item in input.items:
            try:
                subcat_name = getattr(clothes_item.subcategory, 'name', None) if clothes_item.subcategory is not None else None
                cat_name = getattr(getattr(clothes_item.subcategory, 'category', None), 'name', None) if subcat_name else None
            except Exception:
                subcat_name = None
                cat_name = None
            if isinstance(clothes_item.subcategory, str):
                subcat_name = clothes_item.subcategory
                cat_name = None
            parts = [
                "id:", str(clothes_item.id),
                "clothes description:", clothes_item.name or "",
                clothes_item.color or "",
                clothes_item.pattern or "",
                clothes_item.brand or "",
                clothes_item.description or "",
            ]
            if subcat_name:
                parts.append(subcat_name)
            if cat_name:
                parts.append(cat_name)
            clothes_list_str += " ".join(parts) + ' \n '
    else:
        clothes_list_str = ' '.join([it.name for it in input.items])
    logger.info(
        "v3.clothes_list_built",
        extra={
            "items_count": len(getattr(input, "items", []) or []),
            "clothes_list_preview": clothes_list_str,
            "duration_ms": int((time.monotonic() - build_t0) * 1000),
        },
    )

    filters = MetadataFilters(
        filters=[
            MetadataFilter( key="data_source", operator=FilterOperator.IN, value=state_config['data_source']), 
            MetadataFilter( key="sex", operator=FilterOperator.IN, value=[input.sex, "both"]), 
            MetadataFilter( key="event", operator=FilterOperator.IN, value=new_events),
        ]
    )
    
    retr_t0 = time.monotonic()
    retriever = index.as_retriever(retriever_mode='embedding', similarity_top_k=state_config['num_retriver'], filters=filters)
    response = retriever.retrieve(clothes_list_str)
    logger.info(
        "v3.retrieve.done",
        extra={
            "filters": {
                "data_source": state_config['data_source'],
                "sex": [input.sex, "both"],
                "event": new_events,
            },
            "top_k": state_config['num_retriver'],
            "retrieved_count": len(response or []),
            "duration_ms": int((time.monotonic() - retr_t0) * 1000),
        },
    )
    
    sorted_data = sorted(response, key=lambda x: x.node.metadata.get('likes', 0), reverse=True)
    list_of_clothes = ''
    if len(response) > 0:
        for node in sorted_data:
            list_of_clothes += node.node.text + '\n'
    else:
        list_of_clothes = 'no clothing combinations'

    # LLM function call for outfit selection
    skin_tone = input.skin_tone
    hair_color = input.color_of_hair
    eye_color = input.color_of_eyes
    sex = input.sex

    url_protocol = state_config['fashion_prtl_url']
    with open(url_protocol, "r", encoding="utf-8") as file:
        fashion_protocol = file.read()

    prompt = f"""
       Context:
        You are a professional fashion assistant helping clients choose the perfect outfit for a specific event based on their available wardrobe. 
        You have access to a filtered database of clothes and outfit combinations. 
        Your goal is to generate stylish and event-appropriate outfit proposals.

        Provide the recommendation based on this protocol:
        {fashion_protocol}

        Inputs:
        Filtered wardrobe database with with fashionable clothing combinations: {list_of_clothes}
        User wardrobe items: {clothes_list_str}
        Event type: {event}
        User attributes:
        - Skin tone: {skin_tone}
        - Hair color: {hair_color}
        - Eye color: {eye_color}
        - Gender: {sex}
        
        Recommend clothes only from user items, return none in ID if you can not recommend something 
    """

    logger.info(
        "v3.llm.prompt",
        extra={
            "model": state_config['model'],
            "prompt": prompt,
        },
    )

    llm_t0 = time.monotonic()
    response = client.chat.completions.create(
        model=state_config['model'],
        messages=[{"role": "user", "content": prompt}],
        tools=[ llm_tool_recommendation_structure],
        tool_choice={"type": "function", "function": {"name": "fashion_recommendation"}}
    )
    logger.info("v3.llm.response.received", extra={"duration_ms": int((time.monotonic() - llm_t0) * 1000)})

    llm_response = response.choices[0].message.tool_calls[0].function.arguments
    items_for_generation = json.loads(llm_response)
    logger.info("v3.llm.response.parsed", extra={"keys": list(items_for_generation.keys()), "items_for_generation": items_for_generation})

    # Enrich selection with URLs from input items
    items_by_id = {str(item.id): item for item in input.items}

    enrich_t0 = time.monotonic()
    for key, value in items_for_generation.items():
        item_id = value.get("id")
        if item_id and item_id in items_by_id:
            selected_item = items_by_id[item_id]
            # Build details robustly for new v3 item model
            try:
                subcat_name = getattr(selected_item.subcategory, 'name', None) if selected_item.subcategory is not None else None
                cat_name = getattr(getattr(selected_item.subcategory, 'category', None), 'name', None) if subcat_name else None
            except Exception:
                subcat_name = None
                cat_name = None
            if isinstance(selected_item.subcategory, str):
                subcat_name = selected_item.subcategory
                cat_name = None
            detail_parts = [
                selected_item.name or "",
                selected_item.color or "",
                selected_item.pattern or "",
                selected_item.brand or "",
                selected_item.description or "",
            ]
            if subcat_name:
                detail_parts.append(subcat_name)
            if cat_name:
                detail_parts.append(cat_name)
            value.update({
                "details": " ".join([p for p in detail_parts if p]),
                "url": selected_item.image
            })
        else:
            logger.warning("v3.enrich.missing_item", extra={"slot": key, "item_id": item_id})

    # Build enriched outfit selection with image_url per slot
    enriched_outfit_selection = {}
    for slot, slot_value in items_for_generation.items():
        enriched_outfit_selection[slot] = {
            "name": slot_value.get("name"),
            "id": slot_value.get("id"),
            "image_url": slot_value.get("url")
        }
    enriched_outfit_selection_str = json.dumps(enriched_outfit_selection)
    logger.info("v3.enrich.done", extra={"enriched": enriched_outfit_selection, "duration_ms": int((time.monotonic() - enrich_t0) * 1000)})

    # Gemini swap pipeline
    # Resolve base user image from new schema (user_image only)
    base_user_image = getattr(input, 'user_image', None)
    image_trace: Dict[str, Any] = {
        "base_user_image": base_user_image,
        "swaps": [],
        "final_data_url": None,
        "final_local_url": None,
        "request_id": get_request_id(),
    }

    # Map selection slots to normalized categories and collect available garments
    slot_to_cat = {
        "top": "top",
        "bottom": "bottom",
        "headwear": "headwear",
        "footwear": "footwear",
        "outer_layer": "outer",
    }
    # Priority order for pairing
    priority = ["top", "bottom", "headwear", "footwear", "outer"]

    present: List[dict] = []
    for slot, cat in slot_to_cat.items():
        val = items_for_generation.get(slot)
        if val and val.get("url"):
            present.append({
                "slot": slot,
                "category": cat,
                "url": val.get("url"),
                "description": val.get("details"),
            })

    if len(present) == 0 or not base_user_image:
        # Nothing to swap or missing base image
        logger.info("v3.swap.skip", extra={"present_count": len(present), "has_base": bool(base_user_image)})
        total_ms = int((time.monotonic() - t0) * 1000)
        logger.info("v3.end", extra={"duration_ms": total_ms})
        return {"outfit_obj": enriched_outfit_selection_str, "url_image": base_user_image, "local_url": None, "image_trace": image_trace}

    # Sort by priority
    present.sort(key=lambda g: priority.index(g["category"]) if g["category"] in priority else 999)

    # Build swap groups: 2 items per group, max 3 groups
    groups: List[List[dict]] = []
    i = 0
    while i < len(present) and len(groups) < 3:
        if i + 1 < len(present):
            groups.append([present[i], present[i+1]])
            i += 2
        else:
            groups.append([present[i]])
            i += 1

    logger.info("v3.swap.groups", extra={"groups": [[g["category"] for g in grp] for grp in groups]})

    # Execute swaps sequentially, chaining outputs
    current_base = base_user_image  # keep as direct URL or data URL for chaining
    # Determine whether to save locally for testing
    save_local_env = os.getenv("GEMINI_SAVE_LOCAL", "0").lower()
    save_local = save_local_env in ("1", "true", "yes")

    for idx, group in enumerate(groups):
        garments_for_prompt = [{
            "category": g["category"],
            "description": g.get("description"),
        } for g in group]
        prompt_swap = build_swap_prompt(garments_for_prompt)
        garment_urls = [g["url"] for g in group]
        logger.info("v3.swap.step.start", extra={"step_index": idx, "base_is_data_url": str(current_base).startswith("data:image/"), "garment_urls": garment_urls, "prompt": prompt_swap})
        step_t0 = time.monotonic()
        step_result = generate_swap_once(current_base, garment_urls, prompt_swap)
        step_final = step_result.get("final_url")  # data URL preferred
        served_step = _save_data_url_png(step_final) if (save_local and isinstance(step_final, str)) else None
        image_trace["swaps"].append({
            "categories": [g["category"] for g in group],
            "garment_urls": garment_urls,
            "result_data_url": step_final,
            "result_local_url": served_step,
        })
        logger.info("v3.swap.step.end", extra={"step_index": idx, "has_result": bool(step_final), "duration_ms": int((time.monotonic() - step_t0) * 1000)})
        # For chaining, keep using the data URL (not the served path) so downloads work
        if step_final:
            current_base = step_final
        else:
            logger.warning("v3.swap.step.no_image", extra={"categories": [g["category"] for g in group]})

    # Default return is inline data URL (microservice-friendly)
    final_data_url = current_base if isinstance(current_base, str) else None
    final_served = _save_data_url_png(final_data_url) if (save_local and isinstance(final_data_url, str)) else None
    image_trace["final_data_url"] = final_data_url
    image_trace["final_local_url"] = final_served
    total_ms = int((time.monotonic() - t0) * 1000)
    logger.info("v3.end", extra={"duration_ms": total_ms, "final_data_url_present": bool(final_data_url)})
    return {"outfit_obj": enriched_outfit_selection_str, "url_image": final_data_url, "local_url": final_served, "image_trace": image_trace}
