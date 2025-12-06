import uuid
import logging
from typing import Dict, Any, Optional, List
from datetime import datetime, timedelta
import re

from transformers import AutoTokenizer, AutoModelForSeq2SeqLM
from recommendations import hybrid_recommend
from itinerary import generate_itinerary
from database import fetch_table

logger = logging.getLogger(__name__)

MODEL_NAME = "google/flan-t5-base"
tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = AutoModelForSeq2SeqLM.from_pretrained(MODEL_NAME)

user_sessions: Dict[int, Dict[str, Any]] = {}

# -------------------- INTENT DETECTION --------------------
def detect_intent(text: str) -> str:
    text_lower = text.lower()
    if any(g in text_lower for g in ["hello", "hi", "hey"]):
        return "greeting"
    if "plan" in text_lower and ("day" in text_lower or "trip" in text_lower):
        return "create_itinerary"
    if "hotel" in text_lower:
        return "search_hotels"
    if any(w in text_lower for w in ["restaurant", "food", "eat"]):
        return "recommendations"
    if any(w in text_lower for w in ["attraction", "place", "sightseeing"]):
        return "recommendations"

    # Model fallback
    try:
        prompt = f"""
        Classify the message into EXACTLY one of:
        - greeting
        - create_itinerary
        - recommendations
        - search_hotels
        - general_query

        User message: "{text}"
        """
        inputs = tokenizer(prompt, return_tensors="pt")
        output = model.generate(**inputs, max_new_tokens=20)
        intent = tokenizer.decode(output[0], skip_special_tokens=True)
        return intent.strip().lower()
    except:
        return "general_query"

# -------------------- ENTITY EXTRACTION --------------------
def extract_entities(text: str) -> Dict[str, Any]:
    entities = {}
    # Days
    match = re.search(r"(\d+)\s*day", text, re.IGNORECASE)
    if match:
        entities["days"] = int(match.group(1))
    # Destination
    match = re.search(r"(?:to|for)\s+([A-Z][a-zA-Z\s]+)", text, re.IGNORECASE)
    if match:
        entities["destination"] = match.group(1).strip().title()
    # Budget / Price
    match = re.search(r"(?:under|less than|below)\s*\$?(\d+)", text, re.IGNORECASE)
    if match:
        entities["budget"] = int(match.group(1))
    # Cuisine type
    cuisines = ["italian", "chinese", "indian", "french", "japanese", "korean", "greek", "desserts", "healthy"]
    for c in cuisines:
        if c in text.lower():
            entities["cuisine"] = c
            break
    # Category preferences
    categories = ["museum", "park", "beach", "historical", "adventure"]
    for cat in categories:
        if cat in text.lower():
            entities.setdefault("preferences", []).append(cat)
    # Best time / season
    match = re.search(r"best time (?:to visit|for)\s+([A-Za-z\s]+)", text, re.IGNORECASE)
    if match:
        entities["best_time"] = match.group(1).strip()
    return entities

# -------------------- CATEGORY DETECTION --------------------
def detect_category_from_text(text: str, extracted: Dict[str, Any]) -> str:
    t = text.lower()
    if "hotel" in t:
        return "hotels"
    if any(w in t for w in ["restaurant", "food", "eat"]):
        return "restaurants"
    if any(w in t for w in ["attraction", "attractions", "place", "places", "sightseeing"]):
        return "attractions"
    return "destinations"

# -------------------- FORMAT RECOMMENDATIONS --------------------
def _format_recommendations(rec_output: List[Dict[str, Any]], category: str) -> str:
    lines = []
    for r in rec_output:
        if category == "hotels":
            lines.append(f"- {r.get('name')} | {r.get('hotel_type', 'None')} | ${r.get('price_per_night')}/night")
        elif category == "restaurants":
            lines.append(f"- {r.get('name')} | Cuisine: {r.get('cuisine_type')} | Cost: {r.get('average_cost')}")
        elif category == "attractions":
            lines.append(f"- {r.get('name')} | Type: {r.get('category')} | Entry: {r.get('ticket_price')} | Best Time: {r.get('best_time','N/A')}")
        else:
            lines.append(f"- {r.get('name')} | Country: {r.get('country')} | Avg Budget: {r.get('average_budget')}")
    return "Here are some options:\n" + "\n".join(lines[:5])

# -------------------- MAIN BOT FUNCTION --------------------
async def generate_chatbot_reply(message: str, user_id: Optional[int] = None) -> Dict[str, Any]:
    user_id = user_id or 0

    try:
        # Detect intent
        intent = detect_intent(message)
        # Extract entities
        extracted = extract_entities(message)

        # Merge with previous session entities
        user_sessions.setdefault(user_id, {})
        prev = user_sessions[user_id].get("last_entities", {})
        merged = {**prev, **{k: v for k, v in extracted.items() if v not in [None, "", []]}}
        user_sessions[user_id]["last_entities"] = merged
        entities = merged

        # -------------------- ITINERARY --------------------
        if intent == "create_itinerary":
            if entities.get("destination") and entities.get("days"):
                itinerary = generate_itinerary(
                    destination_name=entities["destination"],
                    country=None,  # Optional
                    start_date=datetime.now().strftime("%Y-%m-%d"),
                    end_date=(datetime.now() + timedelta(days=entities["days"] - 1)).strftime("%Y-%m-%d"),
                    user_id=user_id,
                    transport_mode="driving",
                    pref_categories=",".join(entities.get("preferences", [])),
                    max_attractions_per_day=5,
                    meals_per_day=3
                )
                preview = "\n".join(
                    f"- Day {i['day_number']}: {i['item_type']} - {i['notes']} @ {i['time']}"
                    for i in itinerary[:10]
                )
                return {
                    "reply_id": str(uuid.uuid4()),
                    "text": f"Here is your {entities['days']}-day itinerary for {entities['destination']}:\n{preview}",
                    "intent": intent,
                    "entities": entities,
                    "meta": {"confidence": 0.95}
                }

        # -------------------- RECOMMENDATIONS --------------------
        if intent in ["search_hotels", "recommendations"]:
            category = detect_category_from_text(message, entities)
            filters = {}

            # Map destination_id for hotels, restaurants, attractions
            if entities.get("destination"):
                dest_table = fetch_table("destinations")
                dest_row = dest_table[dest_table['name'].str.lower() == entities["destination"].lower()]
                if not dest_row.empty:
                    dest_id = dest_row.iloc[0]["id"]
                    filters["destination_id"] = dest_id

            # Budget or price filters
            if entities.get("budget"):
                if category in ["destinations"]:
                    filters["average_budget"] = entities["budget"]
                elif category in ["hotels"]:
                    filters["price_per_night"] = entities["budget"]
                elif category in ["restaurants"]:
                    filters["average_cost"] = entities["budget"]
                elif category in ["attractions"]:
                    filters["ticket_price"] = entities["budget"]

            # Cuisine filter
            if entities.get("cuisine") and category == "restaurants":
                filters["cuisine_type"] = entities["cuisine"]

            # Preferences / category filter
            if entities.get("preferences") and category == "attractions":
                filters["category"] = ",".join(entities["preferences"])

            rec = hybrid_recommend(
                user_id=user_id,
                table_name=category,
                top_n=5,
                filters=filters
            )

            preview = _format_recommendations(rec, category)
            return {
                "reply_id": str(uuid.uuid4()),
                "text": preview,
                "intent": intent,
                "entities": entities,
                "meta": {"confidence": 0.95}
            }

        # -------------------- GREETING --------------------
        if intent == "greeting":
            return {
                "reply_id": str(uuid.uuid4()),
                "text": "Hello! 👋 I'm your Smart AI Travel Assistant. How can I help you today?",
                "intent": intent,
                "entities": entities,
                "meta": {"confidence": 0.95}
            }

        # -------------------- FALLBACK --------------------
        return {
            "reply_id": str(uuid.uuid4()),
            "text": "I can help with travel planning, recommendations, and itineraries.\n"
                    "Try:\n• 'Plan a 4-day trip to Tokyo'\n• 'Recommend restaurants in Rome'\n• "
                    "'Find me a cheap hotel in Dubai'\n• 'Show attractions in Paris'",
            "intent": intent,
            "entities": entities,
            "meta": {"confidence": 0.95}
        }

    except Exception as e:
        logger.exception(e)
        return {
            "reply_id": str(uuid.uuid4()),
            "text": "Sorry — something went wrong. Please try again.",
            "intent": "error",
            "entities": {},
            "meta": {"error": str(e)}
        }
