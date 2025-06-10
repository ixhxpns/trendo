from typing import List, Optional
from pydantic import BaseModel


class Item(BaseModel):
    event: str = "Smart Casual"
    sex: str = "man"
    clothes: str = "while tshit, black shoes, red pants"

class Category(BaseModel):
    id: int
    createdAt: str 
    updatedAt: str
    name: str = "Pants"
    
class SubCategory(BaseModel):
    id: int
    createdAt: str 
    updatedAt: str
    name: str = "Jeans"
    category: Category 

class ClothesItem(BaseModel):
    id: int
    createdAt: str 
    updatedAt: str
    name: str = "Denim Jeans"
    color: str = "Blue"
    pattern: str = "Solid"
    brand: str = "Levi’s"
    image: Optional[str] = None 
    description: str = "Classic blue jeans"
    wears: int = 0
    subcategory: SubCategory

    
class RecommendationInput(BaseModel):
    event: str = "Casual"
    mods_case: str = "simple"
    sex: str = "man"
    age: int = 33
    items: List[ClothesItem]
    color_of_eyes: str = "blue"
    color_of_hair: str = "black"
    skin_tone: str = "white"
    
class InspirationInput(BaseModel):
    items: List[ClothesItem]
    sex: str = "man"
    
class ClothesRecognition(BaseModel):
    url: str
    
class AIStylist(BaseModel):
    url: str
    event: str = "Casual"