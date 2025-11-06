from fastapi import FastAPI, Depends, Request
import uvicorn
import chromadb
import logging
import time

from llama_index.vector_stores.chroma import ChromaVectorStore
from llama_index.core import VectorStoreIndex
from llama_index.embeddings.openai import OpenAIEmbedding

from core.instagram_data_parsing import data_parsing
from core.instagram_data_analysation import data_analysation_only_img
from core.instagram_data_vectorization import vectorization
from core.recommendation_system import recommendation_core_v2 
from core.recommendation_system_v3 import recommendation_core_v3
from core.inspiration import inspiration_core, inspiration_search
from core.clothes_recognition import clothes_recognition_openai, ai_stylist_openai, ai_stylist_quick_insights
from core.helpers.schemas import (
    Item,
    RecommendationInput,
    RecommendationInputV3,
    ClothesRecognition,
    AIStylist,
    InspirationInput,
    InspirationSearch,
    ModelPortraitRequest,
)
import openai
import os
from starlette.staticfiles import StaticFiles
from starlette.concurrency import iterate_in_threadpool

from dotenv import load_dotenv
load_dotenv() 

openai.api_key = os.getenv('OPENAI_KEY')

embed_model = OpenAIEmbedding(model="text-embedding-3-small", api_key=os.getenv("OPENAI_KEY"))

# Ensure local generated folder exists (for saved images)
GENERATED_DIR = os.path.join(os.path.dirname(__file__), "generated")
os.makedirs(GENERATED_DIR, exist_ok=True)

db2 = chromadb.PersistentClient(path="./chroma_db")
chroma_collection = db2.get_or_create_collection("fashion_db")
vector_store = ChromaVectorStore(chroma_collection=chroma_collection)
index = VectorStoreIndex.from_vector_store(
    vector_store,
    embed_model=embed_model,
)

app = FastAPI()

# Serve saved images
app.mount("/generated", StaticFiles(directory=GENERATED_DIR), name="generated")

from core.logging_config import setup_logging, new_request_id, set_request_id, get_request_id
from core.helpers.google_gemini import generate_model_portrait

# Initialize centralized logging
setup_logging()
logger = logging.getLogger("api")


@app.middleware("http")
async def request_logging_middleware(request: Request, call_next):
    # Accept incoming request id or generate a new one
    rid = request.headers.get("X-Request-ID") or new_request_id()
    set_request_id(rid)

    # Read and buffer body, then restore for downstream
    try:
        raw_body = await request.body()
    except Exception:
        raw_body = b""

    async def receive():
        return {"type": "http.request", "body": raw_body, "more_body": False}

    request._receive = receive  # type: ignore[attr-defined]

    start = time.monotonic()
    logger.info(
        "request.start",
        extra={
            "method": request.method,
            "path": request.url.path,
            "query": str(request.url.query),
            "headers": {k: v for k, v in request.headers.items() if k.lower() != "authorization"},
            "body": raw_body.decode("utf-8", errors="replace"),
        },
    )

    try:
        response = await call_next(request)

        # Capture response body for logging
        try:
            resp_bytes = b"".join([chunk async for chunk in response.body_iterator])  # type: ignore[attr-defined]
            response.body_iterator = iterate_in_threadpool(iter([resp_bytes]))  # type: ignore[attr-defined]
            resp_text = resp_bytes.decode("utf-8", errors="replace")
        except Exception:
            resp_text = "<streamed or binary response>"

        duration_ms = int((time.monotonic() - start) * 1000)
        logger.info(
            "request.end",
            extra={
                "status": getattr(response, "status_code", None),
                "duration_ms": duration_ms,
                "response_body": resp_text,
            },
        )
        response.headers["X-Request-ID"] = rid
        return response
    except Exception as exc:
        duration_ms = int((time.monotonic() - start) * 1000)
        logger.exception("request.exception", extra={"duration_ms": duration_ms, "error": str(exc)})
        raise


"""def get_driver():
    return driver

@app.on_event("startup")
async def startup_event():
    global driver

    opts = Options()
    opts.add_argument("--headless")
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--window-size=1920,1080")

    # disable images to speed up loads
    prefs = {"profile.managed_default_content_settings.images": 2}
    opts.add_experimental_option("prefs", prefs)

    system = platform.system().lower()
    if system == "linux":
        opts.binary_location = "/usr/bin/chromium"
        service = Service(executable_path="/usr/local/bin/chromedriver")
        driver = webdriver.Chrome(service=service, options=opts)
    else:
        driver = webdriver.Chrome(options=opts)

    # optional: set a global implicit wait
    driver.implicitly_wait(5)


@app.on_event("shutdown")
async def shutdown_event():
    if driver:
        driver.quit()

"""
@app.get("/")
def read_root():
    return {"message": "Hello, FastAPI!"}

@app.get("/data_parsing")
def parsing():
    result = data_parsing()
    return {"message": result}

@app.get("/data_analysation")
def analysation():
    result = data_analysation_only_img()
    return {"message": result}

@app.get("/vectorization")
def analysation():
    result = vectorization()
    return {"message": result}

    
@app.post("/recommendations")
def knowledge_base(item: Item):
    response = recommendation_core_v2(index, item, False)
    return {"message": response}

@app.post("/recommendations/v2")
def knowledge_base(item: RecommendationInput):

    response = recommendation_core_v2(index, item, True)
    return {"message": response}

@app.post("/recommendations/v3")
def knowledge_base(item: RecommendationInputV3):
    logger.info("endpoint.recommendations.v3.input", extra={"payload": item.model_dump()})
    response = recommendation_core_v3(index, item, True)
    logger.info("endpoint.recommendations.v3.output", extra={"result": response})
    return {"message": response, "request_id": get_request_id()}


@app.post("/models/portrait")
def generate_model_portrait_endpoint(payload: ModelPortraitRequest):
    logger.info("endpoint.models.portrait.input", extra={"payload": payload.model_dump()})
    result = generate_model_portrait(payload.user_image)
    logger.info(
        "endpoint.models.portrait.output",
        extra={"has_result": bool(result.get("final_url"))},
    )
    return {"message": result, "request_id": get_request_id()}

@app.post("/inspiration/")
def inspiration(item: InspirationInput):
    response = inspiration_core(item, True)
    return {"message": response}

@app.post("/inspiration/search")
def inspiration(item: InspirationSearch):
    response = inspiration_search(item)
    return {"message": response}

@app.post("/clothes_recognition")
def clothes_recognition(item: ClothesRecognition):

    response = clothes_recognition_openai(item.url)
    return {"message": response}

@app.post("/ai_stylist")
def ai_stylist(item: AIStylist):
    response = ai_stylist_openai(item)
    return {"message": response}

@app.post("/ai_stylist_quick_insights")
def ai_stylist_qi(item: AIStylist):
    logger.info("endpoint.ai_stylist_quick_insights.input", extra={"payload": item.model_dump()})
    response = ai_stylist_quick_insights(item)
    logger.info("endpoint.ai_stylist_quick_insights.output", extra={"result": response})
    return {"message": response, "request_id": get_request_id()}

if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=False)
