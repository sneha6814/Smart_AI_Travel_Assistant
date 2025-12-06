<template>
  <div class="recommendations-container">
    <h1>✨ Recommended for You</h1>

    <!-- Filters -->
    <div class="filters">
      <!-- Destinations -->
      <input v-if="activeTab==='Destinations'" v-model.number="filters.budget" placeholder="Budget" />
      <input v-if="activeTab==='Destinations'" v-model="filters.country" placeholder="Country" />

      <!-- Hotels -->
      <input v-if="activeTab==='Hotels'" v-model.number="filters.price_per_night" placeholder="Price per Night" />
      <input v-if="activeTab==='Hotels'" v-model="filters.location" placeholder="Location / Country" />

      <!-- Restaurants -->
      <input v-if="activeTab==='Restaurants'" v-model.number="filters.average_cost" placeholder="Average Cost" />
      <input v-if="activeTab==='Restaurants'" v-model="filters.cuisine_type" placeholder="Cuisine Type" />
      <input v-if="activeTab==='Restaurants'" v-model="filters.country" placeholder="Country" />

      <!-- Attractions -->
      <input v-if="activeTab==='Attractions'" v-model.number="filters.ticket_price" placeholder="Ticket Price" />
      <input v-if="activeTab==='Attractions'" v-model="filters.country" placeholder="Country" />

      <button @click="fetchRecommendations">Show {{ activeTab }}</button>
    </div>

    <!-- Tabs -->
    <div class="tabs">
      <button
        v-for="tab in tabs"
        :key="tab"
        :class="{ active: activeTab === tab }"
        @click="switchTab(tab)"
      >
        {{ tab }}
      </button>
    </div>

    <!-- Recommended Cards with Add to Itinerary -->
    <div v-if="activeTab==='Destinations'" class="grid">
      <DestinationCard 
        v-for="d in data.destinations" 
        :key="d.id" 
        :item="d" 
        @add-item="addToCustomItinerary"
      />
    </div>

    <div v-if="activeTab==='Hotels'" class="grid">
      <HotelCard 
        v-for="h in data.hotels" 
        :key="h.id" 
        :item="h"
        :destination-name="h.destination_name"  
        @add-item="addToCustomItinerary"
      />
    </div>

    <div v-if="activeTab==='Restaurants'" class="grid">
      <RestaurantCard 
        v-for="r in data.restaurants" 
        :key="r.id" 
        :item="r"
        :destination-name="r.destination_name"  
        @add-item="addToCustomItinerary"
      />
    </div>

    <div v-if="activeTab==='Attractions'" class="grid">
      <AttractionCard 
        v-for="a in data.attractions" 
        :key="a.id" 
        :item="a"
        :destination-name="a.destination_name"  
        @add-item="addToCustomItinerary"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from "vue";
import axios from "axios";

import DestinationCard from "@/components/User/DestinationCard.vue";
import HotelCard from "@/components/User/HotelCard.vue";
import RestaurantCard from "@/components/User/RestaurantCard.vue";
import AttractionCard from "@/components/User/AttractionCard.vue";

const tabs = ["Destinations", "Hotels", "Restaurants", "Attractions"];
const activeTab = ref("Destinations");

// Filters
const filters = ref({
  budget: null,
  country: "",
  price_per_night: null,
  location: "",
  average_cost: null,
  cuisine_type: "",
  ticket_price: null
});

// API data
const data = ref({
  destinations: [],
  hotels: [],
  restaurants: [],
  attractions: []
});

const BASE_URL = "http://127.0.0.1:8001/recommend";


// ---------- Fetch recommendations ----------
const fetchRecommendations = async () => {
  const user = JSON.parse(localStorage.getItem("user")) || { id: 1 };
  try {
    let url = "";
    let params = { user_id: user.id };

    switch (activeTab.value) {
      case "Destinations":
        url = `${BASE_URL}/destinations`;
        params.budget = filters.value.budget;
        params.country = filters.value.country;
        break;
      case "Hotels":
        url = `${BASE_URL}/hotels`;
        params.price_per_night = filters.value.price_per_night;
        params.location = filters.value.location;
        break;
      case "Restaurants":
        url = `${BASE_URL}/restaurants`;
        params.average_cost = filters.value.average_cost;
        params.cuisine_type = filters.value.cuisine_type;
        params.country = filters.value.country;
        break;
      case "Attractions":
        url = `${BASE_URL}/attractions`;
        params.ticket_price = filters.value.ticket_price;
        params.country = filters.value.country;
        break;
    }

    const res = await axios.get(url, { params });

    switch (activeTab.value) {
      case "Destinations": data.value.destinations = res.data; break;
      case "Hotels": data.value.hotels = res.data; break;
      case "Restaurants": data.value.restaurants = res.data; break;
      case "Attractions": data.value.attractions = res.data; break;
    }
  } catch (err) {
    console.error("Error fetching recommendations", err);
  }
};

// ---------- Switch tab ----------
const switchTab = (tab) => {
  activeTab.value = tab;

  // Reset filters and data
  filters.value = {
    budget: null,
    country: "",
    price_per_night: null,
    location: "",
    average_cost: null,
    cuisine_type: "",
    ticket_price: null
  };

  data.value = { destinations: [], hotels: [], restaurants: [], attractions: [] };
  fetchRecommendations();
};

// ---------- Custom Itinerary ----------
const customItems = ref(JSON.parse(localStorage.getItem("customItinerary") || "[]"));

const addToCustomItinerary = (item) => {
  const exists = customItems.value.find(i => i.id === item.id && i.item_type === item.item_type);
  if (exists) return alert("Item already added to itinerary");

  // Assign day_number as 1 for now (user can later reorder)
  customItems.value.push({ ...item, day_number: 1 });
  localStorage.setItem("customItinerary", JSON.stringify(customItems.value));
  alert(`${item.name} added to your itinerary`);
};

// Fetch initial data
onMounted(fetchRecommendations);
</script>

<style scoped>
.recommendations-container { padding: 2rem; }

.filters {
  display: flex; gap: 10px; margin-bottom: 1rem; flex-wrap: wrap;
}
.filters input { padding: 0.5rem 1rem; border-radius: 6px; border: 1px solid #ccc; }
.filters button { padding: 0.5rem 1.2rem; border-radius: 6px; border: none; background-color: #42b883; color: white; cursor: pointer; }

.tabs { display: flex; gap: 10px; margin-bottom: 1rem; }
.tabs button { padding: 0.5rem 1rem; border-radius: 6px; border: none; cursor: pointer; background: #eee; }
.tabs button.active { background-color: #42b883; color: white; }

.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); gap: 1rem; }
</style>
