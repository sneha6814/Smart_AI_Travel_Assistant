<template>
  <div class="itinerary-container">
    <h1>🗺️ AI-Powered Itinerary Generator</h1>

    <!-- INPUT FORM -->
    <div class="inputs">
      <!-- Destination Autocomplete -->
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
            @mousedown.prevent="selectDestination(d)"
          >
            {{ d.name }} ({{ d.country }})
          </li>
        </ul>
      </div>

      <div class="field">
        <label>Country</label>
        <input type="text" v-model="country" placeholder="Country" />
      </div>

      <div class="field">
        <label>Start Date <span style="color:red;">*</span></label>
        <input type="date" v-model="start_date" />
      </div>
      <div class="field">
        <label>End Date <span style="color:red;">*</span></label>
        <input type="date" v-model="end_date" />
      </div>

      <div class="field">
        <label>Travel Mode</label>
        <select v-model="travel_mode">
          <option value="driving">Driving</option>
          <option value="walking">Walking</option>
          <option value="transit">Public Transit</option>
        </select>
      </div>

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

    <!-- Add Custom Item -->
    <div class="custom-item-form">
      <h2>➕ Add Custom Item</h2>
      <div class="field">
        <label>Name</label>
        <input type="text" v-model="newItem.name" placeholder="Enter name" />
      </div>
      <div class="field">
        <label>Type</label>
        <select v-model="newItem.item_type">
          <option value="attraction">Attraction</option>
          <option value="restaurant">Restaurant</option>
          <option value="hotel">Hotel</option>
        </select>
      </div>
      
      <button @click="addCustomItem">Add Item</button>
    </div>

    <!-- Custom Items -->
    <div v-if="customItems.length" class="custom-itinerary">
      <h2>📝 Custom Itinerary Items</h2>
      <div class="grid">
        <div v-for="(item, index) in customItems" :key="index" class="card">
          <h3>{{ item.name }}</h3>
          <p>Type: {{ item.item_type }}</p>
          <p>Destination: {{ item.destination_name }}</p>
          <button @click="removeItem(index)">❌ Remove</button>
        </div>
      </div>
    </div>

    <!-- Generated Itinerary -->
    <div v-if="groupedByDay.length">
      <div v-for="(day, index) in groupedByDay" :key="index" class="day-card">
        <h2>Day {{ index + 1 }}</h2>
        <ul v-if="day.length">
          <li v-for="item in day" :key="item.time + item.item_id">
            <strong>{{ item.time || "—" }} — </strong>
            [{{ item.item_type || "Attraction" }}] {{ item.notes || "No details" }}
            <span v-if="item.travel_time_minutes"> (Travel: {{ item.travel_time_minutes }} min)</span>
          </li>
        </ul>
        <p v-else>No activities for this day.</p>
      </div>
    </div>

    <!-- Saved Itineraries -->
    <div v-if="savedItineraries.length" class="saved-section">
      <h2>💾 Your Saved Itineraries</h2>
      <div v-for="it in savedItineraries" :key="it.id" class="day-card">
        <h3>{{ it.destination_name }} ({{ it.start_date }} - {{ it.end_date }})</h3>
        <ul>
          <li v-for="item in it.details" :key="item.id">
            [{{ item.item_type || "Attraction" }}] {{ item.notes || "No details" }}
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
const customItems = ref([]);
const totalDays = ref(1);

const newItem = ref({ name: "", item_type: "attraction", day_number: 1 });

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

// DESTINATIONS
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
const filterDestinations = () => {
  const term = destination_name.value.toLowerCase();
  filteredDestinations.value = destinations.value
    .filter(d => d.name.toLowerCase().includes(term))
    .slice(0, 10);
};
const selectDestination = (d) => {
  destination_name.value = d.name;
  country.value = d.country || "";
  showSuggestions.value = false;
};
const hideSuggestions = () => setTimeout(() => (showSuggestions.value = false), 100);

// GENERATE ITINERARY
const fetchItinerary = async () => {
  if (!destination_name.value || !start_date.value || !end_date.value) {
    return alert("Please fill all required fields");
  }

  const dest = destinations.value.find(
    d => d.name.trim().toLowerCase() === destination_name.value.trim().toLowerCase()
  );
  if (!dest) return alert("Destination not found");

  try {
    const res = await axios.post(`${BASE_URL}/generate_itinerary`, {
      user_id: loggedInUserId.value,
      destination_name: dest.name,
      country: dest.country || null,
      start_date: start_date.value,
      end_date: end_date.value,
      transport_mode: travel_mode.value,
      pref_categories: preference.value,
      custom_items: customItems.value
    });

    if (!res.data.itinerary_items || !res.data.itinerary_items.length) {
      alert("No itinerary items were generated.");
      itinerary_items.value = [];
      return;
    }

    // Ensure travel_time_minutes is displayed but not affecting time
    itinerary_items.value = res.data.itinerary_items.map(item => ({
      ...item,
      notes: item.notes || item.name || "No details",
      item_type: item.item_type || "Attraction",
      travel_time_minutes: item.travel_time_minutes || 0
    }));

    totalDays.value = Math.ceil(
      (new Date(end_date.value) - new Date(start_date.value)) / (1000 * 60 * 60 * 24) + 1
    );

    alert("Itinerary generated successfully!");
  } catch (err) {
    console.error(err);
    alert(`Error generating itinerary: ${err.response?.data?.detail || err.message}`);
  }
};

// ADD CUSTOM ITEM
const addCustomItem = () => {
  if (!newItem.value.name) return alert("Please enter a name");
  customItems.value.push({ ...newItem.value, destination_id: destinations.value.find(d => d.name === destination_name.value)?.id });
  localStorage.setItem("customItinerary", JSON.stringify(customItems.value));

  // Reset form
  newItem.value = { name: "", item_type: "attraction" };
};

// REMOVE CUSTOM ITEM
const removeItem = (index) => {
  customItems.value.splice(index, 1);
  localStorage.setItem("customItinerary", JSON.stringify(customItems.value));
};

const groupedByDay = computed(() => {
  const allItems = [...itinerary_items.value, ...customItems.value];
  const groups = {};

  allItems.forEach((item, idx) => {
    if (!item.notes || !item.notes.trim()) return;
    let day = item.day_number || (idx % totalDays.value) + 1;
    if (!groups[day]) groups[day] = [];
    groups[day].push(item);
  });

  // Sort each day's items by time (ignore travel_time_minutes)
  Object.keys(groups).forEach(day => {
    groups[day].sort((a, b) => {
      const parse = t => {
        if (t === "Overnight Stay" || t === "Custom") return 0;
        const [hourMin, period] = t.split(" ");
        let [h, m] = hourMin.split(":").map(Number);
        if (period === "PM" && h < 12) h += 12;
        if (period === "AM" && h === 12) h = 0;
        return h * 60 + m;
      };
      return parse(a.time) - parse(b.time);
    });
  });

  return Object.values(groups);
});

// SAVE ITINERARY
const saveItinerary = async () => {
  if (!itinerary_items.value.length && !customItems.value.length)
    return alert("Generate an itinerary or add items first");

  const dest = destinations.value.find(
    d => d.name.trim().toLowerCase() === destination_name.value.trim().toLowerCase()
  );
  if (!dest) return alert("Destination not found");

  const combinedItems = [
    ...itinerary_items.value.map(item => ({
      day_number: item.day_number,
      time: item.time,
      item_type: item.item_type,
      item_id: item.item_id,
      notes: item.notes,
      travel_time_minutes: item.travel_time_minutes
    })),
    ...customItems.value.map(item => ({
      day_number: item.day_number || 1,
      time: item.time || "Custom",
      item_type: item.item_type,
      item_id: item.id || null,
      notes: item.name,
      travel_time_minutes: 0
    }))
  ];

  try {
    await axios.post(`${RAILS_URL}/itineraries`, {
      itinerary: {
        user_id: loggedInUserId.value,
        destination_id: dest.id,
        start_date: start_date.value,
        end_date: end_date.value,
        total_budget: 0,
        itinerary_items_attributes: combinedItems
      }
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

// FETCH SAVED ITINERARIES
const fetchSavedItineraries = async () => {
  try {
    const res = await axios.get(`${RAILS_URL}/users/${loggedInUserId.value}/profile`);
    savedItineraries.value = res.data.itineraries || [];
  } catch (err) {
    console.error(err);
  }
};


</script>

<style scoped>
.itinerary-container { padding: 2rem; max-width: 900px; margin: auto; }
.inputs { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 15px; margin-bottom: 1.5rem; }
.field { display: flex; flex-direction: column; position: relative; }
.field label { font-weight: 600; margin-bottom: 5px; }
input, select { padding: 0.5rem 1rem; border-radius: 6px; border: 1px solid #ccc; }
button { margin-top: 1rem; padding: 0.7rem 1.4rem; border: none; background: #42b883; color: white; border-radius: 6px; cursor: pointer; }
.day-card { border: 1px solid #ccc; padding: 1rem; border-radius: 6px; margin-bottom: 1rem; background: #f9f9f9; }
.suggestions { border: 1px solid #ccc; border-radius: 6px; max-height: 180px; overflow-y: auto; background: #fff; margin-top: 2px; padding: 0; list-style: none; position: absolute; width: 100%; z-index: 10; }
.suggestions li { padding: 0.5rem 1rem; cursor: pointer; }
.suggestions li:hover { background-color: #f0f0f0; }
.saved-section { margin-top: 3rem; }
.custom-itinerary { margin-top: 2rem; }
.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 1rem; }
.card { border: 1px solid #ddd; border-radius: 8px; padding: 1rem; background: #fff; display: flex; flex-direction: column; gap: 0.5rem; }
.card button { margin-top: auto; background-color: #e74c3c; }
.card button:hover { background-color: #c0392b; }
.custom-add { margin-top: 2rem; display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 10px; align-items: end; }
</style>
