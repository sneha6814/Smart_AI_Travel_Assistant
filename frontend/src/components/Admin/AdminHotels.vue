<template>
  <section>
    <h3>Hotels</h3>
    <button @click="$emit('add')">Add New Hotel</button>
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Destination</th>
          <th>Price/Night</th>
          <th>Address</th>
          <th>Rating</th>
          <th>amenities</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="hotel in hotels" :key="hotel.id">
          <td>{{ hotel.name }}</td>
          <td>{{ getDestinationName(hotel.destination_id) }}</td>
          <td>{{ hotel.price_per_night }}</td>
          <td>{{ hotel.address }}</td>
          <td>{{ hotel.rating }}</td>
          <td>{{ hotel.amenities }}</td>

          <td>
            <button @click="$emit('edit', hotel)">Edit</button>
            <button @click="$emit('delete', hotel.id)">Delete</button>
          </td>
        </tr>
      </tbody>
    </table>
  </section>
</template>

<script>
export default {
  name: "AdminHotels",
  props: {
    hotels: Array,
    destinations: Array
  },
  methods: {
    getDestinationName(id) {
      const dest = this.destinations.find(d => d.id === id);
      return dest ? dest.name : "Unknown";
    }
  }
};
</script>

<style scoped>
table {
  width: 100%;
  border-collapse: collapse;
  margin-bottom: 20px;
}
th, td {
  border: 1px solid #ccc;
  padding: 8px;
  text-align: left;
}
button {
  margin: 2px;
  padding: 4px 8px;
  cursor: pointer;
}
</style>
