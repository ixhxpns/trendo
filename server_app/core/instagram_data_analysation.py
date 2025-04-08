import json
import os

from pathlib import Path
from openai import OpenAI
from pydantic import BaseModel, Field

from dotenv import load_dotenv
load_dotenv() 

client = OpenAI(
  api_key=os.getenv("OPENAI_KEY")
)

class QueryResponse(BaseModel):
    clothes: str = Field(
        ...,
        description="""
            Clothing, shoes, and accessories description. 
            Check that the response length is not too short (less than 5 symbols) or too long (more than 1000 symbols).
        """
    )
    sex: str = Field(
        ...,
        description="Detected gender",
        enum=["man", "woman", "both"]
    )
    event: str = Field(
        ...,
        description="The most suitable event type for the detected outfit",
        enum=[
            "Black Tie", "White Tie", "Business Formal", "Business Casual", 
            "Cocktail Party", "Casual Outings", "Smart Casual", "Beach Party / Vacation", 
            "Hiking / Adventure", "Gym / Yoga", "Traditional Ceremonies / Weddings", 
            "Religious Gatherings", "Costume Party", "Music Festivals"
        ]
    )
    weather: str = Field(
        ...,
        description="""
            In the prompt, provide information that classifies clothing for specific weather conditions. 
            The response should return only one of the following classes: 
            Freezing & Snowy, Cold & Rainy, Cool & Windy, Mild & Dry, Warm & Humid, Hot & Sunny.
        """,
        enum=["Freezing & Snowy", "Cold & Rainy", "Cool & Windy", "Mild & Dry", "Warm & Humid", "Hot & Sunny"]
    )
    
    age: str = Field(
        ...,
        description="Indicates whether the clothing item is for a child or an adult.",
        enum=["child", "adult"]
    )
    
    validation: int = Field(
        ...,
        description="Provide classification about whether this image can be used for fashion recommendation",
        enum=[1, 0]
    )

def data_analysation_only_img():
    post_data_list = []

    file_path = './core/datasets/data_parsed/db_parsed_instagram_v010.json'
    with open(file_path, "r", encoding="utf-8") as file:
        data = json.load(file)
        
    data_post = data['posts']
    for img_obj in data_post:
        for url in img_obj['media_urls']:
            result = analyze_the_url(url)
                    
            post_data = {
                "media_urls": url,
                "extracted_text": json.loads(result),
                "likes": img_obj['likes']
            }
            
            post_data_list.append(post_data) 
        
    file_path_save = './core/datasets/data_analysed/db_analysed_instagram_v010.json'
        
    with open(file_path_save, "w", encoding="utf-8") as file:
        json.dump(post_data_list, file, indent=4, ensure_ascii=False)

    
    return len(data)

def analyze_the_url(media_url):
    response = client.beta.chat.completions.parse(
        model="gpt-4o-mini",
        messages=[
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": "Identify the clothing, gender, and suitable event type for this outfit."},
                    {"type": "image_url", "image_url": {"url": media_url}}
                ],
            } 
        ],
        max_tokens=300,
        response_format = QueryResponse
    )
    return response.choices[0].message.content.strip()