import instaloader
import json
import pandas as pd

import os
from dotenv import load_dotenv
load_dotenv() 

def data_parsing():
    
    L = instaloader.Instaloader(user_agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
    L.login(os.getenv("INSTAGRAM_LOGIN"), os.getenv("INSTAGRAM_PASSWORD")) 
    
    df1 = pd.read_csv('./core/datasets/links/ds_instagram_webshops_female.csv')
    df2 = pd.read_csv('./core/datasets/links/ds_instagram_webshops_male.csv')
    
    df_list_instagram = pd.concat([df1, df2], ignore_index=True)

    extract_username = lambda url: url.rstrip("/").split("/")[-1]
    
    post_data_list = []
    
    #for index, row in df_list_instagram.head(3).iterrows():
    for index, row in df_list_instagram.iterrows():
        
        profile = instaloader.Profile.from_username(L.context, extract_username(row['Links']))

        max_posts = 50
        post_count = 0
        print('page: ', row['Links'])
        try:
            for post in profile.get_posts():
            
                if post_count >= max_posts:
                    break

                media_urls = []

                if post.typename == "GraphSidecar":
                    for sidecar in post.get_sidecar_nodes():
                        media_urls.append(sidecar.display_url)
                else:
                    media_urls.append(post.url)

                post_data = {
                    "username": profile.username,
                    "user_id": profile.userid,
                    "post_id": post.shortcode,
                    "caption": post.caption,
                    "likes": post.likes,
                    "media_urls": media_urls,
                    "post_url": f"https://www.instagram.com/p/{post.shortcode}/"
                }
                post_data_list.append(post_data)
                post_count += 1
                
        except KeyError as e:
            continue  
            

    data_to_store = {
        "posts": [
            {
                "username": post["username"],
                "user_id": post["user_id"],
                "post_id": post["post_id"],
                "caption": post["caption"],
                "likes": post["likes"],
                "media_urls": post["media_urls"],
                "post_url": post["post_url"]
            } for post in post_data_list
        ],
    }
        
    directory = "./core/datasets/data_parsed"
    os.makedirs(directory, exist_ok=True)  # Ensure the directory exists
    
    file_path = os.path.join(directory, "db_parsed_instagram_v010.json")

    with open(file_path, "w", encoding="utf-8") as json_file:
        json.dump(data_to_store, json_file, ensure_ascii=False, indent=4)

    print("Successfully saved data to JSON")
    
    
    return 'DONE'