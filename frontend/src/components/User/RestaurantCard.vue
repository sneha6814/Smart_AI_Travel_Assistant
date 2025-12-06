<template>
  <div class="card">
    <h3>{{ item.name }}</h3>
    <p>Cuisine: {{ item.cuisine_type }}</p>
    <p>Average Cost: ${{ item.average_cost }}</p>
    <p>Rating: ⭐ {{ item.rating || "N/A" }}</p>
    <p>Destination: {{ destinationName }}</p>
    <button @click="$emit('add-item', { ...item, item_type: 'Restaurant' , destination_name: destinationName})">➕ Add to Itinerary</button>
  </div>
</template>

<script setup>
import { defineProps } from "vue";
defineProps({
  item: Object,
  destinationName: String
});
</script>

<style scoped>
.card {
  background: white;
  border-radius: 10px;
  padding: 1rem;
  border: 1px solid #ddd;
  transition: 0.3s;
  display: flex;
  flex-direction: column;
}
.card:hover {
  transform: scale(1.02);
  box-shadow: 0 4px 10px rgba(0,0,0,0.1);
}
button {
  margin-top: auto;
  padding: 0.5rem 1rem;
  border: none;
  border-radius: 6px;
  background: #42b883;
  color: white;
  cursor: pointer;
}
button:hover {
  background-color: #36966e;
}
</style>
