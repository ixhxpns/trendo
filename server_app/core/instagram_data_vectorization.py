import json
from pathlib import Path
from llama_index.embeddings.openai import OpenAIEmbedding
from llama_index.core import Document, VectorStoreIndex, StorageContext
from llama_index.vector_stores.chroma import ChromaVectorStore
import chromadb

import os

from dotenv import load_dotenv
load_dotenv() 

embed_model = OpenAIEmbedding(model="text-embedding-3-small", api_key=os.getenv("OPENAI_KEY"))

def vectorization():
    
    type_of_source_data = 'vogue' # two types: vogue or instagram
    file_path = Path(__file__).parent / "datasets" / "data_analysed" / "vogue_collections.json"
    #file_path = Path(__file__).parent / "datasets" / "post_processing.json"
    documents = []

    with open(file_path, "r", encoding="utf-8") as file:
        data = json.load(file)
    
    if type_of_source_data == 'instagram':    
        for page in data:
            for obj in page['posts']:
                
                if ( obj['extracted_text']['validation'] == 1 and len(obj['extracted_text']['clothes']) > 0):
                    document = Document(
                        text=obj['extracted_text']['clothes'],
                        metadata={
                            "data_source": "vogue",
                            "profile_url": page['profile_url'],
                            "link": obj["link"],
                            "media_urls": obj["media_urls"],
                            "event":  obj['extracted_text']['event'], 
                            "sex":  obj['extracted_text']['sex'], 
                            "likes": obj["likes"],
                            "weather": obj['extracted_text']["weather"],
                            "age": obj['extracted_text']["age"]
                            },
                    )
                    
                    documents.append(document)
    else:
        for page in data:
            for obj in page['media_urls']:
                
                if ( obj['validation'] == 1 and len(obj['clothes']) > 0):
                    document = Document(
                        text=obj['clothes'],
                        metadata={
                            "data_source": "vogue",
                            "profile_url": page['link'],
                            "link": obj["link"],
                            "event":  obj['event'], 
                            "sex":  obj['sex'], 
                            "likes": 0,
                            "weather": obj["weather"],
                            "age": obj["age"]
                            },
                    )
                    
                    documents.append(document)
    
    db = chromadb.PersistentClient(path="./chroma_db")
    chroma_collection = db.get_or_create_collection("fashion_db")
    vector_store = ChromaVectorStore(chroma_collection=chroma_collection)
    storage_context = StorageContext.from_defaults(vector_store=vector_store)

    index = VectorStoreIndex.from_documents(
        documents, storage_context=storage_context, embed_model=embed_model
    )
    
    return "OK"
    
    