<template>
  <div>
    <h2>Login</h2>
    <form @submit.prevent="loginUser">
      <input v-model="email" type="email" placeholder="Email" required />
      <input v-model="password" type="password" placeholder="Password" required />
      <button type="submit">Login</button>
    </form>
    <p>Don't have an account? <router-link to="/signup">Sign Up</router-link></p>
    <p v-if="error" style="color:red">{{ error }}</p>
  </div>
</template>

<script>
import axios from "axios";

export default {
  name: "UserLogin", // multi-word component name to satisfy eslint
  data() {
    return {
      email: "",
      password: "",
      error: null
    };
  },
  methods: {
    async loginUser() {
      try {
        // Send nested 'user' object to Rails backend
        const res = await axios.post("http://localhost:3000/api/v1/login", {
          user: {
            email: this.email,
            password: this.password
          }
        });
        const user = res.data.user;

        // Save user in localStorage
        localStorage.setItem("user", JSON.stringify(user));

        // Emit event to App.vue to update header immediately
        this.$root.isLoggedIn = true;
        this.$root.userRole = user.role;

        // Redirect based on role
        if (user.role === "admin") {
          this.$router.push("/admin");
        } else if (user.role === "user") {
          this.$router.push("/user");
        } else {
          this.error = "Unknown role";
        }
      } catch (err) {
        this.error = err.response?.data?.error || "Login failed";
      }
    }
  }
};
</script>

<style scoped>
input {
  display: block;
  margin: 10px 0;
  padding: 8px;
  width: 250px;
}
button {
  padding: 8px 16px;
  cursor: pointer;
}
</style>
