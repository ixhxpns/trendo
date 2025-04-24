import json
from openai import OpenAI
from pydantic import BaseModel, Field
from typing import Optional, List
import os
from enum import Enum

from dotenv import load_dotenv
load_dotenv() 

from core.helpers.clothes_categories import CategoryEnum
from core.helpers.clothes_categories import arr_categories, arr_pattern, arr_subcategories, colors_categories

ColorEnum = Enum("ColorEnum", {c.upper().replace(" ", "_"): c for c in colors_categories})

class ClothingItem(BaseModel):
    name: CategoryEnum = Field(
        ..., 
        title="Category", 
        description="Clothing category",
        enum = arr_categories
    )
    description: Optional[str] = Field(
        None, 
        title="Description", 
        description="Description of the clothes in the picture"
    )
    subcategory: Optional[str] = Field(
        ..., 
        title="Subcategory", 
        description="Clothing subcategory",
        enum = arr_subcategories
    )
    color: Optional[List[ColorEnum]] = Field(
        ..., 
        title="Color", 
        description="Clothing color",
        #enum = colors_categories
    )
    brand: Optional[str] = Field(
        None, 
        title="Brand", 
        description="Clothing brand"
    )
    pattern: Optional[str] = Field(
        ...,
        description="Describe the pattern on fabric",
        enum=arr_pattern
    )
        
def clothes_recognition_openai(image_url: str):
    prompt = """
        Identify the type of clothing in the image. Extract the category, subcategory, color, and brand if possible.
        Format the response as JSON with fields: name, description, subcategory, color (as array), brand. 
        For property description provide very detailed description
        If a clothes item has several colours - return several
        Analyse only clothes, not background
    """
    
    client = OpenAI(
        api_key=os.getenv('OPENAI_KEY'),  
    )
        
    response = client.beta.chat.completions.parse(
        model="gpt-4o",
        messages=[
            {"role": "system", "content": "You are an AI that identifies clothing items in images."},
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {"type": "image_url", "image_url": {"url": image_url}}
                ]
            }
        ],
        max_tokens=3000,
        response_format=ClothingItem,
    )
    
    return json.loads(response.choices[0].message.content)