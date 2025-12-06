<template>
  <div class="Explore-container">
    <h1>✨ Explore Your Travel Options</h1>

    <!-- SEARCH & SORT -->
    <div class="search-sort">
      <input 
        type="text" 
        v-model="searchQuery" 
        placeholder="Search destinations, hotels, restaurants, attractions..." 
      />
      <select v-model="sortKey">
        <option disabled value="">Sort By</option>

        <!-- DESTINATIONS -->
        <option v-if="activeTab==='Destinations'" value="average_budget_asc">Budget ↑</option>
        <option v-if="activeTab==='Destinations'" value="average_budget_desc">Budget ↓</option>

        <!-- HOTELS -->
        <option v-if="activeTab==='Hotels'" value="price_per_night_asc">Price ↑</option>
        <option v-if="activeTab==='Hotels'" value="price_per_night_desc">Price ↓</option>
        <option v-if="activeTab==='Hotels'" value="rating_desc">Rating ↓</option>
        <option v-if="activeTab==='Hotels'" value="rating_asc">Rating ↑</option>

        <!-- RESTAURANTS -->
        <option v-if="activeTab==='Restaurants'" value="average_cost_asc">Cost ↑</option>
        <option v-if="activeTab==='Restaurants'" value="average_cost_desc">Cost ↓</option>
        <option v-if="activeTab==='Restaurants'" value="rating_desc">Rating ↓</option>
        <option v-if="activeTab==='Restaurants'" value="rating_asc">Rating ↑</option>

        <!-- ATTRACTIONS -->
        <option v-if="activeTab==='Attractions'" value="ticket_price_asc">Ticket ↑</option>
        <option v-if="activeTab==='Attractions'" value="ticket_price_desc">Ticket ↓</option>
      </select>
    </div>

    <!-- TABS -->
    <div class="tabs">
      <button 
        v-for="tab in tabs" 
        :key="tab" 
        :class="{ active: activeTab === tab }" 
        @click="activeTab = tab"
      >
        {{ tab }}
      </button>
    </div>

    <!-- DESTINATIONS -->
    <div v-if="activeTab === 'Destinations'" class="grid">
      <DestinationCard 
        v-for="dest in sortedDestinations" 
        :key="dest.id" 
        :item="dest"
        @add-item="addToCustomItinerary"
      />
    </div>

    <!-- HOTELS -->
    <div v-if="activeTab === 'Hotels'" class="grid">
      <HotelCard 
        v-for="hotel in sortedHotels" 
        :key="hotel.id" 
        :item="hotel"
        :destination-name="getDestinationName(hotel.destination_id)"
        @add-item="addToCustomItinerary"
      />
    </div>

    <!-- RESTAURANTS -->
    <div v-if="activeTab === 'Restaurants'" class="grid">
      <RestaurantCard 
        v-for="res in sortedRestaurants" 
        :key="res.id" 
        :item="res"
        :destination-name="getDestinationName(res.destination_id)"
        @add-item="addToCustomItinerary"
      />
    </div>

    <!-- ATTRACTIONS -->
    <div v-if="activeTab === 'Attractions'" class="grid">
      <AttractionCard 
        v-for="act in sortedAttractions" 
        :key="act.id" 
        :item="act"
        :destination-name="getDestinationName(act.destination_id)"
        @add-item="addToCustomItinerary"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from "vue";
import DestinationCard from "@/components/User/DestinationCard.vue";
import HotelCard from "@/components/User/HotelCard.vue";
import RestaurantCard from "@/components/User/RestaurantCard.vue";
import AttractionCard from "@/components/User/AttractionCard.vue";

// API call (replace with your actual function)
import { getAllForUserDashboard } from "@/api/api.js";

const tabs = ["Destinations", "Hotels", "Restaurants", "Attractions"];
const activeTab = ref("Destinations");
const searchQuery = ref("");
const sortKey = ref("");

const data = ref({
  destinations: [],
  hotels: [],
  restaurants: [],
  attractions: []
});

// Load data
const fetchData = async () => {
  const res = await getAllForUserDashboard();
  data.value = res.data;
};
onMounted(fetchData);

// ---------- Helpers ----------
const getDestination = (id) => data.value.destinations.find(d => d.id === id) || {};
const getDestinationName = (id) => getDestination(id).name || "Unknown";

// ---------- FILTERS ----------
const filteredDestinations = computed(() => 
  data.value.destinations.filter(d =>
    d.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
    d.country.toLowerCase().includes(searchQuery.value.toLowerCase())
  )
);

const filteredHotels = computed(() =>
  data.value.hotels.filter(h => {
    const dest = getDestination(h.destination_id);
    return (
      h.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      (h.address && h.address.toLowerCase().includes(searchQuery.value.toLowerCase())) ||
      (dest.name && dest.name.toLowerCase().includes(searchQuery.value.toLowerCase()))
    );
  })
);

const filteredRestaurants = computed(() =>
  data.value.restaurants.filter(r => {
    const dest = getDestination(r.destination_id);
    return (
      r.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      (r.cuisine_type && r.cuisine_type.toLowerCase().includes(searchQuery.value.toLowerCase())) ||
      (dest.name && dest.name.toLowerCase().includes(searchQuery.value.toLowerCase()))
    );
  })
);

const filteredAttractions = computed(() =>
  data.value.attractions.filter(a => {
    const dest = getDestination(a.destination_id);
    return (
      a.name.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      (a.category && a.category.toLowerCase().includes(searchQuery.value.toLowerCase())) ||
      (dest.name && dest.name.toLowerCase().includes(searchQuery.value.toLowerCase()))
    );
  })
);

// ---------- SORT ----------
const sortItems = (items, key) => {
  if (!key) return items;
  const safeVal = (item, field) => item[field] ?? 0;
  switch(key) {
    case "average_budget_asc": return [...items].sort((a,b)=>safeVal(a,'average_budget') - safeVal(b,'average_budget'));
    case "average_budget_desc": return [...items].sort((a,b)=>safeVal(b,'average_budget') - safeVal(a,'average_budget'));
    case "price_per_night_asc": return [...items].sort((a,b)=>safeVal(a,'price_per_night') - safeVal(b,'price_per_night'));
    case "price_per_night_desc": return [...items].sort((a,b)=>safeVal(b,'price_per_night') - safeVal(a,'price_per_night'));
    case "average_cost_asc": return [...items].sort((a,b)=>safeVal(a,'average_cost') - safeVal(b,'average_cost'));
    case "average_cost_desc": return [...items].sort((a,b)=>safeVal(b,'average_cost') - safeVal(a,'average_cost'));
    case "ticket_price_asc": return [...items].sort((a,b)=>safeVal(a,'ticket_price') - safeVal(b,'ticket_price'));
    case "ticket_price_desc": return [...items].sort((a,b)=>safeVal(b,'ticket_price') - safeVal(a,'ticket_price'));
    case "rating_asc": return [...items].sort((a,b)=>safeVal(a,'rating') - safeVal(b,'rating'));
    case "rating_desc": return [...items].sort((a,b)=>safeVal(b,'rating') - safeVal(a,'rating'));
    default: return items;
  }
};

const sortedDestinations = computed(() => sortItems(filteredDestinations.value, sortKey.value));
const sortedHotels = computed(() => sortItems(filteredHotels.value, sortKey.value));
const sortedRestaurants = computed(() => sortItems(filteredRestaurants.value, sortKey.value));
const sortedAttractions = computed(() => sortItems(filteredAttractions.value, sortKey.value));

// ---------- CUSTOM ITINERARY ----------
const customItems = ref(JSON.parse(localStorage.getItem("customItinerary") || "[]"));

const addToCustomItinerary = (item) => {
  const exists = customItems.value.find(i => i.id === item.id && i.item_type === item.item_type);
  if (exists) return alert("Item already added to itinerary");

  customItems.value.push({ ...item, day_number: 1 });
  localStorage.setItem("customItinerary", JSON.stringify(customItems.value));
  alert(`${item.name} added to itinerary`);
};
</script>

<style scoped>
.Explore-container { padding: 2rem; }
.search-sort { display: flex; gap: 12px; margin-bottom: 1rem; }
.search-sort input { flex: 1; padding: 0.7rem 1rem; border-radius: 8px; border: 1px solid #ccc; }
.search-sort select { padding: 0.7rem 1rem; border-radius: 8px; border: 1px solid #ccc; }
.tabs { display: flex; gap: 12px; margin-bottom: 1.5rem; }
button { padding: 0.7rem 1.4rem; border: none; border-radius: 8px; background: #eee; cursor: pointer; font-weight: 600; }
button.active { background-color: #42b883; color: white; }
.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 1.2rem; }
</style>
