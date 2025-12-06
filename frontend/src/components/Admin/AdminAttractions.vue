<template>
  <section>
    <h3>Attractions</h3>
    <button @click="$emit('add')">Add New Attraction</button>
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Destination</th>
          <th>Category</th>
          <th>Ticket Price</th>
          <th>Opening Hours</th>
          <th>Description</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="attr in attractions" :key="attr.id">
          <td>{{ attr.name }}</td>
          <td>{{ getDestinationName(attr.destination_id) }}</td>
          <td>{{ attr.category }}</td>
          <td>{{ attr.ticket_price }}</td>
          <td>{{ attr.opening_hours }}</td>
          <td>{{ attr.description }}</td>
          <td>
            <button @click="$emit('edit', attr)">Edit</button>
            <button @click="$emit('delete', attr.id)">Delete</button>
          </td>
        </tr>
      </tbody>
    </table>
  </section>
</template>

<script>
export default {
  name: "AdminAttractions",
  props: {
    attractions: Array,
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
