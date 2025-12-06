from fastapi import FastAPI, Query, Body, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from typing import Optional, List
from pydantic import BaseModel
from itinerary import generate_itinerary
from recommendations import hybrid_recommend
from chatbot import generate_chatbot_reply

app = FastAPI(title="Smart AI Travel Assistant")

# ------------------- CORS -------------------
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ------------------- RECOMMENDATIONS -------------------
@app.get("/recommend/destinations")
def recommend_destinations(user_id: int, top_n: int = 10, budget: int = Query(None), country: str = Query(None)):
    filters = {"average_budget": budget, "country": country}
    return hybrid_recommend(user_id, "destinations", top_n, filters=filters)

@app.get("/recommend/hotels")
def recommend_hotels(user_id: int, top_n: int = 10, price_per_night: int = Query(None), location: str = Query(None)):
    filters = {"price_per_night": price_per_night, "country": location}
    return hybrid_recommend(user_id, "hotels", top_n, filters=filters)

@app.get("/recommend/restaurants")
def recommend_restaurants(user_id: int, top_n: int = 10, average_cost: int = Query(None), cuisine_type: str = Query(None), country: str = Query(None)):
    filters = {"average_cost": average_cost, "cuisine_type": cuisine_type, "country": country}
    return hybrid_recommend(user_id, "restaurants", top_n, filters=filters)

@app.get("/recommend/attractions")
def recommend_attractions(user_id: int, top_n: int = 10, ticket_price: int = Query(None), country: str = Query(None)):
    filters = {"ticket_price": ticket_price, "country": country}
    return hybrid_recommend(user_id, "attractions", top_n, filters=filters)

# ------------------- ITINERARY GENERATOR -------------------
class CustomItem(BaseModel):
    id: int
    name: str
    item_type: str
    destination_id: int
    latitude: float
    longitude: float
    duration_minutes: Optional[int] = 60
    day_number: Optional[int] = 1

class ItineraryRequest(BaseModel):
    destination_name: str
    country: Optional[str] = None
    start_date: str
    end_date: str
    user_id: int
    transport_mode: str = "driving"
    pref_categories: Optional[str] = None
    max_attractions_per_day: int = 5
    meals_per_day: int = 3
    custom_items: List[CustomItem] = []

@app.post("/generate_itinerary")
def generate_itinerary_post(req: ItineraryRequest = Body(...)):
    try:
        items = generate_itinerary(
            destination_name=req.destination_name,
            country=req.country,
            start_date=req.start_date,
            end_date=req.end_date,
            user_id=req.user_id,
            transport_mode=req.transport_mode,
            pref_categories=req.pref_categories,
            max_attractions_per_day=req.max_attractions_per_day,
            meals_per_day=req.meals_per_day,
            custom_items=[item.dict() for item in req.custom_items]
        )
        return {"itinerary_items": items}
    except ValueError as e:
        raise HTTPException(status_code=404, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ------------------- CHATBOT -------------------
@app.get("/chatbot")
async def chat(message: str, user_id: Optional[int] = None):
    return await generate_chatbot_reply(message, user_id)

# ------------------- ROOT -------------------
@app.get("/")
def root():
    return {"message": "Smart AI Travel Assistant ML Service running!"}

