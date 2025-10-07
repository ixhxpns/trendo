#!/usr/bin/env python3
"""
Multi-Model AI Stylist Test Runner - Enhanced Version
Runs all 5 datasets with all 10 images across multiple models with cost tracking
- Reduced to 5 workers to avoid rate limits
- Separate JSON files for each model
- Cost calculation per run
- Enhanced timing and latency measurement
"""

import sys
import os
import json
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime
from typing import Dict, List, Any
import time
import random
import argparse
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

sys.path.append(os.path.join(os.path.dirname(__file__), 'server_app'))

from server_app.core.helpers.schemas import AIStylist, OccasionInfo, WeatherInfo, UserProfile
from server_app.core.helpers.ai_stylist_client import OpenAIStylistClient
from server_app.core.config.ai_stylist_prompt import create_ai_stylist_prompt

# Model pricing (per 1M tokens) from OpenAI pricing table
MODEL_PRICING = {
    "gpt-5": {"input": 1.25, "cached_input": 0.125, "output": 10.00},
    "gpt-5-mini": {"input": 0.25, "cached_input": 0.025, "output": 2.00},
    "gpt-4.1": {"input": 2.00, "cached_input": 0.50, "output": 8.00},
    "gpt-4.1-mini": {"input": 0.40, "cached_input": 0.10, "output": 1.60},
    "o4-mini": {"input": 1.10, "cached_input": 0.275, "output": 4.40},
}

# Models to test
TEST_MODELS = [
    {"name": "gpt-5-mini", "display_name": "GPT-5-mini"},
    {"name": "gpt-5", "display_name": "GPT-5"},
    {"name": "gpt-4.1", "display_name": "GPT-4.1"},
    {"name": "gpt-4.1-mini", "display_name": "GPT-4.1-mini"},
    {"name": "o4-mini", "display_name": "o4-mini"},
]

# Test datasets (same as before)
TEST_DATASETS = [
   {
       "name": "Lunch Break",
       "id": "lunch_break",
       "image_url": "https://i.imgur.com/AB9bF3M.png",
       "data": {
           "occasion": {
               "type": "social",
               "specific_event": "Lunch date with friends during work break",
               "dress_code": None,
               "duration": "1 hour",
               "activities": None
           },
           "weather": {
               "temperature": 15,
               "feels_like": 13,
               "conditions": "partly cloudy",
               "humidity": 60,
               "wind_speed": 12,
           },
           "user_profile": {
               "style_personality": "minimalist",
               "favorite_colors": ["black", "white", "beige", "camel", "olive", "navy"],
               "avoid_colors": ["bright patterns", "neon colors"],
               "body_considerations": None,
               "lifestyle_needs": None,
               "cultural_considerations": None
           },
           "specific_concerns": None
       }
   },
   {
       "name": "Office Day",
       "id": "office_day",
       "image_url": "https://i.imgur.com/WGsZAXH.png",
       "data": {
           "occasion": {
               "type": "work",
               "specific_event": "Regular office day with meetings",
               "dress_code": None,
               "duration": "8 hours",
               "activities": None
           },
           "weather": {
               "temperature": 17,
               "feels_like": 16,
               "conditions": "overcast",
               "humidity": 55,
               "wind_speed": 10,
           },
           "user_profile": {
               "style_personality": "classic",
               "favorite_colors": ["black", "navy", "white", "cream", "camel", "burgundy"],
               "avoid_colors": ["overly bright colors", "loud patterns"],
               "body_considerations": None,
               "lifestyle_needs": None,
               "cultural_considerations": None
           },
           "specific_concerns": None
       }
   },
   {
       "name": "Summer Brunch",
       "id": "summer_brunch",
       "image_url": "https://i.imgur.com/epg1E3P.png",
       "data": {
           "occasion": {
               "type": "social",
               "specific_event": "Weekend brunch with friends",
               "dress_code": None,
               "duration": "3 hours",
               "activities": None
           },
           "weather": {
               "temperature": 26,
               "feels_like": 28,
               "conditions": "sunny",
               "humidity": 45,
               "wind_speed": 8,
           },
           "user_profile": {
               "style_personality": "romantic with contemporary edge",
               "favorite_colors": ["black", "white", "pastels", "earth tones"],
               "avoid_colors": ["neon colors", "overly bold prints"],
               "body_considerations": None,
               "lifestyle_needs": None,
               "cultural_considerations": None
           },
           "specific_concerns": None
       }
   },
   {
       "name": "Italian Summer",
       "id": "italian_summer",
       "image_url": "https://i.imgur.com/biG7uZP.png",
       "data": {
           "occasion": {
               "type": "casual",
               "specific_event": "Tourist day in Italian town",
               "dress_code": None,
               "duration": "All day",
               "activities": None
           },
           "weather": {
               "temperature": 32,
               "feels_like": 35,
               "conditions": "sunny and clear",
               "humidity": 65,
               "wind_speed": 5,
           },
           "user_profile": {
               "style_personality": "minimalist",
               "favorite_colors": ["black", "white", "navy", "beige", "olive"],
               "avoid_colors": ["loud prints", "overly bright colors"],
               "body_considerations": None,
               "lifestyle_needs": None,
               "cultural_considerations": None
           },
           "specific_concerns": None
       }
   },
   {
       "name": "Sister Walk",
       "id": "sister_walk",
       "image_url": "https://i.imgur.com/EPGfTYe.png",
       "data": {
           "occasion": {
               "type": "casual",
               "specific_event": "Afternoon walk with sister",
               "dress_code": None,
               "duration": "4 hours",
               "activities": None
           },
           "weather": {
               "temperature": 24,
               "feels_like": 26,
               "conditions": "sunny with occasional clouds",
               "humidity": 50,
               "wind_speed": 6,
           },
           "user_profile": {
               "style_personality": "romantic",
               "favorite_colors": ["pastels", "blue", "white", "coral", "pink"],
               "avoid_colors": ["black in summer", "dark browns", "neon colors"],
               "body_considerations": None,
               "lifestyle_needs": None,
               "cultural_considerations": None
           },
           "specific_concerns": None
       }
   },
   {
       "name": "Weekend Comfort",
       "id": "weekend_comfort",
       "image_url": "https://i.imgur.com/Iqlz0Mq.png",
       "data": {
           "occasion": {
               "type": "casual",
               "specific_event": "Relaxed weekend day",
               "dress_code": None,
               "duration": "All day",
               "activities": None
           },
           "weather": {
               "temperature": 18,
               "feels_like": 17,
               "conditions": "partly cloudy",
               "humidity": 52,
               "wind_speed": 11,
           },
           "user_profile": {
               "style_personality": "sporty with fashion-forward edge",
               "favorite_colors": ["black", "white", "neutral tones", "athletic brights"],
               "avoid_colors": ["overly feminine pastels", "formal colors like burgundy"],
               "body_considerations": None,
               "lifestyle_needs": None,
               "cultural_considerations": None
           },
           "specific_concerns": None
       }
   }
]


def calculate_cost(model: str, input_tokens: int, output_tokens: int, cached_tokens: int = 0) -> Dict[str, float]:
    """Calculate cost for a model run based on token usage"""
    
    if model not in MODEL_PRICING:
        return {"input_cost": 0.0, "cached_input_cost": 0.0, "output_cost": 0.0, "total_cost": 0.0}
    
    pricing = MODEL_PRICING[model]
    
    # Convert tokens to cost (pricing is per 1M tokens)
    input_cost = (input_tokens / 1_000_000) * pricing["input"]
    cached_input_cost = (cached_tokens / 1_000_000) * pricing["cached_input"]
    output_cost = (output_tokens / 1_000_000) * pricing["output"]
    total_cost = input_cost + cached_input_cost + output_cost
    
    return {
        "input_cost": round(input_cost, 6),
        "cached_input_cost": round(cached_input_cost, 6),
        "output_cost": round(output_cost, 6),
        "total_cost": round(total_cost, 6)
    }

def create_stylist_input(dataset: Dict) -> AIStylist:
    """Create AIStylist object from dataset and image URL"""
    
    data = dataset["data"]
    
    # Create occasion info
    occasion_data = data.get("occasion", {})
    occasion = OccasionInfo(
        type=occasion_data.get("type", "casual"),
        specific_event=occasion_data.get("specific_event"),
        dress_code=occasion_data.get("dress_code"),
        duration=occasion_data.get("duration"),
        activities=occasion_data.get("activities")
    )
    
    # Create weather info
    weather_data = data.get("weather")
    weather = None
    if weather_data:
        weather = WeatherInfo(
            temperature=weather_data.get("temperature"),
            feels_like=weather_data.get("feels_like"),
            conditions=weather_data.get("conditions"),
            humidity=weather_data.get("humidity"),
            wind_speed=weather_data.get("wind_speed")
        )
    
    # Create user profile
    profile_data = data.get("user_profile", {})
    user_profile = UserProfile(
        style_personality=profile_data.get("style_personality"),
        favorite_colors=profile_data.get("favorite_colors", []),
        avoid_colors=profile_data.get("avoid_colors", []),
        body_considerations=profile_data.get("body_considerations"),
        lifestyle_needs=profile_data.get("lifestyle_needs"),
        cultural_considerations=profile_data.get("cultural_considerations")
    )
    
    return AIStylist(
        url=dataset["image_url"],
        occasion=occasion,
        weather=weather,
        user_profile=user_profile,
        specific_concerns=data.get("specific_concerns")
    )

def run_single_consultation(dataset: Dict, model: str) -> Dict[str, Any]:
    """Run a single style consultation with timing and cost tracking"""
    
    run_id = f"{dataset['id']}_{model}"
    print(f"🔄 Running consultation: {run_id}")
    
    start_time = time.time()
    
    # Exponential backoff parameters
    max_retries = 5
    base_delay = 1.0
    
    for attempt in range(max_retries + 1):
        try:
            # Create stylist input
            stylist_input = create_stylist_input(dataset)
            
            # Generate prompt
            prompt = create_ai_stylist_prompt(stylist_input)
            
            # API call using V2 structure
            client = OpenAIStylistClient()
            result = client.get_style_consultation_v2_sync(stylist_input, model=model)
            
            end_time = time.time()
            total_duration = end_time - start_time
            
            # Get token usage from API response
            tokens_used = result.get("tokens_used", 0)
            input_tokens = result.get("input_tokens", 0)
            output_tokens = result.get("output_tokens", 0)
            reasoning_tokens = result.get("reasoning_tokens", 0)
            cached_tokens = result.get("cached_tokens", 0)
            
            # Calculate costs
            cost_info = calculate_cost(model, input_tokens, output_tokens, cached_tokens)
            
            # Structure the result for JSON storage
            run_result = {
                "run_id": run_id,
                "dataset_name": dataset["name"],
                "dataset_id": dataset["id"],
                "image_url": dataset["image_url"],
                "model_name": model,
                "timestamp": datetime.now().isoformat(),
                "success": result["success"],
                "total_duration_seconds": round(total_duration, 3),
                "retry_attempts": attempt,
                
                # Cost information
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "reasoning_tokens": reasoning_tokens,
                "cached_tokens": cached_tokens,
                "total_tokens": tokens_used,
                "input_cost": cost_info["input_cost"],
                "cached_input_cost": cost_info["cached_input_cost"],
                "output_cost": cost_info["output_cost"],
                "total_cost": cost_info["total_cost"],
                
                # Core required fields
                "model_name": model,
                "prompt_version": "v2",
                "stylist_input": stylist_input.model_dump(),
                "model_response": result.get("consultation"),
                
                # Additional information
                "raw_response": result.get("raw_response"),
                "error": result.get("error") if not result["success"] else None,
            }
            
            # Extract overall score if available
            if result["success"] and result.get("consultation"):
                try:
                    consultation = result["consultation"]
                    if isinstance(consultation, dict) and "quick_assessment" in consultation:
                        run_result["overall_score"] = consultation["quick_assessment"].get("overall_score")
                except:
                    pass
            
            retry_info = f" (retry {attempt})" if attempt > 0 else ""
            print(f"✅ Completed: {run_id}{retry_info} ({total_duration:.1f}s, ${cost_info['total_cost']:.6f})")
            return run_result
            
        except Exception as e:
            error_str = str(e)
            
            # Check if it's a 429 error and we haven't exhausted retries
            is_rate_limit_error = "429" in error_str or "rate limit" in error_str.lower() or "too many requests" in error_str.lower()
            
            if is_rate_limit_error and attempt < max_retries:
                # Calculate delay with exponential backoff and jitter
                delay = base_delay * (2 ** attempt) + random.uniform(0, 1)
                print(f"⏳ Rate limit hit for {run_id} (attempt {attempt + 1}/{max_retries + 1}). Retrying in {delay:.1f}s...")
                time.sleep(delay)
                continue
            else:
                # Either not a 429 error, or we've exhausted all retries
                end_time = time.time()
                total_duration = end_time - start_time
                
                if is_rate_limit_error:
                    print(f"❌ Failed: {run_id} - Rate limit exceeded after {max_retries} retries: {error_str}")
                else:
                    print(f"❌ Failed: {run_id} - {error_str}")
                
                return {
                    "run_id": run_id,
                    "dataset_name": dataset["name"],
                    "dataset_id": dataset["id"],
                    "image_url": dataset["image_url"],
                    "model_name": model,
                    "timestamp": datetime.now().isoformat(),
                    "success": False,
                    "total_duration_seconds": round(total_duration, 3),
                    "retry_attempts": attempt,
                    "input_tokens": 0,
                    "output_tokens": 0,
                    "reasoning_tokens": 0,
                    "cached_tokens": 0,
                    "total_tokens": 0,
                    "input_cost": 0.0,
                    "cached_input_cost": 0.0,
                    "output_cost": 0.0,
                    "total_cost": 0.0,
                    "prompt_version": "v2",
                    "stylist_input": None,
                    "model_response": None,
                    "raw_response": None,
                    "error": error_str,
                }

def run_tests_for_model(model: str, max_workers: int = 5) -> List[Dict[str, Any]]:
    """Run all datasets for a specific model with rate limit protection and incremental saving"""
    
    print(f"\n🤖 Testing Model: {model}")
    print(f"📊 Total datasets: {len(TEST_DATASETS)}")
    print(f"🔧 Parallel workers: {max_workers}")
    print("=" * 60)
    
    # Create incremental save file
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    incremental_file = f"ai_stylist_results_{model.replace('-', '_')}_{timestamp}.json"
    
    # Initialize file with empty results array
    incremental_data = {"results": []}
    with open(incremental_file, 'w') as f:
        json.dump(incremental_data, f, indent=2)
    
    results = []
    completed = 0
    
    # Run tests in parallel with reduced workers to avoid rate limits
    with ThreadPoolExecutor(max_workers=max_workers) as executor:
        # Submit all tasks
        future_to_dataset = {
            executor.submit(run_single_consultation, dataset, model): 
            dataset["id"]
            for dataset in TEST_DATASETS
        }
        
        # Process completed tasks
        for future in as_completed(future_to_dataset):
            dataset_id = future_to_dataset[future]
            try:
                result = future.result()
                results.append(result)
                completed += 1
                
                # Save incrementally after each result
                incremental_data["results"] = results
                with open(incremental_file, 'w') as f:
                    json.dump(incremental_data, f, indent=2)
                
                # Progress update
                progress = (completed / len(TEST_DATASETS)) * 100
                success_rate = len([r for r in results if r["success"]]) / completed * 100
                print(f"📈 Progress: {completed}/{len(TEST_DATASETS)} ({progress:.1f}%) - Success: {success_rate:.1f}%")
                
                # Add small delay between requests to be respectful to rate limits
                time.sleep(0.5)
                
            except Exception as e:
                print(f"❌ Task failed for {dataset_id}: {str(e)}")
    
    print(f"💾 Incremental results saved to: {incremental_file}")
    return results

def save_model_results(model: str, results: List[Dict[str, Any]], display_name: str) -> str:
    """Save results for a specific model to a separate JSON file"""
    
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    filename = f"ai_stylist_results_{model.replace('-', '_')}_{timestamp}.json"
    
    # Calculate aggregated metrics
    successful = [r for r in results if r["success"]]
    failed = [r for r in results if not r["success"]]
    
    total_cost = sum([r["total_cost"] for r in results])
    avg_latency = sum([r["total_duration_seconds"] for r in successful]) / len(successful) if successful else 0
    avg_tokens = sum([r["total_tokens"] for r in successful]) / len(successful) if successful else 0
    
    # Create final output structure
    output_data = {
        "model_info": {
            "model_name": model,
            "display_name": display_name,
            "pricing_per_1m_tokens": MODEL_PRICING.get(model, {"input": 0, "cached_input": 0, "output": 0})
        },
        "test_metadata": {
            "test_run_timestamp": datetime.now().isoformat(),
            "total_runs": len(results),
            "successful_runs": len(successful),
            "failed_runs": len(failed),
            "success_rate_percent": (len(successful) / len(results)) * 100 if results else 0,
            "total_datasets": len(TEST_DATASETS),
            "max_workers_used": 5
        },
        "performance_metrics": {
            "total_cost_usd": round(total_cost, 4),
            "average_cost_per_run_usd": round(total_cost / len(results), 6) if results else 0,
            "average_api_latency_seconds": round(avg_latency, 2),
            "average_tokens_per_run": round(avg_tokens, 0),
            "total_tokens_used": sum([r["total_tokens"] for r in results]),
            "total_test_duration_seconds": sum([r["total_duration_seconds"] for r in results])
        },
        "datasets_info": [
            {
                "name": dataset["name"],
                "id": dataset["id"],
                "occasion_type": dataset["data"]["occasion"]["type"],
                "image_url": dataset["image_url"]
            }
            for dataset in TEST_DATASETS
        ],
        "results": results
    }
    
    # Save to file
    with open(filename, 'w', encoding='utf-8') as f:
        json.dump(output_data, f, indent=2, ensure_ascii=False)
    
    file_size_mb = os.path.getsize(filename) / 1024 / 1024
    print(f"💾 Results saved to: {filename}")
    print(f"📊 File size: {file_size_mb:.1f} MB")
    print(f"💰 Total cost for {model}: ${total_cost:.4f}")
    
    return filename

def print_model_summary(model: str, results: List[Dict[str, Any]], display_name: str):
    """Print summary for a specific model"""
    
    successful = [r for r in results if r["success"]]
    failed = [r for r in results if not r["success"]]
    
    print(f"\n🎯 SUMMARY FOR {display_name} ({model})")
    print("=" * 50)
    print(f"✅ Successful runs: {len(successful)}/{len(results)} ({len(successful)/len(results)*100:.1f}%)")
    print(f"❌ Failed runs: {len(failed)}/{len(results)} ({len(failed)/len(results)*100:.1f}%)")
    
    if successful:
        avg_duration = sum([r["total_duration_seconds"] for r in successful]) / len(successful)
        avg_latency = avg_duration  # Same as total duration for simplicity
        avg_tokens = sum([r["total_tokens"] for r in successful]) / len(successful)
        total_cost = sum([r["total_cost"] for r in successful])
        avg_cost = total_cost / len(successful)
        
        print(f"⏱️  Average total duration: {avg_duration:.1f}s")
        print(f"🚀 Average API latency: {avg_latency:.1f}s") 
        print(f"🎯 Average tokens per run: {avg_tokens:.0f}")
        print(f"💰 Total cost: ${total_cost:.4f}")
        print(f"💸 Average cost per run: ${avg_cost:.6f}")
        
        # Overall scores
        scores = [r["overall_score"] for r in successful if r["overall_score"] is not None]
        if scores:
            avg_score = sum(scores) / len(scores)
            print(f"⭐ Average overall score: {avg_score:.1f}/10")

def main():
    """Main function to run multi-model comprehensive tests"""
    
    print("🧪 MULTI-MODEL AI STYLIST COMPREHENSIVE TEST SUITE")
    print("=" * 70)
    print(f"🎯 Models to test: {len(TEST_MODELS)}")
    for model_info in TEST_MODELS:
        pricing = MODEL_PRICING.get(model_info["name"], {"input": 0, "cached_input": 0, "output": 0})
        print(f"   • {model_info['display_name']} (${pricing['input']:.2f}/${pricing['cached_input']:.3f}/${pricing['output']:.2f} per 1M tokens)")
    print(f"🔧 Max workers per model: 5 (reduced to avoid rate limits)")
    print(f"📊 Total tests: {len(TEST_MODELS)} models × {len(TEST_DATASETS)} datasets = {len(TEST_MODELS) * len(TEST_DATASETS)} tests")
    
    # Check API key
    if not os.getenv("OPENAI_KEY"):
        print("❌ OPENAI_KEY environment variable not found!")
        print("Please set your OpenAI API key:")
        print("export OPENAI_KEY='your-api-key-here'")
        return
    
    all_results = {}
    generated_files = []
    
    # Run tests for each model
    for i, model_info in enumerate(TEST_MODELS, 1):
        model_name = model_info["name"]
        display_name = model_info["display_name"]
        
        print(f"\n🚀 Starting tests for model {i}/{len(TEST_MODELS)}: {display_name}")
        
        try:
            # Run tests for this model
            results = run_tests_for_model(model_name, max_workers=5)
            all_results[model_name] = results
            
            # Save results to separate file
            filename = save_model_results(model_name, results, display_name)
            generated_files.append(filename)
            
            # Print summary
            print_model_summary(model_name, results, display_name)
            
            # Add delay between models to be respectful to rate limits
            if i < len(TEST_MODELS):
                print(f"\n⏳ Waiting 30 seconds before next model to respect rate limits...")
                time.sleep(30)
                
        except KeyboardInterrupt:
            print(f"\n⚠️  Tests interrupted by user during {display_name} testing")
            break
        except Exception as e:
            print(f"\n❌ Testing failed for {display_name}: {str(e)}")
            continue
    
    # Final summary
    print(f"\n🎊 MULTI-MODEL TESTING COMPLETED!")
    print("=" * 50)
    print(f"📁 Generated files:")
    for filename in generated_files:
        print(f"   • {filename}")
    
    print(f"\n💡 Next steps:")
    print("   • Review individual model JSON files for detailed results")
    print("   • Compare performance and costs across models")
    print("   • Use data to create visualization dashboards")
    print("   • Analyze which models work best for different scenarios")
    
    # Calculate total costs
    total_cost_all_models = 0
    for model_name, results in all_results.items():
        model_cost = sum([r["total_cost"] for r in results])
        total_cost_all_models += model_cost
        print(f"   • {model_name}: ${model_cost:.4f}")
    
    print(f"\n💰 Total cost across all models: ${total_cost_all_models:.4f}")

def run_quick_test():
    """Run a quick test with the first dataset on GPT-5 for prompt testing"""
    
    print("🧪 QUICK TEST MODE - First Dataset on GPT-5")
    print("=" * 50)
    
    # Check API key
    if not os.getenv("OPENAI_KEY"):
        print("❌ OPENAI_KEY environment variable not found!")
        print("Please set your OpenAI API key:")
        print("export OPENAI_KEY='your-api-key-here'")
        return
    
    # Use first dataset and GPT-5
    dataset = TEST_DATASETS[2]
    model = "gpt-5-mini"
    
    print(f"📊 Testing dataset: {dataset['name']}")
    print(f"🤖 Using model: {model}")
    print(f"🔗 Image URL: {dataset['image_url']}")
    print("-" * 50)
    
    # Run the test
    result = run_single_consultation(dataset, model)
    
    # Print results
    print("\n🎯 QUICK TEST RESULTS")
    print("=" * 30)
    print(f"✅ Success: {result['success']}")
    print(f"⏱️  Duration: {result['total_duration_seconds']:.1f}s")
    print(f"🎯 Total tokens: {result['total_tokens']}")
    print(f"💰 Cost: ${result['total_cost']:.6f}")
    
    if result["success"]:
        print(f"📝 Response available in result data")
        if result.get("overall_score"):
            print(f"⭐ Overall score: {result['overall_score']}/10")
    else:
        print(f"❌ Error: {result.get('error', 'Unknown error')}")
    
    # Save quick test result
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    filename = f"quick_test_result_{timestamp}.json"
    
    with open(filename, 'w', encoding='utf-8') as f:
        json.dump(result, f, indent=2, ensure_ascii=False)
    
    print(f"\n💾 Result saved to: {filename}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="AI Stylist Test Runner")
    parser.add_argument("--test", action="store_true", help="Run quick test with first dataset on GPT-5")
    
    args = parser.parse_args()
    
    if args.test:
        run_quick_test()
    else:
        main()