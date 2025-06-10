llm_tool_recommendation_structure = {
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

# adaptation to new categories
occasion = {
    'Casual': ['Casual Outings', 'Smart Casual', ],
    'Work': ['Business Formal', 'Business Casual', 'Smart Casual'],
    'Study': ['Casual Outings', 'Smart Casual', 'Business Casual'],
    'Party': ['Cocktail Party', 'Costume Party', 'Music Festivals'],
    'Special Event': ['Black Tie', 'White Tie', 'Traditional Ceremonies / Weddings'],
    'Sporty': ['Gym / Yoga', 'Hiking / Adventure'],
    'Travel': ['Beach Party / Vacation', 'Hiking / Adventure', 'Casual Outings']
}

mods_conf = {
    'simple': {
        'model': 'gpt-4o-mini', #gpt-4o-mini
        'num_retriver': 30,
        'data_source': ['instagram'],
        'outfit_img': 'generation',
        'fashion_prtl_url': "./core/config/fashion_protocol.txt"
    },
    'advanced': {
        'model': 'gpt-4.1-mini',  #gpt-4o
        'num_retriver': 50,
        'data_source': ['instagram', 'vogue'], 
        'outfit_img': 'gen_and_swap',
        'fashion_prtl_url': "./core/config/fashion_protocol_advanced.txt"
    }
}

example_of_input_data = {
  "event": "Casual",
  "sex": "man",
  "items": [
            {
                "id": 12,
                "createdAt": "2025-02-12T17:47:45.234Z",
                "updatedAt": "2025-02-12T17:47:45.234Z",
                "name": "Denim Jeans",
                "color": "Blue",
                "pattern": "Solid",
                "brand": "Levi’s",
                "image": "http://localhost:9000/fashion/default_items/classic_blue_jeans.png",
                "description": "Classic blue jeans",
                "wears": 0,
                "subcategory": {
                    "id": 13,
                    "createdAt": "2025-02-12T15:52:14.605Z",
                    "updatedAt": "2025-02-12T15:52:14.605Z",
                    "name": "Jeans",
                    "category": {
                        "id": 3,
                        "createdAt": "2025-02-12T15:52:14.605Z",
                        "updatedAt": "2025-02-12T15:52:14.605Z",
                        "name": "Pants"
                    }
                }
            },
            {
                "id": 11,
                "createdAt": "2025-02-12T17:43:59.308Z",
                "updatedAt": "2025-02-12T17:43:59.308Z",
                "name": "updated name",
                "color": "White",
                "pattern": "Solid",
                "brand": "Generic",
                "image": "http://localhost:9000/fashion/default_items/Classic_T-shirt_White_1.jpg",
                "description": "updated description",
                "wears": 0,
                "subcategory": {
                    "id": 6,
                    "createdAt": "2025-02-12T15:52:14.605Z",
                    "updatedAt": "2025-02-12T15:52:14.605Z",
                    "name": "Henley T-Shirts",
                    "category": {
                        "id": 1,
                        "createdAt": "2025-02-12T15:52:14.605Z",
                        "updatedAt": "2025-02-12T15:52:14.605Z",
                        "name": "T-Shirt"
                    }
                }
            },
            {
                "id": 10,
                "createdAt": "2025-02-12T17:43:18.345Z",
                "updatedAt": "2025-02-12T17:43:18.345Z",
                "name": "T-Shirts",
                "color": "Gray",
                "pattern": "Checkerboard",
                "brand": "testbrand1",
                "image": "",
                "description": "",
                "wears": 0,
                "subcategory": {
                    "id": 6,
                    "createdAt": "2025-02-12T15:52:14.605Z",
                    "updatedAt": "2025-02-12T15:52:14.605Z",
                    "name": "Henley T-Shirts",
                    "category": {
                        "id": 1,
                        "createdAt": "2025-02-12T15:52:14.605Z",
                        "updatedAt": "2025-02-12T15:52:14.605Z",
                        "name": "T-Shirt"
                    }
                }
            },
            {
                "id": 9,
                "createdAt": "2025-02-12T17:43:17.501Z",
                "updatedAt": "2025-02-12T17:43:17.501Z",
                "name": "testitem11212",
                "color": "Gray",
                "pattern": "Checkerboard",
                "brand": "testbrand1",
                "image": "",
                "description": "test item1 description1212",
                "wears": 0,
                "subcategory": {
                    "id": 6,
                    "createdAt": "2025-02-12T15:52:14.605Z",
                    "updatedAt": "2025-02-12T15:52:14.605Z",
                    "name": "Henley T-Shirts",
                    "category": {
                        "id": 1,
                        "createdAt": "2025-02-12T15:52:14.605Z",
                        "updatedAt": "2025-02-12T15:52:14.605Z",
                        "name": "T-Shirt"
                    }
                }
            },
            {
                "id": 8,
                "createdAt": "2025-02-12T17:41:25.801Z",
                "updatedAt": "2025-02-12T17:41:25.801Z",
                "name": "testitem11212",
                "color": "Gray",
                "pattern": "Checkerboard",
                "brand": "testbrand1",
                "image": "",
                "description": "test item1 description1212",
                "wears": 0,
                "subcategory": {
                    "id": 6,
                    "createdAt": "2025-02-12T15:52:14.605Z",
                    "updatedAt": "2025-02-12T15:52:14.605Z",
                    "name": "Henley T-Shirts",
                    "category": {
                        "id": 1,
                        "createdAt": "2025-02-12T15:52:14.605Z",
                        "updatedAt": "2025-02-12T15:52:14.605Z",
                        "name": "T-Shirt"
                    }
                }
            }
        ],
  "color_of_eyes": "blue",
  "color_of_hair": "black",
  "skin_tone": "white"
}