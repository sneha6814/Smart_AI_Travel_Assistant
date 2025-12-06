<template>
  <div>
    <h2>Admin Dashboard</h2>
    <p>Logged in as admin</p>
    <nav>
      <router-link to="/admin/destinations">Destinations</router-link> |
      <router-link to="/admin/hotels">Hotels</router-link> |
      <router-link to="/admin/restaurants">Restaurants</router-link> |
      <router-link to="/admin/attractions">Attractions</router-link> |
      <button @click="logout">Logout</button>
    </nav>
    <hr />
    <router-view /> <!-- Render selected admin page -->
  </div>
</template>

<script>
export default {
  methods: {
    logout() {
      localStorage.removeItem("user");
      this.$router.push("/");
    }
  }
};
</script>

<style scoped>
nav {
  margin: 10px 0;
}
nav a {
  margin-right: 10px;
  text-decoration: none;
  color: #42b883;
}
nav a.router-link-active {
  font-weight: bold;
  color: #1f2937;
}
button {
  margin-left: 10px;
  cursor: pointer;
}
</style>
