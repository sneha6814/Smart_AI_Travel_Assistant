<template>
  <div class="profile-container">
    <h1>👤 My Profile</h1>

    <div v-if="user" class="profile-card">
      <p><b>Name:</b> {{ user.name }}</p>
      <p><b>Email:</b> {{ user.email }}</p>
      <p><b>Role:</b> {{ user.role }}</p>
      <p><b>Joined:</b> {{ formatDate(user.created_at) }}</p>
    </div>

    <h2>💾 Saved Itineraries</h2>

    <div v-if="itineraries.length">
      <div v-for="it in itineraries" :key="it.id" class="itin-card">
        <!-- Itinerary Header -->
        <h3 @click="toggleItinerary(it.id)" class="itin-header">
          {{ it.destination_name }} — {{ formatDate(it.start_date) }} to {{ formatDate(it.end_date) }}
          <span class="toggle-indicator">{{ openItineraries[it.id] ? "▲" : "▼" }}</span>
        </h3>

        <!-- Itinerary Items by Day -->
        <div v-show="openItineraries[it.id]">
          <div v-for="day in groupByDay(it.items)" :key="day[0].day_number" class="day-card">
            <h4 @click="toggleDay(it.id, day[0].day_number)" class="day-header">
              Day {{ day[0].day_number }}
              <span class="toggle-indicator">{{ openDays[it.id]?.[day[0].day_number] ? "▲" : "▼" }}</span>
            </h4>

            <ul v-show="openDays[it.id]?.[day[0].day_number]">
              <li v-for="item in day" :key="item.id" class="itin-item">
                <div class="item-info">
                  <span class="time">{{ item.time }}</span> -
                  <span class="type">[{{ item.item_type }}]</span>
                  <span class="notes">{{ item.notes }}</span>
                  <span v-if="item.travel_time_minutes" class="travel">
                    (Travel: {{ item.travel_time_minutes }} min)
                  </span>
                </div>

                <!-- Rating Stars -->
                <div class="rating">
                  <span 
                    v-for="star in 5" 
                    :key="star" 
                    :class="{'filled': star <= (item.rating || 0)}" 
                    @click="rateItem(it.id, item, star)">
                    ★
                  </span>
                  <span v-if="!item.rating">(Click to rate)</span>
                </div>
              </li>
            </ul>
          </div>
        </div>
      </div>
    </div>

    <div v-else class="no-itineraries">
      <p>No itineraries saved yet. Start planning your trip! 🌍</p>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from "vue";
import axios from "axios";

const RAILS_URL = "http://127.0.0.1:3000/api/v1";

const user = ref(null);
const itineraries = ref([]);
const openItineraries = reactive({});
const openDays = reactive({}); // Track open days within each itinerary

// Format ISO date
const formatDate = (dateStr) => new Date(dateStr).toLocaleDateString();

// Fetch profile & itineraries
onMounted(async () => {
  const stored = JSON.parse(localStorage.getItem("user"));
  if (stored) {
    const res = await axios.get(`${RAILS_URL}/users/${stored.id}/profile`);
    user.value = res.data.user;
    itineraries.value = res.data.itineraries;

    // Initialize all itineraries and days as collapsed
    itineraries.value.forEach(it => {
      openItineraries[it.id] = false;
      openDays[it.id] = {};
      it.items.forEach(item => (openDays[it.id][item.day_number] = false));
    });
  }
});

// Toggle itinerary collapse
const toggleItinerary = (id) => {
  openItineraries[id] = !openItineraries[id];
};

// Toggle day collapse
const toggleDay = (itineraryId, dayNumber) => {
  openDays[itineraryId][dayNumber] = !openDays[itineraryId][dayNumber];
};

// Group itinerary items by day
const groupByDay = (items) => {
  const groups = {};
  items.forEach(item => {
    if (!groups[item.day_number]) groups[item.day_number] = [];
    groups[item.day_number].push(item);
  });
  return Object.values(groups);
};

// Rate an itinerary item
const rateItem = async (itineraryId, item, rating) => {
  try {
    await axios.post(`${RAILS_URL}/user_interactions`, {
      user_interaction: {
        user_id: user.value.id,
        item_type: item.item_type,
        item_id: item.item_id,
        rating: rating
      }
    });
    item.rating = rating; // Update locally
  } catch (err) {
    console.error("Failed to save rating", err);
  }
};
</script>

<style scoped>
.profile-container {
  max-width: 900px;
  margin: auto;
  padding: 2rem;
  font-family: 'Segoe UI', sans-serif;
}

.profile-card {
  background: #f0f8ff;
  border-radius: 10px;
  padding: 1.5rem;
  margin-bottom: 2rem;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
}

h1, h2 {
  color: #333;
}

.itin-card {
  border: 1px solid #ddd;
  border-radius: 10px;
  padding: 1rem 1.5rem;
  margin-bottom: 1.5rem;
  background: #fff;
  box-shadow: 0 2px 6px rgba(0,0,0,0.05);
}

.itin-header {
  cursor: pointer;
  display: flex;
  justify-content: space-between;
  align-items: center;
  user-select: none;
  margin-bottom: 0.5rem;
  color: #42b883;
}

.day-card {
  margin-left: 1rem;
  border-left: 3px solid #42b883;
  padding-left: 1rem;
  margin-bottom: 0.5rem;
}

.day-header {
  cursor: pointer;
  font-weight: 600;
  margin-bottom: 0.3rem;
  display: flex;
  justify-content: space-between;
  user-select: none;
}

.itin-item {
  display: flex;
  flex-direction: column;
  margin-bottom: 0.5rem;
  padding-bottom: 0.5rem;
  border-bottom: 1px dashed #eee;
}

.item-info {
  font-size: 0.95rem;
  margin-bottom: 0.3rem;
}

.item-info .notes {
  font-weight: 500;
}

.item-info .travel {
  color: #888;
  font-size: 0.85rem;
}

.rating {
  cursor: pointer;
  font-size: 1.2rem;
  color: #ccc;
  display: flex;
  align-items: center;
}

.rating .filled {
  color: #f5a623;
}

.rating span {
  margin-right: 3px;
}

.toggle-indicator {
  font-size: 0.9rem;
}

.no-itineraries {
  text-align: center;
  font-size: 1rem;
  color: #666;
  margin-top: 2rem;
}
</style>
