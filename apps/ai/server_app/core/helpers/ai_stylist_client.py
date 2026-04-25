"""
OpenAI client integration for AI Stylist functionality
Handles image analysis and consultation generation using Structured Outputs
"""

import os
import json
from typing import Optional, Dict, Any, List
from openai import OpenAI
from pydantic import BaseModel, Field
from dotenv import load_dotenv
from .schemas import AIStylist
from ..config.ai_stylist_prompt import create_ai_stylist_prompt
from ..config.ai_stylist_quick_insights_prompt import create_ai_stylist_quick_insights_prompt
import logging
import time
from core.logging_config import get_request_id

# Load environment variables
load_dotenv()
logger = logging.getLogger("ai_stylist")
# Inherit root level so central config controls verbosity
logger.setLevel(logging.NOTSET)
logger.propagate = True



# Structured output models for guaranteed JSON response
class QuickAssessment(BaseModel):
    overall_score: float = Field(description="Overall outfit score from 1-10")
    summary: str = Field(description="2-3 sentences capturing the essence of the consultation")
    key_strength: str = Field(description="The best thing about this outfit")
    key_opportunity: str = Field(description="The highest-impact improvement")


class StrengthItem(BaseModel):
    element: str = Field(description="Specific item or styling choice")
    why_it_works: str = Field(description="Technical explanation")
    style_principle: str = Field(description="Underlying fashion rule demonstrated")


class OpportunityItem(BaseModel):
    issue: str = Field(description="Specific problem identified")
    impact: str = Field(description="How this affects the overall look")
    priority: str = Field(description="Priority level: high, medium, or low")


class ActionPlan(BaseModel):
    priority: int = Field(description="Priority number (1, 2, 3, etc.)")
    action: str = Field(description="Specific change to make")
    item_details: str = Field(description="Exact description (color, style, material)")
    reasoning: str = Field(description="Why this solves the problem")
    expected_impact: str = Field(description="How this transforms the look")


class ImmediateFeedback(BaseModel):
    strengths: List[StrengthItem] = Field(description="List of outfit strengths")
    opportunities: List[OpportunityItem] = Field(description="List of improvement opportunities")
    action_plan: List[ActionPlan] = Field(description="Prioritized action items")


class SilhouetteAnalysis(BaseModel):
    score: float = Field(description="Silhouette score from 1-10")
    shape_created: str = Field(description="Overall shape (Column/A-line/etc)")
    proportion_map: str = Field(description="Description of visual proportions")
    visual_flow: str = Field(description="How the eye travels")
    balance_assessment: str = Field(description="Weight distribution")
    optimization_tip: str = Field(description="How to improve proportions")


class ColorHarmony(BaseModel):
    type: str = Field(description="Color harmony type (Analogous/Complementary/etc)")
    colors_present: List[str] = Field(description="List of colors in the outfit")
    ratio: str = Field(description="Color distribution (e.g., 60-30-10)")


class SkinToneCompatibility(BaseModel):
    undertone_match: str = Field(description="How colors work with skin tone")
    enhancement_colors: List[str] = Field(description="Colors that flatter")
    challenging_colors: List[str] = Field(description="Colors to reconsider")


class SeasonalAlignment(BaseModel):
    season_palette: str = Field(description="Season palette (Spring/Summer/Autumn/Winter)")
    match_quality: str = Field(description="How well it aligns")


class ContrastBalance(BaseModel):
    level: str = Field(description="Contrast level: high, medium, or low")
    analysis: str = Field(description="Is contrast working?")
    adjustment_needed: str = Field(description="Adjustment needed if any")


class MoodExpression(BaseModel):
    current_mood: str = Field(description="What colors communicate")
    intended_mood: str = Field(description="What occasion needs")
    alignment: str = Field(description="matched or mismatched")


class ColorInsights(BaseModel):
    score: float = Field(description="Color score from 1-10")
    color_harmony: ColorHarmony = Field(description="Color harmony analysis")
    skin_tone_compatibility: SkinToneCompatibility = Field(description="Skin tone compatibility")
    seasonal_alignment: SeasonalAlignment = Field(description="Seasonal alignment")
    contrast_balance: ContrastBalance = Field(description="Contrast balance")
    mood_expression: MoodExpression = Field(description="Mood expression")


class WeatherStrategy(BaseModel):
    score: float = Field(description="Weather appropriateness score from 1-10")
    temperature_rating: str = Field(description="Temperature rating: perfect, good, or challenging")
    comfort_analysis: str = Field(description="Detailed comfort assessment")
    practical_issues: List[str] = Field(description="List of weather-related concerns")
    solutions: List[str] = Field(description="List of weather adaptations")


class MaterialItem(BaseModel):
    item: str = Field(description="Garment name")
    material: str = Field(description="Fabric type")
    formality_tier: str = Field(description="Formality tier: luxury/elevated/smart_casual/casual/athletic")


class FabricStory(BaseModel):
    score: float = Field(description="Fabric coherence score from 1-10")
    materials_hierarchy: List[MaterialItem] = Field(description="List of materials and their formality")
    texture_relationships: str = Field(description="How textures interact")
    quality_indicators: str = Field(description="What suggests quality/lack thereof")
    coherence_score: str = Field(description="Do fabrics tell consistent story?")


class FormalityCalibration(BaseModel):
    score: float = Field(description="Formality match score from 1-10")
    current_level: str = Field(description="Current formality level with numeric score")
    required_level: str = Field(description="Required formality level with numeric score")
    gap_analysis: str = Field(description="Over/under/perfectly dressed")
    specific_adjustments: List[str] = Field(description="List of formality fixes")


class TrendAlignment(BaseModel):
    score: float = Field(description="Trend alignment score from 1-10")
    current_trends_present: List[str] = Field(description="List of current trends visible")
    timeless_elements: List[str] = Field(description="List of classic elements")
    trend_ratio: str = Field(description="Percentage trendy vs classic")
    age_appropriateness: str = Field(description="How trends suit user")
    longevity_prediction: str = Field(description="How long this look remains current")
    trend_optimization: str = Field(description="How to update if needed")


class StyleIdentity(BaseModel):
    score: float = Field(description="Style identity score from 1-10")
    detected_style: str = Field(description="What style this outfit projects")
    alignment_with_personality: str = Field(description="Match percentage with user's style")
    strengths_demonstrated: List[str] = Field(description="List of style skills shown")
    growth_opportunities: List[str] = Field(description="List of skills to develop")
    next_level_tip: str = Field(description="One specific skill to master")


class DetailedInsights(BaseModel):
    silhouette_analysis: SilhouetteAnalysis = Field(description="Silhouette analysis")
    color_insights: ColorInsights = Field(description="Color analysis")
    weather_strategy: WeatherStrategy = Field(description="Weather strategy")
    fabric_story: FabricStory = Field(description="Fabric analysis")
    formality_calibration: FormalityCalibration = Field(description="Formality calibration")
    trend_alignment: TrendAlignment = Field(description="Trend alignment")
    style_identity: StyleIdentity = Field(description="Style identity")


class Metadata(BaseModel):
    consultation_date: str = Field(description="ISO date string")
    weather_considered: bool = Field(description="Whether weather was considered")
    personal_style_considered: bool = Field(description="Whether personal style was considered")
    occasion_specific: bool = Field(description="Whether occasion-specific advice was given")


class StyleConsultationResponse(BaseModel):
    quick_assessment: QuickAssessment = Field(description="Quick assessment summary")
    immediate_feedback: ImmediateFeedback = Field(description="Immediate feedback and actions")
    detailed_insights: DetailedInsights = Field(description="Detailed analysis insights")
    metadata: Metadata = Field(description="Consultation metadata")


# V2 Models with combined fields for more concise responses
class StrengthItemV2(BaseModel):
    description: str = Field(description="Combined element and explanation in 1-2 sentences")
    style_principle: str = Field(description="Underlying fashion rule demonstrated")


class OpportunityItemV2(BaseModel):
    description: str = Field(description="Combined issue and impact in one sentence")
    priority: str = Field(description="Priority level: high, medium, or low")


class ActionPlanV2(BaseModel):
    priority: int = Field(description="Priority number (1, 2, 3, etc.)")
    description: str = Field(description="Combined action, reasoning, and expected impact in 1-2 sentences")
    item_details: str = Field(description="Exact description (color, style, material)")


class ImmediateFeedbackV2(BaseModel):
    strengths: List[StrengthItemV2] = Field(description="List of outfit strengths")
    opportunities: List[OpportunityItemV2] = Field(description="List of improvement opportunities")
    action_plan: List[ActionPlanV2] = Field(description="Prioritized action items")


class StyleConsultationResponseV2(BaseModel):
    quick_assessment: QuickAssessment = Field(description="Quick assessment summary")
    immediate_feedback: ImmediateFeedbackV2 = Field(description="Immediate feedback and actions")
    detailed_insights: DetailedInsights = Field(description="Detailed analysis insights")
    metadata: Metadata = Field(description="Consultation metadata")


# Quick Insights Structured Output Models
class MetricInsightModel(BaseModel):
    metric: str = Field(description="The metric name or percentage")
    description: str = Field(description="One sentence explanation of the metric")

class OverallFeedbackModel(BaseModel):
    summary: str = Field(description="2-3 sentences providing balanced, encouraging feedback")

class StyleInsightsModel(BaseModel):
    style_aesthetic_analysis: List[MetricInsightModel] = Field(description="Style and aesthetic analysis metrics")
    color_pattern_insights: List[MetricInsightModel] = Field(description="Color and pattern analysis metrics")
    fit_proportion_feedback: List[MetricInsightModel] = Field(description="Fit and proportion analysis metrics")
    weather_occasion_suitability: List[MetricInsightModel] = Field(description="Weather and occasion suitability metrics")

class QuickInsightsResponseModel(BaseModel):
    overall_feedback: OverallFeedbackModel = Field(description="Overall feedback summary")
    insights: StyleInsightsModel = Field(description="Categorized insights with metrics")


class OpenAIStylistClient:
    def __init__(self, api_key: Optional[str] = None):
        """Initialize OpenAI client with API key"""
        self.api_key = api_key or os.getenv("OPENAI_KEY")
        if not self.api_key:
            raise ValueError("OpenAI API key is required. Set OPENAI_KEY environment variable or pass api_key parameter.")
        
        self.client = OpenAI(api_key=self.api_key)
    
    def get_style_consultation_sync(
        self, 
        stylist_input: AIStylist,
        model: str = "gpt-4.1-mini"
    ) -> Dict[str, Any]:
        """
        Get AI style consultation with guaranteed JSON structure
        
        Args:
            stylist_input: AIStylist object with all consultation data
            model: OpenAI model to use
        
        Returns:
            Dictionary containing the structured consultation response
        """
        try:
            # Generate the consultation prompt
            prompt = create_ai_stylist_prompt(stylist_input)
            
            # Use structured outputs with beta.chat.completions.parse
            # Build API params based on model capabilities
            api_params = {
                "model": model,
                "messages": [
                    {"role": "system", "content": "You are an elite professional fashion stylist providing detailed, educational style consultations."},
                    {
                        "role": "user",
                        "content": [
                            {"type": "text", "text": prompt},
                            {
                                "type": "image_url", 
                                "image_url": {
                                    "url": stylist_input.url,
                                    "detail": "high"
                                }
                            }
                        ]
                    }
                ],
                "response_format": StyleConsultationResponse
            }
            
            # Only add temperature for models that support it
            if not (model.startswith("gpt-5") or model.startswith("o")):
                api_params["temperature"] = 0.7
                
            response = self.client.beta.chat.completions.parse(**api_params)
            
            # The response is already parsed and structured
            consultation_data = response.choices[0].message.parsed
            
            # Extract token usage including reasoning tokens for o-series models
            usage = response.usage
            input_tokens = usage.prompt_tokens if usage else 0
            output_tokens = usage.completion_tokens if usage else 0
            reasoning_tokens = 0
            
            # Check for reasoning tokens in completion_tokens_details
            if usage and hasattr(usage, 'completion_tokens_details') and usage.completion_tokens_details:
                reasoning_tokens = getattr(usage.completion_tokens_details, 'reasoning_tokens', 0)
            
            return {
                "success": True,
                "consultation": consultation_data.model_dump() if consultation_data else None,
                "raw_response": response.choices[0].message.content,
                "model_used": model,
                "tokens_used": usage.total_tokens if usage else 0,
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "reasoning_tokens": reasoning_tokens,
                "structured_output": True
            }
                
        except Exception as e:
            return {
                "success": False,
                "error": str(e),
                "consultation": None,
                "raw_response": None,
                "structured_output": False
            }
    
    def get_style_consultation_v2_sync(
        self, 
        stylist_input: AIStylist,
        model: str = "gpt-4.1-mini"
    ) -> Dict[str, Any]:
        """
        Get AI style consultation with V2 structure (combined fields)
        
        Args:
            stylist_input: AIStylist object with all consultation data
            model: OpenAI model to use
        
        Returns:
            Dictionary containing the structured consultation response with V2 format
        """
        try:
            # Import the v2 prompt function
            from ..config.ai_stylist_prompt import create_ai_stylist_prompt_v2
            
            # Generate the consultation prompt using v2
            prompt = create_ai_stylist_prompt_v2(stylist_input)
            
            # Use structured outputs with beta.chat.completions.parse
            # Build API params based on model capabilities
            api_params = {
                "model": model,
                "messages": [
                    {"role": "system", "content": "You are an elite professional fashion stylist providing detailed, educational style consultations."},
                    {
                        "role": "user",
                        "content": [
                            {"type": "text", "text": prompt},
                            {
                                "type": "image_url", 
                                "image_url": {
                                    "url": stylist_input.url,
                                    "detail": "high"
                                }
                            }
                        ]
                    }
                ],
                "response_format": StyleConsultationResponseV2
            }
            
            # Only add temperature for models that support it
            if not (model.startswith("gpt-5") or model.startswith("o")):
                api_params["temperature"] = 0.7
                
            response = self.client.beta.chat.completions.parse(**api_params)
            
            # The response is already parsed and structured
            consultation_data = response.choices[0].message.parsed
            
            # Extract token usage including reasoning tokens for o-series models
            usage = response.usage
            input_tokens = usage.prompt_tokens if usage else 0
            output_tokens = usage.completion_tokens if usage else 0
            reasoning_tokens = 0
            cached_tokens = 0
            
            # Check for reasoning tokens in completion_tokens_details
            if usage and hasattr(usage, 'completion_tokens_details') and usage.completion_tokens_details:
                reasoning_tokens = getattr(usage.completion_tokens_details, 'reasoning_tokens', 0)
            
            # Check for cached tokens in prompt_tokens_details
            if usage and hasattr(usage, 'prompt_tokens_details') and usage.prompt_tokens_details:
                cached_tokens = getattr(usage.prompt_tokens_details, 'cached_tokens', 0)
            
            return {
                "success": True,
                "consultation": consultation_data.model_dump() if consultation_data else None,
                "raw_response": response.choices[0].message.content,
                "model_used": model,
                "tokens_used": usage.total_tokens if usage else 0,
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "reasoning_tokens": reasoning_tokens,
                "cached_tokens": cached_tokens,
                "structured_output": True
            }
                
        except Exception as e:
            return {
                "success": False,
                "error": str(e),
                "consultation": None,
                "raw_response": None,
                "structured_output": False
            }
    
    def get_quick_insights_sync(
        self, 
        stylist_input: AIStylist,
        model: str = "gpt-4.1-mini"
    ) -> Dict[str, Any]:
        """
        Get AI style quick insights with percentage-based metrics
        
        Args:
            stylist_input: AIStylist object with all consultation data
            model: OpenAI model to use
        
        Returns:
            Dictionary containing the structured quick insights response
        """
        try:
            t0 = time.monotonic()
            logger.info("ai_stylist.quick_insights.marker_before_prompt")
            logger.info(
                "ai_stylist.quick_insights.start",
                extra={
                    "input": stylist_input.model_dump() if hasattr(stylist_input, "model_dump") else getattr(stylist_input, "__dict__", None),
                    "model": model,
                },
            )

            # Generate the quick insights prompt
            prompt = create_ai_stylist_quick_insights_prompt(stylist_input)
            logger.info("ai_stylist.quick_insights.marker_after_prompt")
            logger.info(
                "ai_stylist.quick_insights.prompt",
                extra={"prompt": prompt, "image_url": stylist_input.url},
            )
            
            # Build API params
            api_params = {
                "model": model,
                "messages": [
                    {"role": "system", "content": "You are an elite fashion analyst providing quick, data-driven style insights with percentage-based metrics."},
                    {
                        "role": "user",
                        "content": [
                            {"type": "text", "text": prompt},
                            {
                                "type": "image_url", 
                                "image_url": {
                                    "url": stylist_input.url,
                                    "detail": "high"
                                }
                            }
                        ]
                    }
                ],
                "response_format": QuickInsightsResponseModel
            }
            
            # Only add temperature for models that support it
            if not (model.startswith("gpt-5") or model.startswith("o")):
                api_params["temperature"] = 0.7
            
            call_t0 = time.monotonic()
            response = self.client.beta.chat.completions.parse(**api_params)
            call_ms = int((time.monotonic() - call_t0) * 1000)
            logger.info("ai_stylist.quick_insights.response.received", extra={"duration_ms": call_ms})
            
            # Parsed structured output
            insights_data = response.choices[0].message.parsed
            usage = response.usage
            input_tokens = usage.prompt_tokens if usage else 0
            output_tokens = usage.completion_tokens if usage else 0
            reasoning_tokens = 0
            cached_tokens = 0
            
            if usage and hasattr(usage, 'completion_tokens_details') and usage.completion_tokens_details:
                reasoning_tokens = getattr(usage.completion_tokens_details, 'reasoning_tokens', 0)
            if usage and hasattr(usage, 'prompt_tokens_details') and usage.prompt_tokens_details:
                cached_tokens = getattr(usage.prompt_tokens_details, 'cached_tokens', 0)

            result = {
                "success": True,
                "insights": insights_data.model_dump() if insights_data else None,
                "raw_response": response.choices[0].message.content,
                "model_used": model,
                "tokens_used": usage.total_tokens if usage else 0,
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "reasoning_tokens": reasoning_tokens,
                "cached_tokens": cached_tokens,
                "structured_output": True,
                "request_id": get_request_id(),
            }
            logger.info("ai_stylist.quick_insights.result", extra={"result": result})
            logger.info("ai_stylist.quick_insights.end", extra={"duration_ms": int((time.monotonic() - t0) * 1000)})
            return result
        except Exception as e:
            logger.exception("ai_stylist.quick_insights.error", extra={"error": str(e)})
            return {
                "success": False,
                "error": str(e),
                "insights": None,
                "raw_response": None,
                "structured_output": False,
                "request_id": get_request_id(),
            }


# Convenience function for quick testing
def quick_style_consultation(
    image_url: str,
    occasion_type: str = "casual",
    style_personality: str = "classic",
    specific_concerns: Optional[str] = None,
    api_key: Optional[str] = None
) -> Dict[str, Any]:
    """
    Quick style consultation with minimal inputs and guaranteed JSON structure
    
    Args:
        image_url: URL of the outfit image
        occasion_type: Type of occasion (casual, work, formal, social)
        style_personality: User's style personality
        specific_concerns: Any specific concerns or questions
        api_key: OpenAI API key (optional if set in environment)
    
    Returns:
        Structured style consultation response
    """
    from .schemas import AIStylist, OccasionInfo, UserProfile
    
    # Create minimal AIStylist object
    stylist_input = AIStylist(
        url=image_url,
        occasion=OccasionInfo(type=occasion_type),
        user_profile=UserProfile(style_personality=style_personality),
        specific_concerns=specific_concerns
    )
    
    # Get consultation with structured output
    client = OpenAIStylistClient(api_key=api_key)
    return client.get_style_consultation_sync(stylist_input)