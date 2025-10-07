from fastapi import FastAPI, Depends
import uvicorn
import chromadb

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
from core.helpers.schemas import Item, RecommendationInput, RecommendationInputV3, ClothesRecognition, AIStylist, InspirationInput, InspirationSearch
import openai
import os
from starlette.staticfiles import StaticFiles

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
    response = recommendation_core_v3(index, item, True)
    return {"message": response}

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
    response = ai_stylist_quick_insights(item)
    return {"message": response}

if __name__ == "__main__":
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=False)