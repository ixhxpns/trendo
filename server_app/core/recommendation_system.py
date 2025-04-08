from llama_index.embeddings.openai import OpenAIEmbedding
from llama_index.core.vector_stores import (
    MetadataFilter,
    MetadataFilters,
    FilterOperator,
)
import os
from openai import OpenAI

import json

from dotenv import load_dotenv
load_dotenv() 

with open("./core/config/fashion_protocol.txt", "r", encoding="utf-8") as file:
    fashion_protocol = file.read()

embed_model = OpenAIEmbedding(model="text-embedding-3-small", api_key=os.getenv("OPENAI_KEY"))

def recommendation_core_v2(index, input, is_prod):

    event = input.event

    clothes_list_str = ''
    if is_prod:
        for clothes_item in input.items:
            clothes_list_str += " ".join(["id: ", str(clothes_item.id), "clothes description: ", clothes_item.name, clothes_item.color, clothes_item.pattern, clothes_item.brand, clothes_item.description, clothes_item.subcategory.name, clothes_item.subcategory.category.name]) + ' \n ' 
    else:
        clothes_list_str = input.clothes
    
    filters = MetadataFilters(
        filters=[
            MetadataFilter( key="sex", operator=FilterOperator.IN, value=[input.sex, "both"]), 
            MetadataFilter( key="event", operator=FilterOperator.EQ, value=input.event),
        ]
    )
    retriever = index.as_retriever(retriever_mode='embedding', similarity_top_k=30, filters=filters)
    response = retriever.retrieve(clothes_list_str)
    
    sorted_data = sorted(response, key=lambda x: x.node.metadata['likes'], reverse=True)
    sorted_data_response = sorted_data[:15] # select top result sorted by number of likes

    list_of_clothes = ''
    if len(response) > 0:
        for node in sorted_data_response:
            list_of_clothes += node.node.text + '\n'
    else:
        list_of_clothes = 'no clothing combinations'
        
    skin_tone = input.skin_tone
    hair_color = input.color_of_hair
    eye_color = input.color_of_eyes
    
    prompt = f"""
       Context:
        You are a professional fashion assistant helping clients choose the perfect outfit for a specific event based on their available wardrobe. 
        You have access to a filtered database of clothes and outfit combinations. 
        Your goal is to generate stylish and event-appropriate outfit proposals.

        Provide the recommendation based on this protocol:
        {fashion_protocol}

        Inputs:

        Filtered wardrobe database with with fashionable clothing combinations: {list_of_clothes}
        User clothes: {clothes_list_str}
        Event type: {event}
        User attributes:**
        - Skin tone: {skin_tone}
        - Hair color: {hair_color}
        - Eye color: {eye_color}
        
        Recommend clothes only from user clothes, return none in ID if you can not recommend something 
        
    """
    # Recommend clothes only from user clothes, return none in ID if you can not recommend something 
    # Do not generate items that the user does not own.
    #- If no suitable item exists, return `"id": "none"`.
    
    client = OpenAI(
        api_key=os.getenv('OPENAI_KEY'),  
    )
    
    response = client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[{"role": "user", "content": prompt}],
        tools=[
            {
                "type": "function",
                "function": {
                    "name": "fashion_recommendation",
                    "description": "Recommended Outfit for set of clothes",
                    "parameters": {
                        "type": "object",
                        "properties": {
                            "headwear": {
                                "type": "object", 
                                "description": "The item from user wardrobe that your recommend for headwear",
                                "properties": {
                                    "name": {"type": "string", "description": "Name of the recommended headwear item"},
                                    "id": {"type": "string", "description": "ID of the recommended headwear item"}
                                },
                                "required": ["name", "id"]
                            },
                            "top": {
                                "type": "object", 
                                "description": "The item from user wardrobe that your recommend for top",
                                "properties": {
                                    "name": {"type": "string", "description": "Name of the recommended top item"},
                                    "id": {"type": "string", "description": "ID of the recommended top item"}
                                },
                                "required": ["name", "id"]
                            },
                            "outer_layer": {
                                "type": "object", 
                                "description": "The item  from user wardrobe that your recommend for outer Layer",
                                "properties": {
                                    "name": {"type": "string", "description": "Name of the recommended outer layer item"},
                                    "id": {"type": "string", "description": "ID of the recommended outer layer item"}
                                },
                                "required": ["name", "id"]
                            },
                            "bottom": {
                                "type": "object", 
                                "description": "The item  from user wardrobe that your recommend for bottom",
                                "properties": {
                                    "name": {"type": "string", "description": "Name of the recommended bottom item"},
                                    "id": {"type": "string", "description": "ID of the recommended bottom item"}
                                },
                                "required": ["name", "id"]
                            },
                            "footwear": {
                                "type": "object", 
                                "description": "The item  from user wardrobe that your recommend for footwear",
                                "properties": {
                                    "name": {"type": "string", "description": "Name of the recommended footwear item"},
                                    "id": {"type": "string", "description": "ID of the recommended footwear item"}
                                },
                                "required": ["name", "id"]
                            },
                        },
                        "required": ["headwear", "top", "outer_layer", "bottom", "footwear"]
                    }
                }
            }
        ],
        tool_choice={"type": "function", "function": {"name": "fashion_recommendation"}}
    )

    return json.loads(response.choices[0].message.tool_calls[0].function.arguments)


