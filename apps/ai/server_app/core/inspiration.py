

import os
import json

from openai import OpenAI
from pydantic import BaseModel, Field
from typing import Optional

from core.helpers.pinterest_parser import scrape_pinterest_image_urls

client = OpenAI( api_key=os.getenv('OPENAI_KEY'))

def inspiration_core(input, is_prod):

    # i have structured data, i need to convert it into string for semantic search
    wardrobe = ""
    body_type = ""
    eyes_color_type = ""
    skin_tone_type = ""
    hair_color_type = ""
    fav_colors = ""
    fav_patterns = ""
    clothing_style_preferred = ""
    substyle = ""
    age = 33
    
    if input.age > 60:
        age = 60
    elif input.age < 1:
        age = 1
    else:
        age = input.age
    
    if is_prod:
        for clothes_item in input.items:
            wardrobe += " ".join(["item clothes description: ", clothes_item.name, clothes_item.color, clothes_item.pattern, clothes_item.brand, clothes_item.description, clothes_item.subcategory.name, clothes_item.subcategory.category.name]) + ' \n ' 
            
        body_type += " ".join(input.body_type)
        eyes_color_type += " ".join(input.eyes_color_type)
        skin_tone_type += " ".join(input.skin_tone_type)
        hair_color_type += " ".join(input.hair_color_type)
        fav_colors += " ".join(input.fav_colors)
        fav_patterns += " ".join(input.fav_patterns)
        clothing_style_preferred += " ".join(input.clothing_style_preferred)
        substyle += " ".join(input.substyle)
        
    else:
        wardrobe = input.clothes
        
    # fromation request to the LLM (recommendation system)    
    sex = input.sex
    
    if age > 16: 

        prompt = f"""
        You are a fashion stylist assistant. 
        Your task is to generate a **Pinterest-friendly search query** based on the provided fashion profile.

            Use all the given input to create a **single** detailed search query.
            Input:

            Gender: {sex}
            Age: {age}
            Favourite colors: {fav_colors}
            Favourite patterns: {fav_patterns}
            Preferred clothing styles: {clothing_style_preferred}
            Substyles: {substyle}

            Instructions:
            - Generate a Pinterest-friendly search query that will return images of real people wearing outfits that match this style and context. 
            - The query should be optimized to bring relevant results with modern, diverse examples.
            - The query should display that we ask about models & outfits, not just clothes, items etc
            - Return exactly one unique Pinterest search query as a single sentence. Do not repeat it, do not include labels like “Pinterest search query:”, and do not add explanations or variations. Only return one sentence.
            - Use different wording, order, or synonyms in the query each time, so no two queries are identical, even with the same inputs.
            - Use synonyms or paraphrased terms for similar concepts (e.g., "vintage style" instead of "vintage outfits", or "perfect for fall days").
            - Add some sybstyles or similar style, seasons, weather information to the query - add creativity
            - Understand the age and use this parameter for the generated query
            - For age less than 16 years - provide age in query
            - provide 10-15 words - no more 
        """
        
    else:
        if age >= 12:
            if sex == "man":
                sex = "Teenage boy"
            else:
                sex = "Teenage girl"
        else:
            if sex == "man":
                sex = "boy"
            else:
                sex = "girl"
            
        
        
        prompt = f"""
            You are a fashion stylist assistant. 
            Your task is to generate a **Pinterest-friendly search query** based on the provided children fashion profile.

            Use all the given input(Gender, age, colors, styles) to create a **single** detailed search query.
            Input:

            Gender: {sex}
            Age: {age}
            Favourite colors: {fav_colors}
            Preferred clothing styles: {clothing_style_preferred}

            Instructions:
            - Generate a Pinterest-friendly search query that will return images of real people wearing outfits
            - Select only one (randon) color for query
            - The query should be optimized to bring relevant results with modern, diverse examples.
            - The query should display that we ask about models & outfits, not just clothes, items etc
            - Return exactly one unique Pinterest search query as a single sentence. Do not repeat it, do not include labels like “Pinterest search query:”, and do not add explanations or variations. Only return one sentence.
            - Understand the age and use this parameter for the generated query
            - For age less than 16 years - provide age in query with 'year old'
            - do not delete teenage from query if it presented in gender
            - provide no more 6 words
        """
    
    
    completion = client.chat.completions.create(
        model="gpt-4.1",
        messages=[
            {"role": "developer", "content": "You are a helpful assistant."},
            {"role": "user", "content": prompt}
        ],
        temperature = 0.8
    )
    
    
    llm_response = completion.choices[0].message.content
    query_to_pinterest = llm_response 

    response_urls = scrape_pinterest_image_urls(query_to_pinterest, max_images=input.number_of_images)

    return response_urls

class InspirationVlaidation(BaseModel):
    is_valid: Optional[str] = Field(
        None, 
        title="is_valid", 
        description="Provide yes if search query is valid and no when invalid"
    )

def inspiration_search(input):

    age = input.age
    gender = input.sex
    query = input.search_query
    search_qeury = f"""{age} years old {gender} {query} clothes outfit"""

    response = client.beta.chat.completions.parse(
        model="gpt-4.1-mini",
        messages=[
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": "Analyze the input and understand if this query is relevant to outfit, clothes search for pinterest search"},
                    {"type": "text", "text": input.search_query}
                ],
            } 
        ],
        max_tokens=300,
        response_format = InspirationVlaidation
    )
    
    content = response.choices[0].message.content
    parsed = json.loads(content)

    print('search_qeury: ', search_qeury)

    if parsed["is_valid"].lower() == "yes":
        response_urls = scrape_pinterest_image_urls(search_qeury, max_images=input.number_of_images)
        
        return {
            "is_valid_query": True,
            "urls": response_urls
        }
    else:
        return {
            "is_valid_query": False,
            "urls": []
        }
