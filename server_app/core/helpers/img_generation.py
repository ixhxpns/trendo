import fal_client

def generate_all_the_outfit(age, color_of_eye, color_of_hair, skin_tone, outfit_combination, sex):
    outfit_description = ", ".join(outfit_combination)
    prompt = f"""
        A full-body, single photorealistic {sex} standing against a neutral gray background.
        Age: {age} years
        Eye color: {color_of_eye}, 
        Hair color: {color_of_hair}, 
        Skin tone: {skin_tone}. 
        Outfit includes: {outfit_description}.
        Realistic human proportions. Natural pose. High detail.
        Show only one person, standing alone, clearly in the center.
    """
    
    result = fal_client.subscribe(
        "fal-ai/minimax-image",
        #"fal-ai/stable-diffusion-v35-medium",
        arguments={
            "prompt": prompt,
            "aspect_ratio": "9:16",
            "negative_prompt": """
              duplicate people, group, multiple humans, woman, mannequin, dummy, crowd, side-by-side, collage, extra limbs, extra faces, sketch, cartoon, 3D model, unrealistic, blurry, watermark, logo, back view, side view, duplicate angles, catalog layout, fashion lineup
            """
        },
    )

    return result

def swap_clothes(model_image, garment_image, category):
    result = fal_client.subscribe(
        "fashn/tryon",
        arguments={
            "model_image": model_image,
            "garment_image": garment_image,
            "category": category
        },
    )
    
    return result['images'][0]['url']
   