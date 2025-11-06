from typing import List, Optional, Union
from pydantic import BaseModel, Field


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
    items: List[ClothesItemV3]
    color_of_eyes: str = "blue"
    color_of_hair: str = "black"
    skin_tone: str = "white"
    user_image: str


class ModelPortraitRequest(BaseModel):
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
    type: str = Field(
        "casual",
        description="High-level occasion type such as casual, social, formal, or work.",
        example="social",
    )
    specific_event: Optional[str] = Field(
        default=None,
        description="Optional free-text description of the exact event.",
        example="Rooftop dinner with in-laws",
    )
    dress_code: Optional[str] = Field(
        default=None,
        description="Suggested dress code or vibe for the event.",
        example="smart_casual",
    )
    duration: Optional[str] = Field(
        default=None,
        description="Legacy textual duration description (e.g., 'full evening').",
    )
    duration_hours: Optional[float] = Field(
        default=None,
        description="Numeric duration in hours for the event.",
        example=3,
    )
    activities: Optional[List[str]] = Field(
        default=None,
        description="List of planned activities to inform practicality recommendations.",
        example=["dining", "outdoors"],
    )


class WeatherInfo(BaseModel):
    temperature: Optional[float] = Field(
        default=None,
        description="Ambient temperature in Celsius.",
        example=18,
    )
    feels_like: Optional[float] = Field(
        default=None,
        description="Perceived temperature in Celsius.",
        example=17,
    )
    conditions: Optional[str] = Field(
        default=None,
        description="Short description of weather conditions (clear, overcast, rainy, etc.).",
        example="clear",
    )
    humidity: Optional[float] = Field(
        default=None,
        description="Relative humidity percentage.",
        example=55,
    )
    wind_speed: Optional[float] = Field(
        default=None,
        description="Wind speed in meters per second.",
        example=3.2,
    )
    temp_min: Optional[float] = Field(
        default=None,
        description="Minimum forecast temperature in Celsius.",
        example=15,
    )
    temp_max: Optional[float] = Field(
        default=None,
        description="Maximum forecast temperature in Celsius.",
        example=21,
    )


class UserProfile(BaseModel):
    style_personality: Optional[str] = Field(
        default=None,
        description="Primary style personality identifier.",
        example="classic",
    )
    favorite_colors: List[str] = Field(
        default_factory=list,
        description="List of go-to colors the user enjoys wearing.",
        example=["cream", "rust"],
    )
    avoid_colors: List[str] = Field(
        default_factory=list,
        description="Colors the user prefers to avoid.",
        example=["black"],
    )
    body_considerations: Optional[str] = Field(
        default=None,
        description="Notes about proportions, comfort preferences, or other body-related considerations.",
    )
    lifestyle_needs: Optional[Union[str, List[str]]] = Field(
        default=None,
        description="Key lifestyle requirements. Accepts either a single string or list of strings.",
        example=["comfortable_elegance"],
    )
    cultural_considerations: Optional[str] = Field(
        default=None,
        description="Cultural or personal considerations affecting styling advice.",
    )
    preferred_clothing_styles: List[str] = Field(
        default_factory=list,
        description="Clothing style categories the user favors.",
        example=["casual", "preppy"],
    )
    favorite_aesthetics: List[str] = Field(
        default_factory=list,
        description="Fashion aesthetics the user gravitates toward.",
        example=["vintage", "bohemian"],
    )
    preferred_patterns: List[str] = Field(
        default_factory=list,
        description="Pattern types the user prefers wearing.",
        example=["solid", "striped"],
    )
    height_cm: Optional[int] = Field(
        default=None,
        description="User height in centimeters.",
        example=168,
    )
    body_type: Optional[str] = Field(
        default=None,
        description="Primary body type descriptor.",
        example="rectangle",
    )


class AIStylist(BaseModel):
    url: str = Field(
        ...,
        description="Publicly accessible URL for the outfit image.",
        example="https://example.com/outfit.jpg",
    )
    occasion: OccasionInfo = Field(
        default_factory=OccasionInfo,
        description="Details about the occasion the outfit is intended for.",
    )
    weather: Optional[WeatherInfo] = Field(
        default=None,
        description="Weather context gathered by the system, if available.",
    )
    user_profile: UserProfile = Field(
        default_factory=UserProfile,
        description="User's style preferences and personal details gathered during onboarding.",
    )
    specific_concerns: Optional[str] = Field(
        default=None,
        description="User-supplied question or concern to address in the feedback.",
        example="Is this elegant enough?",
    )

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
