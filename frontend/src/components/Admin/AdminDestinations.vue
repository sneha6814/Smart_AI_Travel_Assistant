<template>
  <section>
    <h3>Destinations</h3>
    <!-- Add New Destination -->
    <button @click="$emit('add')">Add New Destination</button>
  
    <table>
      <thead>
        <tr>
          <th>Name</th>
          <th>Country</th>
          <th>Average Budget</th>
          <th>Best Season</th>
          <th>Latitude</th>
          <th>Longitude</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="dest in destinations" :key="dest.id">
          <td>{{ dest.name }}</td>
          <td>{{ dest.country }}</td>
          <td>{{ dest.average_budget }}</td>
          <td>{{ dest.best_season }}</td>
          <td>{{ dest.latitude }}</td>
          <td>{{ dest.longitude }}</td>
          <td>
            <button @click="$emit('edit', dest)">Edit</button>
            <button @click="$emit('delete', dest.id)">Delete</button>
          </td>
        </tr>
      </tbody>
    </table>

   </section>
</template>

<script>
export default {
  name: "AdminDestinations",
  props: {
    destinations: Array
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
