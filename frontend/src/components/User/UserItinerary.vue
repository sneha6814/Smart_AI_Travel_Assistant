<template>
  <div class="itinerary-container">
    <h1>🗺️ AI-Powered Itinerary Generator</h1>

    <!-- INPUT FORM -->
    <div class="inputs">
      <!-- Destination with autocomplete -->
      <div class="field" style="position: relative;">
        <label>Destination <span style="color:red;">*</span></label>
        <input
          type="text"
          v-model="destination_name"
          placeholder="Type or select a destination"
          @input="filterDestinations"
          @focus="showSuggestions = true"
          @blur="hideSuggestions"
          autocomplete="off"
        />
        <ul v-if="showSuggestions && filteredDestinations.length" class="suggestions">
          <li
            v-for="d in filteredDestinations"
            :key="d.id"
            @mousedown.prevent="selectDestination(d.name)"
          >
            {{ d.name }} ({{ d.country }})
          </li>
        </ul>
      </div>

      <!-- Country -->
      <div class="field">
        <label>Country</label>
        <input type="text" v-model="country" placeholder="Country" />
      </div>

      <!-- Dates -->
      <div class="field">
        <label>Start Date <span style="color:red;">*</span></label>
        <input type="date" v-model="start_date" />
      </div>
      <div class="field">
        <label>End Date <span style="color:red;">*</span></label>
        <input type="date" v-model="end_date" />
      </div>

      <!-- Travel Mode -->
      <div class="field">
        <label>Travel Mode</label>
        <select v-model="travel_mode">
          <option value="driving">Driving</option>
          <option value="walking">Walking</option>
          <option value="transit">Public Transit</option>
        </select>
      </div>

      <!-- Preferences -->
      <div class="field">
        <label>User Preference</label>
        <select v-model="preference">
          <option value="">None</option>
          <option value="nature">🌲 Nature</option>
          <option value="adventure">⛰ Adventure</option>
          <option value="historic">🏛 Historic</option>
          <option value="family_kids">👨‍👩‍👧 Family / Kids</option>
          <option value="nightlife">🎉 Nightlife</option>
          <option value="spiritual">🛕 Spiritual</option>
          <option value="relaxation">😌 Relaxation</option>
        </select>
      </div>

      <button @click="fetchItinerary">Generate Itinerary</button>
      <button @click="saveItinerary" v-if="itinerary_items.length || customItems.length">💾 Save Itinerary</button>
    </div>

    <!-- ---------------- Custom Items ---------------- -->
    <div v-if="customItems.length" class="custom-itinerary">
      <h2>📝 Custom Itinerary Items</h2>
      <div class="grid">
        <div v-for="(item, index) in customItems" :key="index" class="card">
          <h3>{{ item.name }}</h3>
          <p>Type: {{ item.item_type }}</p>
          <p>Destination: {{ getDestinationName(item.destination_id) }}</p>
          <p>Duration: {{ item.duration_minutes || 60 }} mins</p>
          <label>Day: 
            <select v-model="item.day_number">
              <option v-for="d in totalDays" :key="d" :value="d">Day {{ d }}</option>
            </select>
          </label>
          <button @click="removeItem(index)">❌ Remove</button>
        </div>
      </div>
    </div>

    <!-- ---------------- Generated Itinerary ---------------- -->
    <div v-if="itinerary_items.length">
      <div v-for="(day, index) in groupedByDay" :key="index" class="day-card">
        <h2>Day {{ index + 1 }}</h2>
        <ul>
          <li v-for="item in day" :key="item.time + item.item_id">
            <strong>{{ item.time }} — </strong>
            [{{ item.item_type }}] {{ item.notes }}
            <span v-if="item.travel_time_minutes"> (Travel: {{ item.travel_time_minutes }} min)</span>
          </li>
        </ul>
      </div>
    </div>

    <!-- ---------------- Saved Itineraries ---------------- -->
    <div v-if="savedItineraries.length" class="saved-section">
      <h2>💾 Your Saved Itineraries</h2>
      <div v-for="it in savedItineraries" :key="it.id" class="day-card">
        <h3>{{ it.destination_name }} ({{ it.start_date }} - {{ it.end_date }})</h3>
        <ul>
          <li v-for="item in it.details" :key="item.id">
            [{{ item.item_type }}] {{ item.notes }}
            <span v-if="item.travel_time_minutes"> (Travel: {{ item.travel_time_minutes }} min)</span>
          </li>
        </ul>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from "vue";
import { useRouter } from "vue-router";
import axios from "axios";

const BASE_URL = "http://127.0.0.1:8001";
const RAILS_URL = "http://127.0.0.1:3000/api/v1";
const router = useRouter();

const loggedInUserId = ref(null);
const currentUser = ref(null);
const customItems = ref([]); // User-added items
const totalDays = ref(1); // For assigning days

onMounted(() => {
  const userData = localStorage.getItem("user");
  if (!userData) {
    alert("Please login first");
    router.push("/login");
    return;
  }
  currentUser.value = JSON.parse(userData);
  loggedInUserId.value = currentUser.value.id;

  fetchDestinations();
  fetchSavedItineraries();

  const savedCustom = localStorage.getItem("customItinerary");
  if (savedCustom) customItems.value = JSON.parse(savedCustom);
});

// ---------------- State ----------------
const destinations = ref([]);
const filteredDestinations = ref([]);
const destination_name = ref("");
const showSuggestions = ref(false);
const country = ref("");
const start_date = ref("");
const end_date = ref("");
const travel_mode = ref("driving");
const preference = ref("");
const itinerary_items = ref([]);
const savedItineraries = ref([]);

// ---------------- Fetch Destinations ----------------
const fetchDestinations = async () => {
  try {
    const res = await axios.get(`${BASE_URL}/recommend/destinations`, {
      params: { user_id: loggedInUserId.value },
    });
    destinations.value = res.data;
  } catch {
    console.error("Failed to load destinations");
  }
};

// ---------------- Autocomplete ----------------
const filterDestinations = () => {
  const term = destination_name.value.toLowerCase();
  filteredDestinations.value = destinations.value
    .filter((d) => d.name.toLowerCase().includes(term))
    .slice(0, 10);
};
const selectDestination = (name) => {
  destination_name.value = name;
  showSuggestions.value = false;
};
const hideSuggestions = () => setTimeout(() => (showSuggestions.value = false), 100);

// ---------------- Generate Itinerary ----------------
const fetchItinerary = async () => {
  if (!destination_name.value || !start_date.value || !end_date.value) {
    return alert("Please fill all required fields");
  }

  try {
    const res = await axios.get(`${BASE_URL}/itinerary`, {
      params: {
        user_id: loggedInUserId.value,
        destination_name: destination_name.value,
        country: country.value || null,
        start_date: start_date.value,
        end_date: end_date.value,
        transport_mode: travel_mode.value,
        pref_categories: preference.value,
      },
    });

    itinerary_items.value = res.data.itinerary_items || [];
    const days = (new Date(end_date.value) - new Date(start_date.value)) / (1000*60*60*24) + 1;
    totalDays.value = days;
  } catch (err) {
    console.error(err);
    alert("Error generating itinerary");
  }
};

// ---------------- Group by Day ----------------
const groupedByDay = computed(() => {
  const allItems = [...itinerary_items.value, ...customItems.value];
  const groups = {};
  allItems.forEach((item) => {
    if (!groups[item.day_number]) groups[item.day_number] = [];
    groups[item.day_number].push(item);
  });
  return Object.values(groups);
});

// ---------------- Save Itinerary ----------------
const saveItinerary = async () => {
  if (!itinerary_items.value.length && !customItems.value.length)
    return alert("Generate an itinerary or add items first");

  const dest = destinations.value.find(
    (d) => d.name.toLowerCase() === destination_name.value.toLowerCase()
  );

  if (!dest) return alert("Destination not found");

  const combinedItems = [
    ...itinerary_items.value.map((item) => ({
      day_number: item.day_number,
      time: item.time,
      item_type: item.item_type,
      item_id: item.item_id,
      notes: item.notes,
      travel_time_minutes: item.travel_time_minutes,
    })),
    ...customItems.value.map((item) => ({
      day_number: item.day_number,
      time: item.time || "Custom",
      item_type: item.item_type,
      item_id: item.id,
      notes: item.name,
      travel_time_minutes: 0,
    })),
  ];

  try {
    await axios.post(`${RAILS_URL}/itineraries`, {
      itinerary: {
        user_id: loggedInUserId.value,
        destination_id: dest.id,
        start_date: start_date.value,
        end_date: end_date.value,
        total_budget: 0,
        itinerary_items_attributes: combinedItems,
      },
    });

    alert("Itinerary saved successfully!");
    localStorage.removeItem("customItinerary");
    customItems.value = [];
    await fetchSavedItineraries();
  } catch (err) {
    console.error(err);
    alert("Failed to save itinerary");
  }
};

// ---------------- Fetch Saved Itineraries ----------------
const fetchSavedItineraries = async () => {
  try {
    const res = await axios.get(`${RAILS_URL}/users/${loggedInUserId.value}/profile`);
    savedItineraries.value = res.data.itineraries || [];
  } catch (err) {
    console.error("Failed to load saved itineraries", err);
  }
};

// ---------------- Helpers ----------------
const getDestinationName = (id) => {
  const dest = destinations.value.find((d) => d.id === id);
  return dest ? dest.name : "Unknown";
};

const addToCustomItinerary = (item) => {
  if (customItems.value.find(i => i.id === item.id && i.item_type === item.item_type)) {
    return alert("Item already added to itinerary");
  }

  customItems.value.push({
    ...item,
    day_number: 1
  });

  localStorage.setItem("customItinerary", JSON.stringify(customItems.value));
  alert(`${item.name} added to itinerary`);
};

const removeItem = (index) => {
  customItems.value.splice(index, 1);
  localStorage.setItem("customItinerary", JSON.stringify(customItems.value));
};
</script>

<style scoped>
/* Keep your existing styles here (same as previous) */
.itinerary-container {
  padding: 2rem;
  max-width: 900px;
  margin: auto;
}
.inputs {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 15px;
  margin-bottom: 1.5rem;
}
.field {
  display: flex;
  flex-direction: column;
  position: relative;
}
.field label {
  font-weight: 600;
  margin-bottom: 5px;
}
input,
select {
  padding: 0.5rem 1rem;
  border-radius: 6px;
  border: 1px solid #ccc;
}
button {
  margin-top: 1rem;
  padding: 0.7rem 1.4rem;
  border: none;
  background: #42b883;
  color: white;
  border-radius: 6px;
  cursor: pointer;
}
.day-card {
  border: 1px solid #ccc;
  padding: 1rem;
  border-radius: 6px;
  margin-bottom: 1rem;
  background: #f9f9f9;
}
.suggestions {
  border: 1px solid #ccc;
  border-radius: 6px;
  max-height: 180px;
  overflow-y: auto;
  background: #fff;
  margin-top: 2px;
  padding: 0;
  list-style: none;
  position: absolute;
  width: 100%;
  z-index: 10;
}
.suggestions li {
  padding: 0.5rem 1rem;
  cursor: pointer;
}
.suggestions li:hover {
  background-color: #f0f0f0;
}
.saved-section {
  margin-top: 3rem;
}
.custom-itinerary {
  margin-top: 2rem;
}
.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 1rem;
}
.card {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 1rem;
  background: #fff;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}
.card button {
  margin-top: auto;
  background-color: #e74c3c;
}
.card button:hover {
  background-color: #c0392b;
}
</style>
