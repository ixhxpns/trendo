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
from core.helpers.schemas import AIStylist
from core.helpers.ai_stylist_client import OpenAIStylistClient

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
    
class AIStylistStructure(BaseModel):
    general_feedback: Optional[str] = Field(
        None, 
        title="general_feedback", 
        description="Provide feneral feedback"
    )
    style: Optional[str] = Field(
        None, 
        title="style", 
        description="Provide style feedback"
    )
    color_pattern: Optional[str] = Field(
        None, 
        title="color_pattern", 
        description="Provide color and pattern insights"
    )
    clothes_match: Optional[str] = Field(
        None, 
        title="clothes_match", 
        description="Provide clothes match feedback"
    )
    tips_tricks: Optional[str] = Field(
        None, 
        title="tips_tricks", 
        description="Provide tips and tricks"
    )

        
def clothes_recognition_openai(image_url: str):
    prompt = """
        Identify the type of clothing in the image. Extract the category, subcategory, color, and brand if possible.
        Format the response as JSON with fields: name, description, subcategory, color (as array), brand. 
        For property description provide  detailed description to 200 characters
        If a clothes item has several colours - return several
        Analyse only clothes, not background
    """
    
    client = OpenAI(
        api_key=os.getenv('OPENAI_KEY'),  
    )
        
    response = client.beta.chat.completions.parse(
        model="gpt-4.1-mini", #gpt-4.1-mini #gpt-4o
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

def ai_stylist_openai(item):
    
    url_protocol = './core/config/fashion_protocol.txt'
    with open(url_protocol, "r", encoding="utf-8") as file:
        fashion_protocol = file.read()
    
    event = item.event
    prompt = f"""
        You are a professional fashion stylist for this event: {event}. 
        Analyze the provided outfit or wardrobe selection and give structured feedback in the following format:
        General Style Feedback: Briefly describe the overall style (e.g., casual, chic, streetwear, business formal) and how cohesive the outfit looks. Mention if the outfit aligns with current fashion trends or has a timeless appeal.
        Color Coordination: Evaluate the color scheme. Are the colors complementary, analogous, neutral, or clashing? Suggest improvements if the color palette lacks harmony or balance.
        Pattern Matching: If the outfit contains patterns (e.g., stripes, florals, checks), assess how well they work together. Highlight whether the combination is visually appealing or overly busy.
        Clothing Match & Fit: Examine how the clothing pieces pair with each other — do the cuts, silhouettes, and fabrics work well together? Does the outfit enhance the body shape or create imbalance?
        Tips & Tricks: Provide 2–3 actionable suggestions. These may include styling tips (e.g., tucking in the shirt, adding a belt), accessory recommendations, or substitutions to improve the outfit's appeal.
        
        Do this analysation and recommendation with using this protocol: {fashion_protocol}
    """
    
    print('prompt: ', prompt)
    
    client = OpenAI(
        api_key=os.getenv('OPENAI_KEY'),  
    )
        
    response = client.beta.chat.completions.parse(
        model="gpt-4.1-mini", #gpt-4.1-mini #gpt-4o
        messages=[
            {"role": "system", "content": "You are an AI stylist"},
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {"type": "image_url", "image_url": {"url": item.url}}
                ]
            }
        ],
        max_tokens=5000,
        response_format=AIStylistStructure,
    )
    
    return json.loads(response.choices[0].message.content)

def ai_stylist_quick_insights(item: AIStylist):
    """
    Legacy-style wrapper that returns quick insights using the new structured client
    while preserving legacy module placement and return shape expectations.
    """
    
    api_key = os.getenv('OPENAI_KEY')
    client = OpenAIStylistClient(api_key=api_key)
    result = client.get_quick_insights_sync(item)
    if result.get("success"):
        return result.get("insights")
    return {"success": False, "error": result.get("error", "Unknown error")}