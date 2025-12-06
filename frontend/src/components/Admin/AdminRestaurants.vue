<template>
  <section>
    <h3>Restaurants</h3>
    <button @click="$emit('add')">Add New Restaurant</button>
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Destination</th>
          <th>Cuisine</th>
          <th>Average Cost</th>
          <th>Address</th>
          <th>Rating</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="res in restaurants" :key="res.id">
          <td>{{ res.name }}</td>
          <td>{{ getDestinationName(res.destination_id) }}</td>
          <td>{{ res.cuisine_type }}</td>
          <td>{{ res.average_cost }}</td>
          <td>{{ res.address }}</td>
          <td>{{ res.rating }}</td>
          <td>
            <button @click="$emit('edit', res)">Edit</button>
            <button @click="$emit('delete', res.id)">Delete</button>
          </td>
        </tr>
      </tbody>
    </table>
  </section>
</template>

<script>
export default {
  name: "AdminRestaurants",
  props: {
    restaurants: Array,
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
