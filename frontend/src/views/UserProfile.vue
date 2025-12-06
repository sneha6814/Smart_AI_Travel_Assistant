<template>
  <div class="profile-container">
    <h1>👤 My Profile</h1>

    <div v-if="user" class="profile-card">
      <p><b>Name:</b> {{ user.name }}</p>
      <p><b>Email:</b> {{ user.email }}</p>
      <p><b>Role:</b> {{ user.role }}</p>
      <p><b>Joined:</b> {{ user.created_at }}</p>
    </div>

    <h2>💾 Saved Itineraries</h2>

    <div v-if="itineraries.length">
      <div v-for="it in itineraries" :key="it.id" class="itin-card">
        <h3>{{ it.destination_name }} — {{ it.start_date }} to {{ it.end_date }}</h3>

        <ul>
          <li v-for="d in it.details" :key="d.id">
            Day {{ d.day_number }} - {{ d.time }} - [{{ d.item_type }}]  
            {{ d.notes }}  
            <span v-if="d.travel_time_minutes">
              ({{ d.travel_time_minutes }} min travel)
            </span>
          </li>
        </ul>
      </div>
    </div>

  </div>
</template>

<script setup>
import { ref, onMounted } from "vue";
import axios from "axios";

const RAILS_URL = "http://127.0.0.1:3000/api/v1";

const user = ref(null);
const itineraries = ref([]);

onMounted(async () => {
  const stored = JSON.parse(localStorage.getItem("user"));
  if (stored) {
    const res = await axios.get(`${RAILS_URL}/users/${stored.id}/profile`);
    user.value = res.data.user;
    itineraries.value = res.data.itineraries;
  }
});
</script>


<style scoped>
.profile-container {
  padding: 2rem;
}

.profile-card {
  background: white;
  padding: 1.5rem;
  border-radius: 10px;
  border: 1px solid #ddd;
  max-width: 500px;
  margin: auto;
  box-shadow: 0 4px 10px rgba(0,0,0,0.05);
}

button {
  margin-top: 1rem;
  padding: 0.5rem 1rem;
  border-radius: 8px;
  border: none;
  background-color: #42b883;
  color: white;
  cursor: pointer;
}
</style>
