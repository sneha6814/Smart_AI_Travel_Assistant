from datetime import datetime, timedelta, time
from math import radians, cos, sin, sqrt, atan2
import numpy as np
from database import fetch_table

# ---------------------------
# Haversine distance
# ---------------------------
def haversine_km(lat1, lon1, lat2, lon2):
    R = 6371.0
    dlat = radians(lat2 - lat1)
    dlon = radians(lon2 - lon1)
    a = sin(dlat/2)**2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlon/2)**2
    return R * (2 * atan2(sqrt(a), sqrt(1 - a)))

# ---------------------------
# Travel time (minutes)
# ---------------------------
def travel_minutes_between(a, b, mode="driving"):
    dist = haversine_km(a[0], a[1], b[0], b[1])
    speed = {"walking": 5, "transit": 30, "driving": 45}.get(mode, 40)
    t = int(dist / speed * 60 + 5)
    return min(max(t, 5), 240)

# ---------------------------
# Pick nearest restaurant
# ---------------------------
def pick_nearest_restaurant(current_loc, restaurants, used_restaurant_ids):
    available = [r for r in restaurants if int(r["id"]) not in used_restaurant_ids]
    if not available:
        available = restaurants
    return min(
        available,
        key=lambda r: haversine_km(current_loc[0], current_loc[1], r["latitude"], r["longitude"])
    )

# ---------------------------
# Main itinerary generator
# ---------------------------
def generate_itinerary(
    destination_name,
    country,
    start_date,
    end_date,
    user_id,
    transport_mode="driving",
    pref_categories=None,
    meals_per_day=3,
    custom_items=None,
    max_attractions_per_day=5
):
    start_dt = datetime.fromisoformat(start_date)
    end_dt = datetime.fromisoformat(end_date)
    total_days = (end_dt - start_dt).days + 1

    # Load tables
    destinations = fetch_table("destinations")
    hotels = fetch_table("hotels")
    restaurants = fetch_table("restaurants")
    attractions = fetch_table("attractions")

    # Find destination
    mask = destinations["name"].str.lower() == destination_name.lower()
    if country:
        mask &= destinations["country"].str.lower() == country.lower()
    if destinations[mask].empty:
        raise ValueError("Destination not found")
    dest = destinations[mask].iloc[0]

    dest_hotels = [h for h in hotels.to_dict("records") if h["destination_id"] == dest["id"]]
    dest_restaurants = [r for r in restaurants.to_dict("records") if r["destination_id"] == dest["id"]]
    dest_attractions = [a for a in attractions.to_dict("records") if a["destination_id"] == dest["id"]]

    # Filter valid coordinates
    dest_attractions = [a for a in dest_attractions if a.get("latitude") and a.get("longitude")]
    dest_restaurants = [r for r in dest_restaurants if r.get("latitude") and r.get("longitude")]
    dest_hotels = [h for h in dest_hotels if h.get("latitude") and h.get("longitude")]

    # Preference-based sorting
    preferences = [p.strip().lower() for p in (pref_categories or "").split(",") if p.strip()]
    if preferences:
        preferred = [a for a in dest_attractions if str(a.get("category", "")).lower() in preferences]
        dest_attractions = preferred + [a for a in dest_attractions if a not in preferred]

    # ---------------------------
    # Combine custom items + attractions
    # ---------------------------
    all_items = []
    used_restaurants = set()
    scheduled_attraction_ids = set()  # to prevent repeating attractions
    hotel_lat, hotel_lon = (dest_hotels[0]["latitude"], dest_hotels[0]["longitude"]) if dest_hotels else (0, 0)

    # Add custom items first
    for citem in custom_items or []:
        item_id = int(citem.get("id") or 0)
        all_items.append({
            "item_type": citem.get("item_type", "custom"),
            "item_id": item_id,
            "name": citem.get("name") or "Custom Item",
            "latitude": float(citem.get("latitude", hotel_lat)),
            "longitude": float(citem.get("longitude", hotel_lon)),
            "duration_minutes": int(citem.get("duration_minutes", 60))
        })
        if citem.get("item_type") == "attraction":
            scheduled_attraction_ids.add(item_id)

    # Add regular attractions if not already scheduled
    for attr in dest_attractions:
        attr_id = int(attr["id"])
        if attr_id not in scheduled_attraction_ids:
            all_items.append({
                "item_type": "attraction",
                "item_id": attr_id,
                "name": attr["name"],
                "latitude": float(attr["latitude"]),
                "longitude": float(attr["longitude"]),
                "duration_minutes": int(attr.get("duration_minutes", 60))
            })
            scheduled_attraction_ids.add(attr_id)

    # ---------------------------
    # Generate itinerary
    # ---------------------------
    itinerary_items = []
    day_start_hour = 8
    day_end_hour = 20
    meal_hours = [10, 13, 18]  # Breakfast, lunch, dinner

    remaining_items = all_items.copy()

    for day_offset in range(total_days):
        day_number = day_offset + 1
        current_day = start_dt + timedelta(days=day_offset)
        current_time = datetime.combine(current_day, time(day_start_hour, 0))

        # Overnight hotel
        if dest_hotels:
            hotel = min(dest_hotels, key=lambda h: haversine_km(
                h["latitude"], h["longitude"],
                remaining_items[0]["latitude"], remaining_items[0]["longitude"]
            )) if remaining_items else dest_hotels[0]
            itinerary_items.append({
                "day_number": day_number,
                "time": "Overnight Stay",
                "item_type": "hotel",
                "item_id": int(hotel["id"]),
                "notes": hotel["name"],
                "travel_time_minutes": 0,
                "latitude": float(hotel["latitude"]),
                "longitude": float(hotel["longitude"]),
                "destination_id": int(dest["id"])
            })
            current_loc = (hotel["latitude"], hotel["longitude"])
        else:
            current_loc = (0, 0)

        meal_index = 0
        day_end_time = datetime.combine(current_day, time(day_end_hour, 0))
        i = 0
        while i < len(remaining_items):
            item = remaining_items[i]
            travel_time = travel_minutes_between(current_loc, (item["latitude"], item["longitude"]), transport_mode)

            # Arrival time
            arrival_time = current_time
            finish_time = arrival_time + timedelta(minutes=item["duration_minutes"])

            # Stop day if past day_end_hour
            if finish_time > day_end_time:
                break

            # Insert meals (kept unchanged)
            while meal_index < len(meal_hours) and arrival_time.hour >= meal_hours[meal_index]:
                if dest_restaurants:
                    rest = pick_nearest_restaurant(current_loc, dest_restaurants, used_restaurants)
                    used_restaurants.add(rest["id"])
                    t_rest = travel_minutes_between(current_loc, (rest["latitude"], rest["longitude"]), transport_mode)
                    itinerary_items.append({
                        "day_number": day_number,
                        "time": current_time.strftime("%I:%M %p"),
                        "item_type": "restaurant",
                        "item_id": int(rest["id"]),
                        "notes": rest["name"],
                        "travel_time_minutes": int(t_rest),
                        "latitude": float(rest["latitude"]),
                        "longitude": float(rest["longitude"]),
                        "destination_id": int(dest["id"])
                    })
                    current_loc = (rest["latitude"], rest["longitude"])
                    current_time += timedelta(minutes=60)
                meal_index += 1

            # Schedule item (custom or attraction)
            itinerary_items.append({
                "day_number": day_number,
                "time": current_time.strftime("%I:%M %p"),
                "item_type": item["item_type"],
                "item_id": int(item["item_id"]),
                "notes": item["name"],
                "travel_time_minutes": int(travel_time),
                "latitude": float(item["latitude"]),
                "longitude": float(item["longitude"]),
                "destination_id": int(dest["id"])
            })

            current_time += timedelta(minutes=item["duration_minutes"])
            current_loc = (item["latitude"], item["longitude"])
            remaining_items.pop(i)

    # Convert numpy types to Python types
    for item in itinerary_items:
        for k, v in item.items():
            if isinstance(v, (np.integer, np.int64)):
                item[k] = int(v)
            elif isinstance(v, (np.floating, np.float64)):
                item[k] = float(v)

    return itinerary_items
