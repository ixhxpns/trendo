
import os
import json

from openai import OpenAI
from llama_index.embeddings.openai import OpenAIEmbedding
from llama_index.core.vector_stores import ( MetadataFilter, MetadataFilters, FilterOperator)

from core.helpers.img_generation import generate_all_the_outfit, swap_clothes
from core.helpers.recommendation_tool import llm_tool_recommendation_structure, occasion, mods_conf
from core.helpers.pinterest_parser import scrape_pinterest_image_urls

from dotenv import load_dotenv
load_dotenv() 

embed_model = OpenAIEmbedding(model="text-embedding-3-small", api_key=os.getenv("OPENAI_KEY"))
client = OpenAI( api_key=os.getenv('OPENAI_KEY'))

def recommendation_core_v2(index, input, is_prod):

    state_config = mods_conf[input.mods_case]

    event = input.event 
    new_events = occasion[event]

    # i have structured data, i need to convert it into string for semantic search
    clothes_list_str = ''
    if is_prod:
        for clothes_item in input.items:
            clothes_list_str += " ".join(["id: ", str(clothes_item.id), "clothes description: ", clothes_item.name, clothes_item.color, clothes_item.pattern, clothes_item.brand, clothes_item.description, clothes_item.subcategory.name, clothes_item.subcategory.category.name]) + ' \n ' 
    else:
        clothes_list_str = input.clothes
    
    filters = MetadataFilters(
        filters=[
            MetadataFilter( key="data_source", operator=FilterOperator.IN, value=state_config['data_source']), 
            MetadataFilter( key="sex", operator=FilterOperator.IN, value=[input.sex, "both"]), 
            MetadataFilter( key="event", operator=FilterOperator.IN, value=new_events),
        ]
    )
    
    retriever = index.as_retriever(retriever_mode='embedding', similarity_top_k=state_config['num_retriver'], filters=filters)
    response = retriever.retrieve(clothes_list_str)
    
    sorted_data = sorted(response, key=lambda x: x.node.metadata['likes'], reverse=True)
    #sorted_data_response = sorted_data[:15] # select top result sorted by number of likes
    #print('sorted_data: ', sorted_data)
    # handling the case when we do not have the clothes (edge case)
    list_of_clothes = ''
    if len(response) > 0:
        for node in sorted_data:
            list_of_clothes += node.node.text + '\n'
    else:
        list_of_clothes = 'no clothing combinations'
        
    # fromation request to the LLM (recommendation system)    
    skin_tone = input.skin_tone
    hair_color = input.color_of_hair
    eye_color = input.color_of_eyes
    sex = input.sex
    
    url_protocol = state_config['fashion_prtl_url']
    with open(url_protocol, "r", encoding="utf-8") as file:
        fashion_protocol = file.read()
    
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
        - Gender: {sex}
        
        Recommend clothes only from user clothes, return none in ID if you can not recommend something 
    """
    
    response = client.chat.completions.create(
        model=state_config['model'],
        messages=[{"role": "user", "content": prompt}],
        tools=[ llm_tool_recommendation_structure],
        tool_choice={"type": "function", "function": {"name": "fashion_recommendation"}}
    )
    
    llm_response = response.choices[0].message.tool_calls[0].function.arguments
    items_for_generation = json.loads(llm_response) 
    
    # outfit image generation block
    items_by_id = {str(item.id): item for item in input.items}

    for key, value in items_for_generation.items():
        item_id = value.get("id")
        if item_id and item_id in items_by_id: 
            selected_item = items_by_id[item_id]
            value.update({
                "details": " ".join([
                    selected_item.name,
                    selected_item.color,
                    selected_item.pattern,
                    selected_item.brand,
                    selected_item.description,
                    selected_item.subcategory.name,
                    selected_item.subcategory.category.name
                ]),
                "url": selected_item.image
            })
    
    if state_config['outfit_img'] == 'generation':
        outfit = [
            "Headwear: " + items_for_generation['headwear']['details'] if 'details' in items_for_generation['headwear'] else "Headwear is absent",
            "Top: " + items_for_generation['top']['details'] if 'details' in items_for_generation['top'] else "Top is absent",
            "Outer layer: " + items_for_generation['outer_layer']['details'] if 'details' in items_for_generation['outer_layer'] else "Outer layer is absent",
            "Bottom: " + items_for_generation['bottom']['details'] if 'details' in items_for_generation['bottom'] else "Bottom is absent",
            "Footwear: " + items_for_generation['footwear']['details'] if 'details' in items_for_generation['footwear'] else "Footwear is absent"
        ]
        
        outfit_img_generated = generate_all_the_outfit(input.age, eye_color, hair_color, skin_tone, outfit, sex)
        url_image = outfit_img_generated['images'][0]['url']
    else:
        
        outfit = [
            "Headwear: " + items_for_generation['headwear']['details'] if 'details' in items_for_generation['headwear'] else "Headwear is absent",
            "Top: " + items_for_generation['top']['details'] if 'details' in items_for_generation['top'] else "Top is absent",
            "Bottom: " + items_for_generation['bottom']['details'] if 'details' in items_for_generation['bottom'] else "Bottom is absent",
            "Footwear: " + items_for_generation['footwear']['details'] if 'details' in items_for_generation['footwear'] else "Footwear is absent"
        ]
        # so for advanced version we will not generate bottom part (we will swap)
        # we will swap top is outter layer is absent, if it presented we will swap the outer layer (top will be generated)
        if 'details' in items_for_generation['outer_layer']:
            # here we swap only outer_layer and bottom
            
            outfit_img_generated = generate_all_the_outfit(input.age, eye_color, hair_color, skin_tone, outfit, sex)
            
            if 'url' in items_for_generation['outer_layer']:
                img_swap_1_url = swap_clothes(outfit_img_generated['images'][0]['url'], items_for_generation['outer_layer']['url'], 'tops') 
                
                if 'url' in items_for_generation['bottom']:
                    img_swap_2_url = swap_clothes(img_swap_1_url, items_for_generation['bottom']['url'], 'bottoms') 
                    url_image = img_swap_2_url
                else:
                    url_image = img_swap_1_url
            else:
                if 'url' in items_for_generation['bottom']:
                    img_swap_2_url = swap_clothes(img_swap_1_url, items_for_generation['bottom']['url'], 'bottoms') 
                    url_image = img_swap_2_url
                else:
                    url_image = outfit_img_generated['images'][0]['url']
            
        else:
            # here we swap only top and bottom
            
                outfit_img_generated = generate_all_the_outfit(input.age, eye_color, hair_color, skin_tone, outfit, sex)
                
                if 'url' in items_for_generation['top']:
                    img_swap_1_url = swap_clothes(outfit_img_generated['images'][0]['url'], items_for_generation['top']['url'], 'tops') 
                    
                    if 'url' in items_for_generation['bottom']:
                        img_swap_2_url = swap_clothes(img_swap_1_url, items_for_generation['bottom']['url'], 'bottoms') 
                        url_image = img_swap_2_url
                    else:
                        url_image = img_swap_1_url
                else:
                    if 'url' in items_for_generation['bottom']:
                        img_swap_2_url = swap_clothes(img_swap_1_url, items_for_generation['bottom']['url'], 'bottoms') 
                        url_image = img_swap_2_url
                    else:
                        url_image = outfit_img_generated['images'][0]['url']
                
    return {  "outfit_obj": llm_response, "url_image": url_image  }


def inspiration_core(input, is_prod):

    # i have structured data, i need to convert it into string for semantic search
    #clothes_list_str = ''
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
        
    #print("input.age: ", age)
    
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
    
    prompt = f"""
       You are a fashion stylist assistant. 
       Your task is to generate a **Pinterest-friendly search query** based on the provided fashion profile.

        Use all the given input (including gender, body type, colors, patterns, and wardrobe context) to create a **single** detailed search query.
        Input:

        Gender: {sex}
        Age: {age}
        Body type: {body_type}
        Eyes colors: {eyes_color_type}
        Skin tone: {skin_tone_type}
        Hair color: {hair_color_type}
        Favourite colors: {fav_colors}
        Favourite patterns: {fav_patterns}
        Preferred clothing styles: {clothing_style_preferred}
        Substyles: {substyle}
        Wardrobe Context: {wardrobe}

        Instructions:
        - Generate a Pinterest-friendly search query that will return images of real people wearing outfits that match this style and context. 
        - The query should be optimized to bring relevant results with modern, diverse examples.
        - The query should display that we ask about models & outfits, not just clothes, items etc
        - Return exactly one unique Pinterest search query as a single sentence. Do not repeat it, do not include labels like “Pinterest search query:”, and do not add explanations or variations. Only return one sentence.
        - Use different wording, order, or synonyms in the query each time, so no two queries are identical, even with the same inputs.
        - Use synonyms or paraphrased terms for similar concepts (e.g., "vintage style" instead of "vintage outfits", or "perfect for fall days").
        - Add some sybstyles, seasons, weather information to the query
        - Understand the age and use this parameter for the generated query
        - For age less than 16 years - provide age in query
        
        A single-line Pinterest search query, e.g.:
        A women casual summer outfits with curvy body, medium skin tone, dark brown hair, wearing floral patterns and pastel colors – street style real people

        If a category (e.g., headwear) is missing in the list, skip it in the sentence.
    """
    
    completion = client.chat.completions.create(
        model="gpt-4.1",
        messages=[
            {"role": "developer", "content": "You are a helpful assistant."},
            {"role": "user", "content": prompt}
        ],
        temperature = 0.7
    )
    
    llm_response = completion.choices[0].message.content
    query_to_pinterest = llm_response 
    #print('query_to_pinterest: ', query_to_pinterest)
    response_urls = scrape_pinterest_image_urls(query_to_pinterest, max_images=input.number_of_images)

    return response_urls
