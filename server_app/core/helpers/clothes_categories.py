from enum import Enum

class CategoryEnum(str, Enum):
    T_SHIRTS = "T-Shirts"
    LONG_SLEEVE = "Long Sleeve"
    PANTS = "Pants"
    SHOES = "Shoes"
    SHIRT = "Shirt"
    DRESS = "Dress"
    OUTWEAR = "Outwear"
    SHORTS = "Shorts"
    HAT = "Hat"
    SKIRT = "Skirt"
    POLO = "Polo"
    UNDERSHIRT = "Undershirt"
    BLAZER = "Blazer"
    HOODIE = "Hoodie"
    BODY = "Body"
    TOP = "Top"
    BLOUSE = "Blouse"

colors_categories = [
    'Pastel Pink', 'Black', 'White', 'Red', 'Blue', 'Beige', 'Olive Green', 'Orange', 'Green', 'Deep Red', 'Lavender', 'Sky Blue', 'Violet', 'Mustard', 'Gray', 'Brown', 'Other'
]

arr_categories = [
     "T-Shirts", 
     "Long Sleeve", 
     "Pants", 
     "Shoes", 
     "Shirt", 
     "Dress", 
     "Outwear", 
     "Shorts", 
     "Hat",
     "Skirt", 
    "Polo", 
    "Undershirt", 
    "Blazer",
    "Hoodie", 
    "Body", 
    "Top",
    "Blouse"
]

arr_pattern = [
    "Solid", 
    "Stripes", 
    "Polka Dots", 
    "Floral", 
    "Plaid", 
    "Herringbone", 
    "Chevron",
    "Ombre", 
    "Tie-Dye", 
    "Geometric", 
    "Checkerboard", 
    "Animal Print", 
    "Camouflage",
    "Abstract", 
    "Paisley", 
    "Other"
]



arr_subcategories = [
    
    # T-Shirts
    "Graphic T-Shirts",
    "Plain T-Shirts",
    "Oversized T-Shirts",
    "Fitted T-Shirts",
    "Cropped T-Shirts",
    "Henley T-Shirts",

    # Long Sleeve
    "Casual Long Sleeve",
    "Formal Long Sleeve",
    "Thermal Long Sleeve",
    "Oversized Long Sleeve",
    "Fitted Long Sleeve",
    "Long Sleeve Tunics",

    # Pants
    "Jeans",
    "Chinos",
    "Joggers",
    "Cargo Pants",
    "Leggings",
    "Formal Trousers",
    "Culottes"

    # Shoes
    "Sneakers",
    "Loafers",
    "Sandals",
    "Boots",
    "Heels",
    "Flats",
    "Athletic Shoes",
    "Oxfords",

    # Shirt
    "Casual Shirts",
    "Formal Shirts",
    "Denim Shirts",
    "Flannel Shirts",
    "Printed Shirts",
    "Linen Shirts",
    "Polo Shirts",

    # Dress
    "Casual Dresses",
    "Formal Dresses",
    "Maxi Dresses",
    "Mini Dresses",
    "Midi Dresses",
    "Bodycon Dresses",
    "Shift Dresses",
    "Wrap Dresses",
    "Cocktail Dresses",

    # Outwear
    "Jackets (Bomber, Denim, Puffer)", # лишаємо :) 
    "Coats (Trench, Parka, Overcoat)", # лишаємо :)
    "Blazers",
    "Cardigans",
    "Vests",
    "Ponchos",
    "Raincoats",

    # Shorts
    "Denim Shorts",
    "Cargo Shorts",
    "Athletic Shorts",
    "Chino Shorts",
    "High-Waisted Shorts",
    "Bermuda Shorts",

    # Hat
    "Baseball Caps",
    "Beanies",
    "Fedoras",
    "Sun Hats",
    "Bucket Hats",
    "Visors",

    # Skirt
    "Mini Skirts",
    "Midi Skirts",
    "Maxi Skirts",
    "Pleated Skirts",
    "Pencil Skirts",
    "Wrap Skirts",
    "A-line Skirts",

    # Polo
    "Casual Polos",
    "Formal Polos",
    "Striped Polos",
    "Solid Color Polos",
    "Long Sleeve Polos",
    "Slim Fit Polos",

    # Undershirt
    "Sleeveless Undershirts",
    "Short Sleeve Undershirts",
    "Long Sleeve Undershirts",
    "Thermal Undershirts",
    "Compression Undershirts",

    # Blazer
    "Casual Blazers",
    "Formal Blazers",
    "Single-Breasted Blazers",
    "Double-Breasted Blazers",
    "Slim Fit Blazers",
    "Oversized Blazers",

    # Hoodie
    "Pullover Hoodies",
    "Zip-Up Hoodies",
    "Oversized Hoodies",
    "Fitted Hoodies",
    "Graphic Hoodies",
    "Sleeveless Hoodies",

    # Body
    "Bodysuits (Casual, Formal)", # лишаємо
    "Lingerie Bodysuits",
    "Ribbed Bodysuits",
    "Mesh Bodysuits",
    "Turtleneck Bodysuits",

    # Top
    "Tank Tops",
    "Camisoles",
    "Crop Tops",
    "Halter Tops",
    "Off-Shoulder Tops",
    "Peplum Tops",

    # Blouse
    "Casual Blouses",
    "Formal Blouses",
    "Sleeveless Blouses",
    "Long Sleeve Blouses",
    "Wrap Blouses",
    "Ruffled Blouses"
]