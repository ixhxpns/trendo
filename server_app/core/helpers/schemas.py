from typing import List, Optional, Union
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

# v3-specific item model supporting simplified subcategory as string
class ClothesItemV3(BaseModel):
    id: int
    createdAt: str 
    updatedAt: str
    name: str = "Denim Jeans"
    color: str = "Blue"
    pattern: str = "Solid"
    brand: str = "Levi’s"
    image: str  # required for v3 image generation
    description: str = "Classic blue jeans"
    wears: int = 0
    # Accept either plain string subcategory or legacy object
    subcategory: Union[str, SubCategory]

# v3 - Gemini-based generation requires user image (supports legacy user_image_url for backwards compatibility)
class RecommendationInputV3(BaseModel):
    event: str = "Casual"
    mods_case: str = "simple"  # kept for parity with v2 (retrieval settings), not used for image gen
    sex: str = "man"
    age: int = 33
    height: int = 175
    items: List[ClothesItemV3]
    color_of_eyes: str = "blue"
    color_of_hair: str = "black"
    skin_tone: str = "white"
    user_image: str

class InspirationInput(BaseModel):
    items: List[ClothesItem]
    sex: str = "man"
    age: int = 33
    body_type: List[str] = ["Triangle"]
    eyes_color_type: List[str] = ["Blue"]
    skin_tone_type: List[str] = ["Medium"]
    hair_color_type: List[str] = ["Black"]
    fav_colors: List[str] = ["Black"]
    fav_patterns: List[str] = ["Solid"]
    clothing_style_preferred: List[str] = ["Casual"]
    substyle: List[str] = ["Vintage"]
    number_of_images: int = 10
    
class InspirationSearch(BaseModel):
    search_query: str = ""
    number_of_images: int = 10
    sex: str = "man"
    age: int = 33
    
class ClothesRecognition(BaseModel):
    url: str
    
class OccasionInfo(BaseModel):
    type: str = "casual"  # work/social/formal/casual
    specific_event: Optional[str] = None
    dress_code: Optional[str] = None
    duration: Optional[str] = None
    # New optional numeric duration (in hours) retained alongside legacy string duration
    duration_hours: Optional[float] = None
    # Activities can now be a list; keep optional for backward compatibility
    activities: Optional[List[str]] = None

class WeatherInfo(BaseModel):
    temperature: Optional[float] = None  # Celsius
    feels_like: Optional[float] = None
    conditions: Optional[str] = None  # Clear/cloudy/rainy/windy
    humidity: Optional[float] = None  # Percentage
    wind_speed: Optional[float] = None
    # Optional min/max temperatures
    temp_min: Optional[float] = None
    temp_max: Optional[float] = None

class UserProfile(BaseModel):
    style_personality: Optional[str] = None  # classic/minimalist/romantic/edgy/bohemian/preppy
    favorite_colors: List[str] = []
    avoid_colors: List[str] = []
    body_considerations: Optional[str] = None  # Height, proportions, fit preferences
    lifestyle_needs: Optional[Union[str, List[str]]] = None
    cultural_considerations: Optional[str] = None
    # New optional extended profile fields
    preferred_clothing_styles: List[str] = []
    favorite_aesthetics: List[str] = []
    preferred_patterns: List[str] = []
    height_cm: Optional[int] = None
    body_type: Optional[str] = None

class AIStylist(BaseModel):
    url: str
    occasion: OccasionInfo = OccasionInfo()
    weather: Optional[WeatherInfo] = None
    user_profile: UserProfile = UserProfile()
    specific_concerns: Optional[str] = None

# Quick Insights Response Schemas
class MetricInsight(BaseModel):
    metric: str
    description: str

class OverallFeedback(BaseModel):
    summary: str

class StyleInsights(BaseModel):
    style_aesthetic_analysis: List[MetricInsight]
    color_pattern_insights: List[MetricInsight]
    fit_proportion_feedback: List[MetricInsight]
    weather_occasion_suitability: List[MetricInsight]

class QuickInsightsResponse(BaseModel):
    overall_feedback: OverallFeedback
    insights: StyleInsights