import json
from openai import OpenAI
from pydantic import BaseModel, Field
from enum import Enum
from typing import List, Optional
import os

from dotenv import load_dotenv
load_dotenv() 

from core.helpers.clothes_categories import CategoryEnum
from core.helpers.clothes_categories import SubcategoryEnumTShirts
from core.helpers.clothes_categories import SubcategoryEnumLongSleeve
from core.helpers.clothes_categories import SubcategoryEnumPants
from core.helpers.clothes_categories import SubcategoryEnumShoes
from core.helpers.clothes_categories import SubcategoryEnumShirt
from core.helpers.clothes_categories import SubcategoryEnumDress
from core.helpers.clothes_categories import SubcategoryEnumOutwear
from core.helpers.clothes_categories import SubcategoryEnumShorts
from core.helpers.clothes_categories import SubcategoryEnumHat 
from core.helpers.clothes_categories import SubcategoryEnumSkirt
from core.helpers.clothes_categories import SubcategoryEnumPolo
from core.helpers.clothes_categories import SubcategoryEnumUndershirt
from core.helpers.clothes_categories import SubcategoryEnumBlazer
from core.helpers.clothes_categories import SubcategoryEnumHoodie
from core.helpers.clothes_categories import SubcategoryEnumBody
from core.helpers.clothes_categories import SubcategoryEnumTop
from core.helpers.clothes_categories import SubcategoryEnumBlouse

class ClothingItem(BaseModel):
    name: CategoryEnum = Field(
        ..., 
        title="Category", 
        description="Clothing category"
    )
    description: Optional[str] = Field(
        None, 
        title="Description", 
        description="Description of the clothes in the picture"
    )
    subcategory: Optional[str] = Field(
        ..., 
        title="Subcategory", 
        description="Clothing subcategory"
    )
    color: str = Field(
        ..., 
        title="Color", 
        description="Clothing color"
    )
    brand: Optional[str] = Field(
        None, 
        title="Brand", 
        description="Clothing brand"
    )
    pattern: Optional[str] = Field(
        ...,
        description="Describe the pattern on fabric",
        enum=[
            "Solid", "Stripes", "Polka Dots", "Floral", "Plaid", "Herringbone", "Chevron",
            "Ombre", "Tie-Dye", "Geometric", "Checkerboard", "Animal Print", "Camouflage",
            "Abstract", "Paisley", "Other"
        ]
    )
    
    @classmethod
    def get_subcategories(cls, category: CategoryEnum) -> List[str]:
        if category == CategoryEnum.T_SHIRTS:
            return [subcategory.value for subcategory in SubcategoryEnumTShirts]
        elif category == CategoryEnum.LONG_SLEEVE:
            return [subcategory.value for subcategory in SubcategoryEnumLongSleeve]
        elif category == CategoryEnum.PANTS:
            return [subcategory.value for subcategory in SubcategoryEnumPants]
        elif category == CategoryEnum.SHOES:
            return [subcategory.value for subcategory in SubcategoryEnumShoes]
        elif category == CategoryEnum.SHIRT:
            return [subcategory.value for subcategory in SubcategoryEnumShirt]
        elif category == CategoryEnum.DRESS:
            return [subcategory.value for subcategory in SubcategoryEnumDress]
        elif category == CategoryEnum.OUTWEAR:
            return [subcategory.value for subcategory in SubcategoryEnumOutwear]
        elif category == CategoryEnum.SHORTS:
            return [subcategory.value for subcategory in SubcategoryEnumShorts]
        elif category == CategoryEnum.HAT:
            return [subcategory.value for subcategory in SubcategoryEnumHat]
        elif category == CategoryEnum.SKIRT:
            return [subcategory.value for subcategory in SubcategoryEnumSkirt]
        elif category == CategoryEnum.POLO:
            return [subcategory.value for subcategory in SubcategoryEnumPolo]
        elif category == CategoryEnum.UNDERSHIRT:
            return [subcategory.value for subcategory in SubcategoryEnumUndershirt]
        elif category == CategoryEnum.BLAZER:
            return [subcategory.value for subcategory in SubcategoryEnumBlazer]
        elif category == CategoryEnum.HOODIE:
            return [subcategory.value for subcategory in SubcategoryEnumHoodie]
        elif category == CategoryEnum.BODY:
            return [subcategory.value for subcategory in SubcategoryEnumBody]
        elif category == CategoryEnum.TOP:
            return [subcategory.value for subcategory in SubcategoryEnumTop]
        elif category == CategoryEnum.BLOUSE:
            return [subcategory.value for subcategory in SubcategoryEnumBlouse]
        
def clothes_recognition_openai(image_url: str):
    prompt = """
        Identify the type of clothing in the image. Extract the category, subcategory, color, and brand if possible.
        Format the response as JSON with fields: name, description, subcategory, color, brand.
    """
    
    client = OpenAI(
        api_key=os.getenv('OPENAI_KEY'),  
    )
        
    response = client.beta.chat.completions.parse(
        model="gpt-4o-mini",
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
        max_tokens=200,
        response_format=ClothingItem,
    )
    return json.loads(response.choices[0].message.content)